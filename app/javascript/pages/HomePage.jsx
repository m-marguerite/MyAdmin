// ============================================================
// HomePage: the React version of the old app/views/pages/home.html.erb
// New React ideas here: props, conditional display, events (onClick),
// and changing page with code (useNavigate).
// ============================================================

import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { apiFetch } from "../api";

// The 3 feature cards are DATA: we write them once in a list,
// then .map() turns each item into JSX (instead of copy-pasting 3 times the same HTML)
const FEATURES = [
  { title: "Assistant IA", text: "Posez vos questions, on vous guide pas à pas.", image: "/images/icone-ia.png", color: "greentea" },
  { title: "Checklist", text: "Cochez chaque étape, n'oubliez plus rien.", image: "/images/icone-checklist.png", color: "ligthbronze" },
  { title: "Documents", text: "Ayez votre liste de documents à portée de main.", image: "/images/icone-document.png", color: "jungleteal" },
];

export default function HomePage({ userEmail }) {
  // useNavigate gives a function to change page from our code (like redirect_to in Rails)
  const navigate = useNavigate();

  // STATE: a value React remembers. When it changes, React redraws the component.
  // useState(false) returns [current value, function to change it].
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);

  // Called when the user clicks "Commencer une démarche"
  async function startProcedure() {
    setLoading(true); // the button shows "Création..." and is disabled
    try {
      // POST /api/v1/procedures creates an empty procedure and answers { id: 12, name: "Untitled", ... }
      const procedure = await apiFetch("/api/v1/procedures", { method: "POST" });
      // Go to the chat page of the new procedure
      navigate(`/procedures/${procedure.id}`);
    } catch (e) {
      setError(e.message);
      setLoading(false);
    }
  }

  // Everything below is JSX. Differences with HTML: "className" instead of "class",
  // and {curly braces} to insert JavaScript.
  return (
    <div className="home-container">
      <div className="home-card">
        <div className="logo-circle">
          <img src="/images/logo_myadmin.png" alt="logo" />
        </div>

        <h1><strong>MyAdmin</strong></h1>
        <p className="subtitle">Votre assistant administratif</p>

        <div className="card-grid">
          {/* .map() returns one card per feature. React needs a unique "key" on each item of a list. */}
          {FEATURES.map((feature) => (
            <div className="g-col-4" key={feature.title}>
              <div className={`card-trip ${feature.color}`}>
                <img src={feature.image} alt={feature.title} className="logo" />
                <div className="card-trip-infos">
                  <div>
                    <h2>{feature.title}</h2>
                    <p>{feature.text}</p>
                  </div>
                </div>
              </div>
            </div>
          ))}
        </div>

        {/* Show the error only if there is one: "condition && <JSX>" displays the JSX only when the condition is true */}
        {error && <div className="alert alert-warning">{error}</div>}

        {/* Conditional display: "condition ? A : B" (like if/else in ERB).
            userEmail is "" (false) for visitors and "bob@..." (true) for logged-in users. */}
        {userEmail ? (
          // onClick={startProcedure}: React calls our function when the button is clicked
          <button className="button-round" onClick={startProcedure} disabled={loading}>
            {loading ? "Création..." : "Commencer une démarche"}
          </button>
        ) : (
          // A normal <a> link (not React Router's <Link>): the login page is a Rails page
          <a href="/users/sign_in" className="button-round">Connectez-vous !</a>
        )}
      </div>
    </div>
  );
}
