// ============================================================
// Small helper to talk to our Rails API (/api/v1/...).
// Every page uses it instead of calling fetch() directly,
// so these 3 things are written only once:
//   1. send and receive JSON
//   2. send the CSRF token (Rails security, see below)
//   3. go to the login page if the user is not logged in
// ============================================================

// "export" makes the function usable in other files: import { apiFetch } from "../api";
// "async" means the function can "await" (wait for) the server's answer.
export async function apiFetch(url, options = {}) {
  // CSRF token: Rails puts it in <meta name="csrf-token"> (csrf_meta_tags in the layout).
  // Rails refuses POST/PATCH/DELETE requests without it: it proves the request comes from OUR page.
  const csrfToken = document.querySelector('meta[name="csrf-token"]').content;

  // fetch() sends the HTTP request. "await" waits for the answer before going to the next line.
  // The browser automatically sends the Devise session cookie: that's how Rails knows who we are.
  const response = await fetch(url, {
    ...options, // copy the options given by the caller (method, body...)
    headers: {
      "Content-Type": "application/json", // "I send JSON"
      Accept: "application/json",         // "I want JSON back"
      "X-CSRF-Token": csrfToken,
    },
  });

  // 401 = not logged in (Devise's authenticate_user!): go to the Devise login page.
  // window.location.href makes a full page change (the login page is a Rails page, not React).
  if (response.status === 401) {
    window.location.href = "/users/sign_in";
    throw new Error("Vous devez être connecté.");
  }

  // Any other error (404 not found, 422 invalid data, 500...)
  if (!response.ok) {
    let message = `Erreur ${response.status}`;
    // Our 422 answers contain { errors: [...] }: show them if we can read them
    try {
      const data = await response.json();
      if (data.errors) message = data.errors.join(", ");
    } catch {
      // The answer was not JSON: keep the generic message
    }
    // "throw" stops the function: the page catches this error and displays it
    throw new Error(message);
  }

  // 204 = "No Content" (e.g. after a delete): nothing to read
  if (response.status === 204) return null;

  // Turn the JSON text into a JavaScript object and give it back to the caller
  return response.json();
}
