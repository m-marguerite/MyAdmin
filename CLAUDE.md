# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

MyAdmin is a Le Wagon bootcamp team project (Rails 8.1, PostgreSQL, Devise, Bootstrap 5, Simple Form, Hotwire/Stimulus via importmap). It is an AI assistant (in French) that helps users with French administrative procedures: the user chats with an LLM, and once enough info is gathered the app generates a checklist of steps and documents. The UI, prompts and AI output are in French.

Work is done on feature branches merged into `master` through GitHub PRs.

## Commands

- `bin/setup` — install gems, prepare the DB, start the server
- `bin/dev` (or `bin/rails s`) — run the dev server (no Procfile; assets are served by sprockets/sassc, JS by importmap, no build step)
- `bin/rails db:migrate` / `bin/rails db:seed` — seeds create user `bob@gmail.com` / `azerty`
- `bin/rails test` — run all tests (Minitest); single file: `bin/rails test test/models/step_test.rb`; single test: `bin/rails test test/models/step_test.rb:LINE`
- `bin/rubocop` — lint (config in `.rubocop.yml`, max line length 120; `test/`, `db/`, `config/` are excluded)
- `bin/ci` — full CI pipeline defined in `config/ci.rb` (rubocop, bundler-audit, importmap audit, brakeman, tests, seed replant)

`OPENAI_API_KEY` must be set in `.env` (loaded by dotenv-rails) — RubyLLM is configured for OpenAI in `config/initializers/ruby_llm.rb`.

## Architecture

### Data model
`User` → has_many `Procedure` (a chat conversation) → has_many `Message` (`role`: "user"/"assistant", `content`) and has_one `Checklist` → has_many `Step` and `Document` (each with a boolean `checked`). `User has_many :checklists, through: :procedures`.

### Two-phase LLM flow (`app/controllers/messages_controller.rb`)
This is the core of the app and spans the messages controller and the `Procedure`/`Checklist` models:

1. `ProceduresController#create` makes an empty procedure named `"Untitled"` and redirects to its show page (the chat).
2. `MessagesController#create` saves the user message, builds a `RubyLLM.chat`, replays every stored message of the procedure into it (`build_conversation_history`), and asks with `SYSTEM_PROMPT` (qualification phase: the LLM asks follow-up questions).
3. When the LLM decides it has enough information, it replies with the exact string `"COMPLETE REQUEST"`. The controller then opens a second chat with `SYSTEM_PROMPT2`, which must return raw JSON (`name`, `description`, `steps[]`, `documents[]`, `sources[]`). The JSON is parsed, a `Checklist` is created, and `Checklist#populate_task` creates the `Step` and `Document` records. The user is redirected to the checklist.
4. Otherwise the assistant reply is stored as a `Message`, and `Procedure#generate_title_from_first_message` replaces `"Untitled"` with an LLM-generated French title.

Changing the JSON shape in `SYSTEM_PROMPT2` requires updating `Checklist#populate_task` (and vice versa). Assistant messages are rendered as Markdown (kramdown + GFM + rouge are in the Gemfile).

### Checkbox toggling (Turbo Streams)
Steps and documents are nested under checklists with a member route `PATCH toggle`. Each `_step` / `_document` partial is its own small form (`id="step_#{id}"`) that auto-submits on change; the controller flips `checked` and responds with `toggle.turbo_stream.erb`, which replaces that partial. No custom JS is involved (`checked_button_controller.js` is only a debug stub).

### Frontend
- Stylesheets follow the Le Wagon template structure: `app/assets/stylesheets/{config,components,pages}` with `_index.scss` files importing partials. Add new partials there and register them in the matching `_index.scss`.
- Stimulus controllers live in `app/javascript/controllers` and are auto-registered via `pin_all_from` in `config/importmap.rb`.

### Notes
- `ApplicationController` runs `before_action :authenticate_user!` on every page; only `pages#home` skips it. New public pages need `skip_before_action :authenticate_user!`.
- Records are still fetched with `Model.find(params[:id])` without scoping to `current_user`, so a logged-in user can reach another user's records by ID.
- `Checklist belongs_to :procedure, dependent: :destroy` — destroying a checklist also destroys its procedure.
