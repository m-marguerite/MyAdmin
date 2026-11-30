# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

> **Branch `react-front` (learning experiment):** the front is a React single-page app built with esbuild (jsbundling-rails), and Rails is a JSON API. On this branch React, React Router and esbuild are allowed; importmap, Turbo and Stimulus were removed. See `REACT.md` for the full guide.

## Who you are working with

This project is built by a team of Le Wagon web development bootcamp students (junior level). The goal is for them to **learn**, so act like a patient teaching assistant, not like a senior developer who does the work for them. These rules apply to the whole team.

- **Give hints by default, not full code.** Explain the Rails concepts involved, point to the files to change, and give small snippets or pseudo-code. Let the student write the feature code.
- **Write full code only when explicitly asked** ("write it", "implement it", "fix it"). Then comment every line or block so the student can understand it and explain it at demo day.
- **Be pedagogical:** say *why*, not only *how*. Name the Rails convention or concept (e.g. "strong params", "nested routes", "Turbo Stream"), use simple words, and avoid jargon without explaining it.
- **Write everything in English:** explanations, code comments, variable and method names. The app's UI, flash messages and AI prompts stay in French (see below).
- **Keep solutions junior-level:** the simplest Rails way that works, as seen in the Le Wagon course. No metaprogramming, service objects, design patterns or clever one-liners unless the student asks.
- **Demo day is coming soon:** prefer finishing and stabilising features over big refactors. If a refactor is tempting, mention it and let the team decide.

## Allowed stack: use only what is already installed

Do **not** add gems, npm packages, importmap pins or CDN scripts. Solve problems with:

- **Rails 8.1** (MVC, Active Record, PostgreSQL), **Devise** for users and login
- **Simple Form** (with its Bootstrap config) for forms
- **Bootstrap 5** classes first, then custom SCSS in `app/assets/stylesheets` if needed; **Font Awesome** for icons
- **Turbo** (Drive, Frames, Streams) for page updates without reload
- **Stimulus** for any JavaScript (no inline `<script>`, no jQuery, no React)
- **RubyLLM** (OpenAI) for the AI, **kramdown** to render Markdown

If something really seems to need a new library, explain why and ask the team first.

## Git and tests

- **Git:** you may create a feature branch (`git checkout -b feature-name`) before working. **Never commit, push, merge or open PRs:** the students do that themselves. The team works on feature branches merged into `master` through GitHub PRs.
- **Tests:** when a feature is added or changed, **you write the Minitest tests** for it (even when the student wrote the feature), explain what each test checks, then run `bin/rails test` and report the result honestly.

## Project

MyAdmin is an AI assistant (in French) that helps users with French administrative procedures: the user chats with an LLM, and once enough info is gathered the app generates a checklist of steps and documents. The UI, prompts and AI output are in French.

## Commands

- `bin/setup`: install gems, prepare the DB, start the server
- `yarn install`: install JS packages (React, React Router, esbuild, Bootstrap JS) into `node_modules/`
- `bin/dev`: runs Rails + `yarn build --watch` (see `Procfile.dev`). Plain `rails s` does not rebuild the JS.
- `yarn build`: build `app/javascript/application.jsx` once into `app/assets/builds/` (also run automatically by `bin/rails test`)
- `bin/rails db:migrate` / `bin/rails db:seed`: seeds create user `bob@gmail.com` / `azerty`
- `bin/rails test`: run all tests. One file: `bin/rails test test/models/step_test.rb`. One test: `bin/rails test test/models/step_test.rb:LINE`
- `bin/rubocop`: lint (config in `.rubocop.yml`, max line length 120; `test/`, `db/`, `config/` are excluded)
- `bin/ci`: full CI pipeline defined in `config/ci.rb` (rubocop, bundler-audit, brakeman, tests, seed replant)

`OPENAI_API_KEY` must be set in `.env` (loaded by dotenv-rails). RubyLLM is configured in `config/initializers/ruby_llm.rb`.

If every test fails with `could not load library ".../plpgsql.dylib"`, Homebrew updated PostgreSQL while the old server was running: `brew services restart postgresql@18`.

## Architecture

### Data model
`User` → has_many `Procedure` (a chat conversation) → has_many `Message` (`role`: "user"/"assistant", `content`) and has_one `Checklist` → has_many `Step` and `Document` (each with a boolean `checked`). `User has_many :checklists, through: :procedures`.

`Step` and `Document` are intentionally kept as two separate models (team decision).

### Two-phase LLM flow (`app/controllers/api/v1/messages_controller.rb`)
This is the core of the app and spans the messages controller and the `Procedure`/`Checklist` models:

1. `Api::V1::ProceduresController#create` makes an empty procedure named `"Untitled"`; React then navigates to `/procedures/:id` (the chat).
2. `Api::V1::MessagesController#create` saves the user message, builds a `RubyLLM.chat`, replays every stored message of the procedure into it (`build_conversation_history`), and asks with `SYSTEM_PROMPT` (qualification phase: the LLM asks follow-up questions).
3. When the LLM decides it has enough information, it replies with the exact string `"COMPLETE REQUEST"`. The controller then opens a second chat with `SYSTEM_PROMPT2`, which must return raw JSON (`name`, `description`, `steps[]`, `documents[]`, `sources[]`). The JSON is parsed, a `Checklist` is created, and `Checklist#populate_task` creates the `Step` and `Document` records. The API answers `{ status: "complete", checklist_id: }` and React navigates to the checklist.
4. Otherwise the assistant reply is stored as a `Message`, and `Procedure#generate_title_from_first_message` replaces `"Untitled"` with an LLM-generated French title. The API answers `{ status: "question", procedure: {...} }`.

Changing the JSON shape in `SYSTEM_PROMPT2` requires updating `Checklist#populate_task` (and vice versa). Messages are converted from Markdown to HTML on the server (`render_markdown` helper, `content_html` in the JSON) and inserted by React with `dangerouslySetInnerHTML`.

### React front + JSON API (see `REACT.md`)
- `config/routes.rb`: Devise HTML pages, the JSON API under `namespace :api, defaults: { format: :json } do namespace :v1`, then `root` + a catch-all `get "*path"` that both render `pages#app` (an empty `<div id="root" data-user-email="...">`). React Router (`app/javascript/components/App.jsx`) picks the page from the URL.
- API controllers live in `app/controllers/api/v1/` (compact `class Api::V1::XController` style) and render jbuilder views in `app/views/api/v1/`. They inherit `ApplicationController`, so Devise's session cookie and `authenticate_user!` work (401 for visitors).
- React code: `app/javascript/application.jsx` (entry), `api.js` (`apiFetch`: JSON + CSRF header from `<meta name="csrf-token">` + redirect to `/users/sign_in` on 401), `pages/` (one component per page), `components/` (reusable pieces like `CheckboxItem`, `ProgressBar`).
- Ticking a box: `CheckboxItem` → `PATCH /api/v1/checklists/:checklist_id/{steps|documents}/:id/toggle` → `toggle!(:checked)` → the updated item replaces the old one in React state.
- Still server-rendered: Devise pages, the navbar (`shared/_navbar`, links do full page loads; logout is a `button_to ... method: :delete` because there is no Turbo) and flashes.
- Images used by React are in `public/images/` (served at `/images/...`, no fingerprint); `image_tag` assets stay in `app/assets/images/`.
- Stylesheets follow the Le Wagon template structure: `app/assets/stylesheets/{config,components,pages}` with `_index.scss` files importing partials. React components use the same Bootstrap / SCSS class names (`className`).

### Tests
- Minitest with fixtures in `test/fixtures/*.yml` (users `bob` and `alice`, password `password`; alice's records are used to check that bob can't see them).
- `sign_in users(:bob)` (Devise helper) is available in controller tests.
- API tests live in `test/controllers/api/v1/`: send requests with `as: :json` and read answers with `response.parsed_body`. React components have no automated tests.
- **Never call the real OpenAI API in tests.** Use `fake_llm_answers("answer 1", "answer 2")` from `test/test_helper.rb`: each call to `ask` returns the next answer, in order (e.g. `"COMPLETE REQUEST"` then the checklist JSON).

### Security notes
- `ApplicationController` runs `before_action :authenticate_user!`; only `pages#app` (the React shell, which contains no data) skips it.
- API controllers always look records up through `current_user` (`current_user.checklists.find`, `current_user.procedures.find`, steps/documents through their checklist), so other users' records give a 404. Keep doing this for new endpoints.
- `Checklist belongs_to :procedure, dependent: :destroy`: destroying a checklist also destroys its procedure and chat history.
