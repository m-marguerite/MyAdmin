// ============================================================
// ProgressBar: shows "3 / 9 terminés" with a Bootstrap progress bar.
// It receives only 2 numbers as props and calculates the rest:
// no state needed, because everything can be computed from the props.
// ============================================================

export default function ProgressBar({ done, total }) {
  // Avoid dividing by 0 when the checklist is empty
  const percent = total === 0 ? 0 : Math.round((done / total) * 100);

  return (
    <div className="mb-4">
      <p className="mb-1">
        <strong>{done} / {total}</strong> terminés
      </p>
      {/* Bootstrap progress bar: the width of the inner bar is the percentage.
          In JSX, "style" takes a JavaScript object: {{ width: "40%" }} */}
      <div className="progress" role="progressbar" aria-valuenow={percent} aria-valuemin="0" aria-valuemax="100">
        <div className="progress-bar bg-success" style={{ width: `${percent}%` }}>
          {percent}%
        </div>
      </div>
    </div>
  );
}
