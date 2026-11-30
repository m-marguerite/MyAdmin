// ============================================================
// CheckboxItem: ONE line of the checklist (a checkbox + a text).
// It's the React version of the old shared/_checkbox_item partial:
// a reusable component, used for steps AND documents.
//
// Props (the "locals" of a partial):
//   label    -> text next to the checkbox
//   checked  -> true / false
//   onToggle -> function to call when the box is clicked (given by the parent)
// ============================================================

export default function CheckboxItem({ label, checked, onToggle }) {
  return (
    <div className="form-check checklist-item">
      <label className="form-check-label">
        {/* A "controlled" checkbox: React decides if it's ticked (checked={checked}).
            When clicked, we don't change anything here: we tell the parent (onToggle),
            the parent saves it on the server and updates its state, then React redraws us. */}
        <input type="checkbox" className="form-check-input" checked={checked} onChange={onToggle} />
        {label}
      </label>
    </div>
  );
}
