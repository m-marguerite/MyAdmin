# React in MyAdmin: a beginner's guide

This branch (`react-front`) replaces the ERB views with **React**. Rails still does the work (database, Devise, AI), but it now only **sends JSON**; React draws the pages in the browser.

## 1. How a page is displayed now

Before (classic Rails):
```
Browser ──GET /checklists/3──▶ Rails controller ──▶ ERB view ──▶ full HTML page
```

Now (React "single-page app"):
```
1. Browser ──GET /checklists/3──▶ Rails (catch-all route) ──▶ pages/app.html.erb: an EMPTY <div id="root">
                                                              + the JS file built by esbuild
2. React starts, reads the URL "/checklists/3" and shows <ChecklistPage />
3. ChecklistPage ──fetch GET /api/v1/checklists/3──▶ Rails API ──▶ JSON { name, steps, documents }
4. React draws the checklist with this JSON
5. Clicking a <Link> changes the URL WITHOUT reloading: React just shows another component
```

## 2. Running the app

| Command | What it does |
|---|---|
| `yarn install` | Installs the JS packages listed in `package.json` (into `node_modules/`, not committed). Run it after pulling this branch. |
| `bin/dev` | Starts **2 processes** (see `Procfile.dev`): the Rails server + `yarn build --watch`, which rebuilds the JS each time you save a `.jsx` file. Refresh the page to see your change. |
| `yarn build` | Builds the JS once into `app/assets/builds/application.js` |
| `bin/rails test` | Builds the JS, then runs the Rails tests (the API is tested, not the React components) |

⚠️ If you start only `rails s`, your React changes won't be rebuilt. Use `bin/dev`.

## 3. Where things are

```
app/javascript/
├── application.jsx        ← entry point: plugs React into <div id="root">
├── api.js                 ← apiFetch(): talks to the Rails API (JSON + CSRF + login redirect)
├── components/
│   ├── App.jsx            ← the "routes.rb" of React (React Router)
│   ├── CheckboxItem.jsx   ← one checkbox line (old shared/_checkbox_item partial)
│   └── ProgressBar.jsx    ← "2 / 3 terminés" bar
└── pages/                 ← one component per page (old ERB views)
    ├── HomePage.jsx
    ├── ChecklistsPage.jsx
    ├── ChecklistPage.jsx
    └── ProcedurePage.jsx   ← the AI chat

app/controllers/api/v1/    ← the Rails API (JSON), protected by Devise
app/views/api/v1/          ← jbuilder files: they decide what the JSON looks like
app/views/pages/app.html.erb ← the only HTML page of the React app
public/images/             ← images used by React (served at /images/...)
```

Still classic Rails (no React): the Devise pages (login, sign up), the navbar and the flash messages (in the layout).

## 4. React concepts, with the file where you can see them

### JSX: HTML inside JavaScript
```jsx
return <h1 className="title">{checklist.name}</h1>;
```
- It looks like HTML, but it's JavaScript. esbuild translates it because browsers don't understand JSX.
- `className` instead of `class` (because `class` is a JavaScript word).
- `{ }` inserts JavaScript, like `<%= %>` in ERB.

See any file in `pages/`.

### Components: functions that return JSX
```jsx
export default function ProgressBar({ done, total }) { return <div>...</div>; }
```
- A component is a **reusable piece of page**, like a partial. Its name starts with a capital letter.
- You use it like an HTML tag: `<ProgressBar done={2} total={3} />`.

See `components/ProgressBar.jsx`.

### Props: the arguments of a component
- `done={2}` sends a value to the component, which reads it with `function ProgressBar({ done, total })`.
- Props are like the `locals:` of a partial. A component **never changes its props**.
- You can also pass a **function** as a prop: `onToggle={() => toggleItem("steps", step)}`. The child calls it, and the parent decides what to do.

See `CheckboxItem` used in `pages/ChecklistPage.jsx`.

### State: data that changes over time (`useState`)
```jsx
const [loading, setLoading] = useState(false);
```
- `loading` is the current value. `setLoading(true)` changes it, and **React redraws the component automatically**. That's the magic of React: you never touch the HTML yourself; you change the state and the page follows.
- Never modify state directly (`checklist.steps[0].checked = true` ❌). Always give React a **new** value, as `setChecklist({...checklist, ...})` and `.map()` / `.filter()` do.

See `toggleItem` in `pages/ChecklistPage.jsx` and `deleteChecklist` in `pages/ChecklistsPage.jsx`.

### Computed values: no state needed
- If a value can be calculated from the state (like "2 / 3 terminés"), just calculate it at each display, as `doneCount` does in `ChecklistPage.jsx`.
- That's why the progress bar updates by itself when a box is ticked.

### `useEffect`: run code after the display (loading data)
```jsx
useEffect(() => {
  apiFetch(`/api/v1/checklists/${id}`).then((data) => setChecklist(data));
}, [id]);
```
- The component first displays "Chargement...", then the effect fetches the JSON and saves it in the state, and React redraws with the data.
- The array at the end (`[id]`) says **when** to run it again: `[]` means once, `[id]` means each time `id` changes.

### Events
- `onClick={startProcedure}`, `onChange={...}`, `onSubmit={handleSubmit}`: React calls your function.
- Write `onClick={startProcedure}`, without `()`. With `()`, the function would run immediately, during the display.

See `pages/HomePage.jsx` and `pages/ProcedurePage.jsx`.

### Lists: `.map()` and `key`
```jsx
{checklist.steps.map((step) => <CheckboxItem key={step.id} ... />)}
```
- This is the JSX version of `<% @checklist.steps.each do |step| %>`.
- React needs a unique `key` on each item to know which line changed.

### Conditional display
- `{error && <div>{error}</div>}` shows the div only if `error` is set.
- `{userEmail ? <button>...</button> : <a>...</a>}` is an if / else.

### Controlled forms
```jsx
<textarea value={content} onChange={(e) => setContent(e.target.value)} />
```
- The text typed by the user lives in the state. `event.preventDefault()` in `onSubmit` stops the browser from reloading the page.

See `pages/ProcedurePage.jsx`.

### React Router: pages without reloading
- `<Route path="/checklists/:id" element={<ChecklistPage />} />` (`components/App.jsx`) is like `get "/checklists/:id"` in `routes.rb`.
- `useParams()` reads `:id`, like `params[:id]`.
- `<Link to="/checklists">` changes page without reloading. `navigate("/procedures/3")` does the same from code, like `redirect_to`.
- Use a normal `<a href>` for Rails pages (Devise login), because React doesn't know them.

## 5. How React and Rails talk to each other

- **JSON API:** controllers in `app/controllers/api/v1/` and jbuilder views in `app/views/api/v1/`. `defaults: { format: :json }` in `routes.rb` makes every answer JSON.
- **Who is logged in?**
  - The Devise session **cookie** is sent automatically by the browser with every `fetch`, so `current_user` works in the API exactly as before.
  - React learns the user's email from `data-user-email` on `<div id="root">`.
- **CSRF token:** Rails refuses POST/PATCH/DELETE requests without it. `api.js` reads it from `<meta name="csrf-token">` and sends it in the `X-CSRF-Token` header.
- **Security:**
  - Every API controller searches through `current_user` (`current_user.checklists.find(...)`), so a user gets a 404 on other users' data.
  - A visitor gets a 401, and `apiFetch` then sends them to the login page.
- **Status codes used:**

| Code | Meaning |
|---|---|
| 200 | OK |
| 201 | created |
| 204 | deleted, nothing to send back |
| 401 | not logged in |
| 404 | not found or not yours |
| 422 | invalid data |

## 6. Good exercises to practise

1. Show "Aucune étape" when a checklist has no steps (conditional display).
2. Add a "Tout cocher" button on the checklist page (event + state + several API calls).
3. Make the navbar a React component with `<Link>` (so it no longer reloads the page).
4. Show the number of steps of each checklist on the list page (add it to `index.json.jbuilder`, then display it).
