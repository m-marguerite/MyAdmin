# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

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
- `bin/dev` (or `bin/rails s`): run the dev server (no build step: Sass via sprockets, JS via importmap)
- `bin/rails db:migrate` / `bin/rails db:seed`: seeds create user `bob@gmail.com` / `azerty`
- `bin/rails test`: run all tests. One file: `bin/rails test test/models/step_test.rb`. One test: `bin/rails test test/models/step_test.rb:LINE`
- `bin/rubocop`: lint (config in `.rubocop.yml`, max line length 120; `test/`, `db/`, `config/` are excluded)
- `bin/ci`: full CI pipeline defined in `config/ci.rb` (rubocop, bundler-audit, importmap audit, brakeman, tests, seed replant)

`OPENAI_API_KEY` must be set in `.env` (loaded by dotenv-rails). RubyLLM is configured in `config/initializers/ruby_llm.rb`.

If every test fails with `could not load library ".../plpgsql.dylib"`, Homebrew updated PostgreSQL while the old server was running: `brew services restart postgresql@18`.

## Architecture

### Data model
`User` → has_many `Procedure` (a chat conversation) → has_many `Message` (`role`: "user"/"assistant", `content`) and has_one `Checklist` → has_many `Step` and `Document` (each with a boolean `checked`). `User has_many :checklists, through: :procedures`.

`Step` and `Document` are intentionally kept as two separate models (team decision).

### Two-phase LLM flow (`app/controllers/messages_controller.rb`)
This is the core of the app and spans the messages controller and the `Procedure`/`Checklist` models:

1. `ProceduresController#create` makes an empty procedure named `"Untitled"` and redirects to its show page (the chat).
2. `MessagesController#create` saves the user message, builds a `RubyLLM.chat`, replays every stored message of the procedure into it (`build_conversation_history`), and asks with `SYSTEM_PROMPT` (qualification phase: the LLM asks follow-up questions).
3. When the LLM decides it has enough information, it replies with the exact string `"COMPLETE REQUEST"`. The controller then opens a second chat with `SYSTEM_PROMPT2`, which must return raw JSON (`name`, `description`, `steps[]`, `documents[]`, `sources[]`). The JSON is parsed, a `Checklist` is created, and `Checklist#populate_task` creates the `Step` and `Document` records. The user is redirected to the checklist.
4. Otherwise the assistant reply is stored as a `Message`, and `Procedure#generate_title_from_first_message` replaces `"Untitled"` with an LLM-generated French title.

Changing the JSON shape in `SYSTEM_PROMPT2` requires updating `Checklist#populate_task` (and vice versa). Messages are rendered as Markdown with the `render_markdown` helper.

### Checkbox toggling (Turbo Streams)
Steps and documents are nested under checklists with a member route `PATCH toggle`. `steps/_step` and `documents/_document` both render the shared partial `shared/_checkbox_item` (a small form with `id="step_ID"` / `id="document_ID"` that auto-submits on change). The controller flips the value with `toggle!(:checked)` and responds with `toggle.turbo_stream.erb`, which replaces that one line. No custom JS is involved (`checked_button_controller.js` is only a debug stub).

### Frontend
- Stylesheets follow the Le Wagon template structure: `app/assets/stylesheets/{config,components,pages}` with `_index.scss` files importing partials. Add new partials there and register them in the matching `_index.scss`.
- Stimulus controllers live in `app/javascript/controllers` and are auto-registered via `pin_all_from` in `config/importmap.rb`.

### Tests
- Minitest with fixtures in `test/fixtures/*.yml` (users `bob` and `alice`, password `password`; alice's records are used to check that bob can't see them).
- `sign_in users(:bob)` (Devise helper) is available in controller tests.
- **Never call the real OpenAI API in tests.** Use `fake_llm_answers("answer 1", "answer 2")` from `test/test_helper.rb`: each call to `ask` returns the next answer, in order (e.g. `"COMPLETE REQUEST"` then the checklist JSON).

### Security notes
- `ApplicationController` runs `before_action :authenticate_user!` on every page; only `pages#home` skips it. New public pages need `skip_before_action :authenticate_user!`.
- Records are still fetched with `Model.find(params[:id])` without scoping to `current_user`, so a logged-in user can reach another user's records by ID. Prefer `current_user.checklists.find(params[:id])`.
- `Checklist belongs_to :procedure, dependent: :destroy`: destroying a checklist also destroys its procedure and chat history.
