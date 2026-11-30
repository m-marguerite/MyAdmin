// ============================================================
// ChecklistPage: one checklist with its steps and documents (old checklists/show.html.erb)
// New React ideas here: useParams (read :id from the URL), passing functions as props,
// and replacing ONE item inside a list stored in the state.
// ============================================================

import { useState, useEffect } from "react";
import { useParams, Link } from "react-router-dom";
import { apiFetch } from "../api";
import CheckboxItem from "../components/CheckboxItem";
import ProgressBar from "../components/ProgressBar";

export default function ChecklistPage() {
  // The URL is /checklists/:id -> useParams() gives { id: "3" } (like params[:id] in Rails)
  const { id } = useParams();

  // { id, name, description, steps: [...], documents: [...] } once loaded
  const [checklist, setChecklist] = useState(null);
  const [error, setError] = useState(null);

  // Load the checklist when the page opens.
  // [id] at the end: run again if the id in the URL changes.
  useEffect(() => {
    apiFetch(`/api/v1/checklists/${id}`)
      .then((data) => setChecklist(data))
      .catch((e) => setError(e.message));
  }, [id]);

  // Tick / untick an item. kind is "steps" or "documents" (same word in the URL and in the JSON).
  async function toggleItem(kind, item) {
    try {
      // PATCH /api/v1/checklists/3/steps/7/toggle -> the server answers the updated item
      const updatedItem = await apiFetch(`/api/v1/checklists/${id}/${kind}/${item.id}/toggle`, { method: "PATCH" });

      // Build a NEW checklist object where only this item is replaced:
      //  - ...checklist copies all the keys (name, steps, documents...)
      //  - [kind]: ... replaces the "steps" (or "documents") list
      //  - .map() keeps every item, except the one with the same id, which becomes updatedItem
      setChecklist({
        ...checklist,
        [kind]: checklist[kind].map((i) => (i.id === updatedItem.id ? updatedItem : i)),
      });
      // React sees a new state -> it redraws the checkbox AND the progress bar, without reloading the page
    } catch (e) {
      setError(e.message);
    }
  }

  if (error) return <div className="container mt-4 alert alert-warning">{error}</div>;
  if (checklist === null) return <div className="container mt-4">Chargement...</div>;

  // Values computed from the state at each display (no need to store them)
  const allItems = [...checklist.steps, ...checklist.documents];
  const doneCount = allItems.filter((item) => item.checked).length;

  return (
    <div className="container my-5">
      <div className="checklist-header">
        <h1><strong>{checklist.name}</strong></h1>
        <p>{checklist.description}</p>
      </div>

      {/* Props: we send 2 numbers to ProgressBar */}
      <ProgressBar done={doneCount} total={allItems.length} />

      <div className="checklist-card">
        <h2>Étapes</h2>
        {checklist.steps.map((step) => (
          // We give CheckboxItem a function: when its box is clicked, it calls toggleItem here
          <CheckboxItem
            key={step.id}
            label={step.description}
            checked={step.checked}
            onToggle={() => toggleItem("steps", step)}
          />
        ))}
      </div>

      <div className="checklist-card">
        <h2>Documents</h2>
        {checklist.documents.map((document) => (
          <CheckboxItem
            key={document.id}
            label={document.name}
            checked={document.checked}
            onToggle={() => toggleItem("documents", document)}
          />
        ))}
      </div>

      <Link to="/checklists">← Mes checklists</Link>
    </div>
  );
}
