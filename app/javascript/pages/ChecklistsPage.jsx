// ============================================================
// ChecklistsPage: the list of the user's checklists (old checklists/index.html.erb)
// New React ideas here: useEffect to load data from the API when the page opens,
// and removing an item from a list stored in the state.
// ============================================================

import { useState, useEffect } from "react";
import { Link } from "react-router-dom";
import { apiFetch } from "../api";

export default function ChecklistsPage() {
  // null = "not loaded yet". After loading it becomes an array: [{ id, name, description }, ...]
  const [checklists, setChecklists] = useState(null);
  const [error, setError] = useState(null);

  // useEffect runs code AFTER the component is displayed.
  // The empty array [] at the end means: run it only once, when the page opens.
  useEffect(() => {
    apiFetch("/api/v1/checklists")
      .then((data) => setChecklists(data)) // saving the data in the state redraws the page
      .catch((e) => setError(e.message));
  }, []);

  async function deleteChecklist(checklist) {
    // confirm() opens the browser's "OK / Cancel" box (like turbo_confirm before)
    if (!confirm("Voulez-vous vraiment supprimer cette checklist ?")) return;

    try {
      await apiFetch(`/api/v1/checklists/${checklist.id}`, { method: "DELETE" });
      // Update the state: keep every checklist EXCEPT the deleted one.
      // We never modify the state directly (no .splice): we give React a NEW array.
      setChecklists(checklists.filter((c) => c.id !== checklist.id));
    } catch (e) {
      setError(e.message);
    }
  }

  // While the data is loading, show a message (an early "return" shows something else)
  if (error) return <div className="container mt-4 alert alert-warning">{error}</div>;
  if (checklists === null) return <div className="container mt-4">Chargement...</div>;

  return (
    <div className="container mt-4">
      <h1><strong>Mes checklists</strong></h1>

      {checklists.length === 0 && <p>Vous n'avez pas encore de checklist.</p>}

      <div className="cards mt-3">
        {checklists.map((checklist) => (
          <div
            key={checklist.id}
            className="card card-category p-3 mb-3 d-flex flex-row justify-content-between align-items-center"
          >
            <img src="/images/icone-checklist.png" alt="" />
            <h3><strong>{checklist.name}</strong></h3>
            <div className="d-flex flex-column align-items-center">
              {/* <Link> changes page WITHOUT reloading: React Router just shows another component */}
              <Link to={`/checklists/${checklist.id}`} className="button-round button-round-small">
                Voir
              </Link>
              {/* () => deleteChecklist(checklist): a small function, so we can pass the checklist as argument */}
              <button
                className="trashcan-icon btn btn-link"
                onClick={() => deleteChecklist(checklist)}
                aria-label="Supprimer"
              >
                <i className="fa-regular fa-trash-can"></i>
              </button>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
