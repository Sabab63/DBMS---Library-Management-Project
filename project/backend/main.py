
from fastapi import Depends, FastAPI, HTTPException, status
import pymysql
from fastapi.security import OAuth2PasswordBearer, OAuth2PasswordRequestForm
from pydantic import BaseModel
from datetime import datetime, timedelta, timezone
from jose import JWTError, jwt
from passlib.context import CryptContext
from fastapi.middleware.cors import CORSMiddleware


app = FastAPI()

# CORS configuration
app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://127.0.0.1:5173",
        "http://localhost:5173",
        "http://localhost:8081",
        "http://localhost:8081/"
    ],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# Database connection
db = pymysql.connect(
    host="mysql",
    user="root",
    password="root123",
    database="library_management",
    port=3306
)

# JWT configuration
SECRET_KEY = "83daa0256a2289b0fb23693bf1f6034d44396675749244721a2b20e896e11662"
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 30




# Pydantic models
class Token(BaseModel):
    access_token: str
    token_type: str


class TokenData(BaseModel):
    id: int | None = None


class User(BaseModel):
    id: int


class UserInDB(User):
    hashed_password: str

class BorrowRequest(BaseModel):
    isbn: str

# Password hashing configuration
pwd_context = CryptContext(
    schemes=["bcrypt"],
    deprecated="auto"
)

oauth_2_scheme = OAuth2PasswordBearer(tokenUrl="token")


# Verify password
def verify_password(plain_password, hashed_password):
    return pwd_context.verify(plain_password, hashed_password)


# Hash password
def get_password_hash(password):
    return pwd_context.hash(password)


# Get user from database
def get_user(db, id: int):
    cursor = db.cursor(pymysql.cursors.DictCursor)

    try:
        cursor.execute(
            "SELECT USER_ID AS id, PASSWORD AS hashed_password FROM USERS WHERE USER_ID = %s",
            (id,)
        )

        user_data = cursor.fetchone()

        if user_data:
            return UserInDB(**user_data)

        return None

    finally:
        cursor.close()


# Authenticate user
def authenticate_user(db, id: str, password: str):
    user = get_user(db, id)

    if not user:
        return False

    if not verify_password(password, user.hashed_password):
        return False

    return user


# Create JWT access token
def create_access_token(
    data: dict,
    expires_delta: timedelta | None = None
):
    to_encode = data.copy()

    if expires_delta:
        expire = datetime.now(timezone.utc) + expires_delta
    else:
        expire = datetime.now(timezone.utc) + timedelta(minutes=15)

    to_encode.update({"exp": expire})

    encoded_jwt = jwt.encode(
        to_encode,
        SECRET_KEY,
        algorithm=ALGORITHM
    )

    return encoded_jwt


# Get current authenticated user
async def get_current_user(
    token: str = Depends(oauth_2_scheme)
):
    credential_exception = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Could not verify credentials",
        headers={"WWW-Authenticate": "Bearer"}
    )

    try:
        payload = jwt.decode(
            token,
            SECRET_KEY,
            algorithms=[ALGORITHM]
        )

        user_id = payload.get("sub")

        if user_id is None:
            raise credential_exception

        token_data = TokenData(id=user_id)

    except JWTError:
        raise credential_exception

    user = get_user(db, token_data.id)

    if user is None:
        raise credential_exception

    return user


# Get current active user
async def get_current_active_user(
    current_user: User = Depends(get_current_user)
):
    return current_user


# Login endpoint
@app.post("/token", response_model=Token)
async def login_for_access_token(
    form_data: OAuth2PasswordRequestForm = Depends()
):
    user = authenticate_user(
        db,
        form_data.username,
        form_data.password
    )

    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect username or password",
            headers={"WWW-Authenticate": "Bearer"}
        )

    access_token_expires = timedelta(
        minutes=ACCESS_TOKEN_EXPIRE_MINUTES
    )

    access_token = create_access_token(
        data={"sub": str(user.id)},
        expires_delta=access_token_expires
    )

    return {
        "access_token": access_token,
        "token_type": "bearer"
    }


pwd = get_password_hash("sabab123")

print(pwd) 
@app.get("/names")
async def get_names(
    current_user: User = Depends(get_current_active_user)
):
    cursor = db.cursor(pymysql.cursors.DictCursor)

    try:
        cursor.execute("SELECT * FROM Name")
        data = cursor.fetchall()

        return data

    finally:
        cursor.close()

@app.get("/books")
async def get_books():
    cursor = db.cursor(pymysql.cursors.DictCursor)

    try:
        cursor.execute("""
            SELECT
                BOOKS.ISBN,
                BOOKS.TITLE,
                BOOKS.Genre,
                BOOKS.Published_Year,
                PUBLISHER.PUBLISHER_NAME,

                GROUP_CONCAT(
                    DISTINCT AUTHOR.AUTHOR_NAME
                    SEPARATOR ', '
                ) AS AUTHORNAME,

                (
                    (SELECT COUNT(*)
                    FROM BOOKS_STOCK BS
                    WHERE BS.ISBN = BOOKS.ISBN)

                    -

                    (
                    SELECT COUNT(*)
                    FROM BOOKS_STOCK BS
                    INNER JOIN `Transaction` T
                        ON BS.BOOK_ID = T.BOOK_ID
                    WHERE BS.ISBN = BOOKS.ISBN
                    AND T.RETURN_DATE IS NULL
                    )
                ) AS AVAILABLE_COPIES,

                (
                    SELECT COUNT(T.TRANSACTION_ID)
                    FROM BOOKS_STOCK BS
                    LEFT JOIN `Transaction` T
                        ON BS.BOOK_ID = T.BOOK_ID
                    WHERE BS.ISBN = BOOKS.ISBN
                ) AS POPULARITY

            FROM BOOKS

            JOIN BOOK_AUTHOR
                ON BOOKS.ISBN = BOOK_AUTHOR.ISBN

            JOIN AUTHOR
                ON AUTHOR.AUTHOR_ID = BOOK_AUTHOR.AUTHOR_ID

            JOIN PUBLISHER
                ON PUBLISHER.PUBLISHER_ID = BOOKS.PUBLISHER_ID

            JOIN BOOKS_STOCK
                ON BOOKS_STOCK.ISBN = BOOKS.ISBN

            GROUP BY
                BOOKS.ISBN,
                BOOKS.TITLE,
                BOOKS.Genre,
                BOOKS.Published_Year,
                PUBLISHER.PUBLISHER_NAME;
        """)

        data = cursor.fetchall()

        return data

    finally:
        cursor.close()

@app.get("/Borrow")
async def borrow_books(
    current_user: User = Depends(get_current_active_user)
):
    cursor = db.cursor(pymysql.cursors.DictCursor)

    try:
        cursor.execute("SELECT * FROM Name")
        data = cursor.fetchall()

        return data

    finally:
        cursor.close()

@app.get("/names")
async def get_names(
    current_user: User = Depends(get_current_active_user)
):
    cursor = db.cursor(pymysql.cursors.DictCursor)

    try:
        cursor.execute("SELECT * FROM Name")
        data = cursor.fetchall()

        return data

    finally:
        cursor.close()


@app.get("/users/me")
async def verify_login(
    current_user: UserInDB = Depends(get_current_user)
):
    return {
        "logged_in": True,
        "user_id": current_user.id
    }


@app.get("/users/me/borrowed-books")
async def get_user_borrowed_books(
    verified_user: dict = Depends(verify_login)
):
    current_user_id: int = verified_user["user_id"]
    cursor = db.cursor(pymysql.cursors.DictCursor)

    try:
        cursor.execute("""
            SELECT
                UBB.Transaction_ID AS transaction_id,
                UBB.BOOK_ID AS book_id,
                BS.ISBN AS isbn,
                B.TITLE AS book_title,
                UBB.Borrowed_Date AS borrowed_date,
                UBB.Return_by_date AS return_by_date,
                UBB.Return_date AS return_date,
                UBB.LATE_FEE AS late_fee
            FROM USER_BORROWED_BOOKS UBB
            JOIN BOOKS_STOCK BS
                ON BS.BOOK_ID = UBB.BOOK_ID
            JOIN BOOKS B
                ON B.ISBN = BS.ISBN
            WHERE UBB.USER_ID = %s
            ORDER BY UBB.Borrowed_Date DESC, UBB.Transaction_ID DESC
        """, (current_user_id,))

        return cursor.fetchall()

    finally:
        cursor.close()


@app.post("/transactions/{transaction_id}/return")
async def return_borrowed_book(
    transaction_id: int,
    verified_user: dict = Depends(verify_login)
):
    current_user_id: int = verified_user["user_id"]
    cursor = db.cursor()

    try:
        cursor.execute("""
            UPDATE `Transaction`
            SET Return_date = CURDATE()
            WHERE Transaction_ID = %s
                AND USER_ID = %s
                AND Return_date IS NULL
        """, (transaction_id, current_user_id))

        if cursor.rowcount == 0:
            raise HTTPException(404, "Active borrowed book not found.")

        cursor.execute("""
            SELECT Return_date
            FROM `Transaction`
            WHERE Transaction_ID = %s AND USER_ID = %s
        """, (transaction_id, current_user_id))
        return_date = cursor.fetchone()[0]
        db.commit()

        return {
            "message": "Book returned successfully.",
            "return_date": return_date,
        }

    except HTTPException:
        db.rollback()
        raise

    except Exception as error:
        db.rollback()
        raise HTTPException(500, str(error))

    finally:
        cursor.close()


@app.delete("/transactions/{transaction_id}")
async def delete_returned_transaction(
    transaction_id: int,
    verified_user: dict = Depends(verify_login)
):
    current_user_id: int = verified_user["user_id"]
    cursor = db.cursor()

    try:
        cursor.execute("""
            DELETE FROM `Transaction`
            WHERE Transaction_ID = %s
                AND USER_ID = %s
                AND Return_date IS NOT NULL
        """, (transaction_id, current_user_id))

        if cursor.rowcount == 0:
            raise HTTPException(404, "Returned transaction not found.")

        db.commit()
        return {"message": "Returned transaction deleted successfully."}

    except HTTPException:
        db.rollback()
        raise

    except Exception as error:
        db.rollback()
        raise HTTPException(500, str(error))

    finally:
        cursor.close()


@app.get("/onlyborrowedbooks")
async def get_only_borrowed_books(
    verified_user: dict = Depends(verify_login)
):
    current_user_id: int = verified_user["user_id"]
    cursor = db.cursor(pymysql.cursors.DictCursor)

    try:
        cursor.execute("""
            SELECT
                UBB.Transaction_ID AS transaction_id,
                UBB.BOOK_ID AS book_id,
                BS.ISBN AS isbn,
                B.TITLE AS book_title,
                UBB.Borrowed_Date AS borrowed_date,
                UBB.Return_by_date AS return_by_date,
                UBB.Return_date AS return_date,
                UBB.LATE_FEE AS late_fee
            FROM USER_BORROWED_BOOKS UBB
            JOIN BOOKS_STOCK BS
                ON BS.BOOK_ID = UBB.BOOK_ID
            JOIN BOOKS B
                ON B.ISBN = BS.ISBN
            WHERE UBB.USER_ID = %s AND UBB.Return_date IS NULL
            ORDER BY UBB.Borrowed_Date DESC, UBB.Transaction_ID DESC
        """, (current_user_id,))

        return cursor.fetchall()

    finally:
        cursor.close()




@app.post("/borrow")
async def borrow_book(
    data: BorrowRequest,
    verified_user: dict = Depends(verify_login)
):
    current_user_id: int = verified_user["user_id"]
    cursor = db.cursor()

    try:
        # Check availability
        cursor.execute("""
            SELECT AVAILABLE_COPIES
            FROM BOOK_AVAILABILITY
            WHERE ISBN = %s
        """, (data.isbn,))

        result = cursor.fetchone()

        if not result or result[0] <= 0:
            raise HTTPException(400, "Book is not available.")

        # Find an available BOOK_ID
        cursor.execute("""
            SELECT BS.BOOK_ID
                FROM BOOKS B
                RIGHT JOIN BOOKS_STOCK BS
                    ON B.ISBN = BS.ISBN
                LEFT JOIN `Transaction` T
                    ON BS.BOOK_ID = T.BOOK_ID
                    AND T.RETURN_DATE IS NULL
                GROUP BY BS.BOOK_ID
                HAVING MAX(B.ISBN = %s) = 1
                    AND COUNT(T.BOOK_ID) = 0
                LIMIT 1;
        """, (data.isbn,))

        book = cursor.fetchone()
        book_id = book[0]

        # Borrow the book
        cursor.execute("""
            INSERT INTO `Transaction`
                (USER_ID, BOOK_ID, Borrowed_Date, Return_by_date, Return_date)
            VALUES (%s, %s, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 3 WEEK), NULL)
        """, (current_user_id, book_id))

        db.commit()

        return {
            "success": True,
            "message": "Book borrowed successfully."
        }

    except HTTPException:
        db.rollback()
        raise

    except Exception as e:
        db.rollback()
        raise HTTPException(500, str(e))

    finally:
        cursor.close()