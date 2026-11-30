// ============================================================
// App: the main component. It decides WHICH PAGE to show
// depending on the URL, thanks to React Router.
// It's the React version of config/routes.rb!
// ============================================================

import { BrowserRouter, Routes, Route, Link } from "react-router-dom";

// Each page is a component in app/javascript/pages/
import HomePage from "../pages/HomePage";
import ChecklistsPage from "../pages/ChecklistsPage";
import ChecklistPage from "../pages/ChecklistPage";
import ProcedurePage from "../pages/ProcedurePage";

// A component is a function that returns JSX (HTML-like code).
// { userEmail } reads the "userEmail" prop sent by application.jsx.
export default function App({ userEmail }) {
  return (
    // BrowserRouter watches the URL in the address bar
    <BrowserRouter>
      {/* Routes shows the FIRST Route whose path matches the URL */}
      <Routes>
        {/* We pass userEmail down to the home page: it shows a different button for visitors */}
        <Route path="/" element={<HomePage userEmail={userEmail} />} />
        <Route path="/checklists" element={<ChecklistsPage />} />
        {/* ":id" is a URL parameter, like params[:id] in Rails. The page reads it with useParams() */}
        <Route path="/checklists/:id" element={<ChecklistPage />} />
        <Route path="/procedures/:id" element={<ProcedurePage />} />
        {/* "*" = any other URL */}
        <Route
          path="*"
          element={
            <div className="container mt-5">
              <h1>Page introuvable</h1>
              <Link to="/">Retour à l'accueil</Link>
            </div>
          }
        />
      </Routes>
    </BrowserRouter>
  );
}
