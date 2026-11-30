// ============================================================
// ProcedurePage: the chat with the AI (old procedures/show.html.erb)
// New React ideas here: a "controlled" form (the input's value lives in the state),
// onSubmit, and a loading state while the AI is thinking.
// ============================================================

import { useState, useEffect } from "react";
import { useParams, useNavigate } from "react-router-dom";
import { apiFetch } from "../api";

export default function ProcedurePage() {
  const { id } = useParams();
  const navigate = useNavigate();

  const [procedure, setProcedure] = useState(null); // { id, name, messages: [...] }
  const [content, setContent] = useState("");       // what the user is typing
  const [loading, setLoading] = useState(false);    // true while waiting for the AI
  const [error, setError] = useState(null);

  // Load the procedure and its messages when the page opens
  useEffect(() => {
    apiFetch(`/api/v1/procedures/${id}`)
      .then((data) => setProcedure(data))
      .catch((e) => setError(e.message));
  }, [id]);

  // Called when the form is submitted (Enter or click on the button)
  async function handleSubmit(event) {
    // Stop the browser from reloading the page (the default behaviour of a form)
    event.preventDefault();
    if (content.trim() === "") return; // don't send empty messages

    setLoading(true);
    setError(null);
    try {
      // JSON.stringify turns a JS object into JSON text: {"message":{"content":"..."}}
      // It's the same shape Rails expects in params.require(:message).permit(:content)
      const data = await apiFetch(`/api/v1/procedures/${id}/messages`, {
        method: "POST",
        body: JSON.stringify({ message: { content: content } }),
      });

      if (data.status === "complete") {
        // The AI has all the information: the checklist is created, go and see it
        navigate(`/checklists/${data.checklist_id}`);
      } else {
        // The AI asked a question: show the updated conversation and empty the input
        setProcedure(data.procedure);
        setContent("");
        setLoading(false);
      }
    } catch (e) {
      setError(e.message);
      setLoading(false);
    }
  }

  if (procedure === null) {
    return <div className="container mt-4">{error || "Chargement..."}</div>;
  }

  const isNew = procedure.name === "Untitled";

  return (
    <div className="container col-8">
      {!isNew && <h1 className="mt-4">{procedure.name}</h1>}
      <br />

      <div id="messages">
        {procedure.messages.map((message) => (
          // User messages on the right, assistant messages on the left
          <div
            key={message.id}
            className={`d-flex mb-4 ${message.role === "user" ? "justify-content-end" : "justify-content-start"}`}
          >
            {/* content_html is HTML made by OUR server (Markdown -> HTML with kramdown).
                React escapes text by default (security); dangerouslySetInnerHTML says
                "insert this HTML as it is". It's the same as raw() in the old ERB view.
                Only use it with HTML you trust! */}
            <div
              className={`${message.role === "user" ? "user-message" : "assistant-message"} px-3 pb-0 pt-3`}
              dangerouslySetInnerHTML={{ __html: message.content_html }}
            />
          </div>
        ))}

        {/* While waiting for the AI, show a fake "typing" message */}
        {loading && (
          <div className="d-flex justify-content-start mb-4">
            <div className="assistant-message px-3 py-3">
              <span className="spinner-border spinner-border-sm me-2" role="status"></span>
              L'assistant réfléchit...
            </div>
          </div>
        )}
      </div>

      <hr />

      {error && <div className="alert alert-warning">{error}</div>}

      <div className="row">
        {isNew && <h2 className="label">Votre nouvelle demande</h2>}
        <form onSubmit={handleSubmit}>
          {/* Controlled textarea: its value always comes from the state "content".
              onChange runs at each key pressed and saves the new text in the state. */}
          <textarea
            className="form-control mb-3"
            rows="3"
            placeholder="Donnez quelques informations sur ta démarche..."
            value={content}
            onChange={(event) => setContent(event.target.value)}
            disabled={loading}
          />
          <button type="submit" className="button-round" disabled={loading}>
            {loading ? "Envoi..." : "Envoyer mon message"}
          </button>
        </form>
      </div>
    </div>
  );
}
