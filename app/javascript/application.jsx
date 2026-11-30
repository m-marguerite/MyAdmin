// ============================================================
// ENTRY POINT of our JavaScript.
// esbuild starts from this file, follows every "import", and builds
// ONE file: app/assets/builds/application.js (loaded by the Rails layout).
// ============================================================

// Bootstrap's JavaScript (navbar burger menu, closing the flash alerts)
import "bootstrap";

// createRoot is the function that "plugs" React into an HTML element
import { createRoot } from "react-dom/client";

// Our main component (it contains all the pages)
import App from "./components/App";

// 1. Find the empty <div id="root"> sent by Rails (app/views/pages/app.html.erb)
const rootElement = document.getElementById("root");

// 2. Devise pages (login, sign up) don't have this div: in that case we do nothing
if (rootElement) {
  // 3. Read who is logged in. data-user-email="..." in HTML becomes dataset.userEmail in JS.
  //    It's an empty string "" when nobody is logged in.
  const userEmail = rootElement.dataset.userEmail;

  // 4. Ask React to draw the <App /> component inside the div.
  //    userEmail={userEmail} passes the value to App as a "prop" (like an argument to a function).
  createRoot(rootElement).render(<App userEmail={userEmail} />);
}
