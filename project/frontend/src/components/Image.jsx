import "../CSS/Image.css";
import LibrarySearch from "./LibrarySearch";

const src = "/assets/library-background.jpg";

function Image() {
    return (
        <div className="image-container">
            <img src={src} alt="Library" />
            <LibrarySearch />
        </div>
    );
}

export default Image;