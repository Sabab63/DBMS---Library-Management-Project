
import "../CSS/Header.css";
import { Link } from "react-router-dom";
import AccountMenu from "./AccountMenu";

const universityLogo = "/assets/university-logo.png";

function Header() {
    return (
        <header className="header">
            <div className="header-container">

                <Link
                    className="logo"
                    to="/"
                    aria-label="University of Development Alternative Library home"
                >
                    <img className="logo-image" src={universityLogo} alt="" />
                    <span>University of Development Alternative Library</span>
                </Link>

                <AccountMenu />

            </div>
        </header>
    );
}

export default Header;