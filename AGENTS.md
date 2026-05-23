# AGENTS.md

## Stack

- Ruby `4.0.2`, Rails `8.1.3`, PostgreSQL, Node `22.22.0`, Yarn.
- Frontend is Hotwire: Turbo + Stimulus, Tailwind CSS v4 via `@tailwindcss/cli`, JS bundling via esbuild.
- Auth uses Sorcery core only; sessions live under `Authentication::SessionsController` and `config/routes/authentication.rb` is loaded with `draw(:authentication)`.
- RBAC has 3 roles: `admin` (scope 0), `customer` (scope 1), `driver` (scope 2) defined in `Core::User#scope`. Each namespace (`Admin::`, `Customer::`, `Driver::`) has a `BaseController` that enforces `authorize_role!` via `before_action` — wrong-role access returns `head :forbidden` (HTTP 403).
- ViewComponent is used for UI components under `app/components/` with specs under `spec/components/`.

## Commands

- Setup/update deps and DB without starting a server: `bin/setup --skip-server`.
- `bin/setup` without `--skip-server` ends by execing `bin/dev`.
- `bin/dev` runs foreman with `Procfile.dev` (web: rails server, js: yarn build --watch, css: yarn build:css --watch, worker: GoodJob); foreman is installed automatically on first run.
- JS build: `yarn build`; CSS build: `yarn build:css`; both write to `app/assets/builds/`.
- Test a file or folder with `bin/rspec spec/path`; a `bin/rspec` binstub exists.
- Lint Ruby with `bin/rubocop`; security scan with `bin/brakeman --quiet --no-pager`.
- Local `bin/ci` runs `bin/setup --skip-server`, `bin/rubocop`, `bin/importmap audit`, and Brakeman, but `bin/importmap` is not present in this repo right now.

## CI And Verification

- GitHub CI has separate jobs for Brakeman, RuboCop, and RSpec; the test job uses Postgres 16 and `DATABASE_URL=postgres://postgres:postgres@localhost:5432/kathy_test`.
- CI test order is: `yarn install --frozen-lockfile`, `bin/rails db:schema:load`, `bundle exec rails generate rails_icons:sync --libraries=lucide`, `bundle exec rails assets:precompile`, `bundle exec rspec`, then `bundle exec undercover`.
- Undercover uses SimpleCov branch coverage from `spec/support/undercover.rb`; changed uncovered lines can fail CI.
- System specs use Cuprite headless Chrome at `1200x800`; default driver is `rack_test`, JS driver is `:cuprite`.

## Architecture Conventions

- Domain models are namespaced with table prefixes; active code currently has `Core::` using `core_` via `app/models/core.rb`.
- Keep controller logic thin and delegate behavior to services in `app/services/<namespace>/...` exposing `#call`.
- `acts_as_tenant` is the intended tenant boundary; tenant should come from authenticated user context, not subdomain/header assumptions.
- Ransack search param is `:query`, not the default `:q`.
- Pagy defaults live in `config/initializers/pagy.rb`: default `limit` is 25, client `max_limit` is 50, and datatable row selectors should offer `[5, 10, 25, 50]`. Do not add per-controller `rows_limit` whitelist helpers; let Pagy resolve and clamp `params[:limit]`.
- RubyLLM conventions from `CLAUDE.md`: tools in `app/tools/`, agents in `app/agents/`, prompts in `app/prompts/`, schemas in `app/schemas/`; these directories may not exist yet.
- WhatsApp webhooks are not implemented; add them under `app/controllers/webhooks/` when needed.
- Every controller under `app/controllers/admin/`, `app/controllers/customer/`, or `app/controllers/driver/` MUST inherit from its namespace's `BaseController` — that is what enforces `authorize_role!`. Never create a controller in these namespaces that inherits directly from `ApplicationController`.
- Admin modals use Turbo Frame pattern: layout provides `turbo_frame_tag :modal`, links use `data-turbo-frame="modal"`, Stimulus `modal_controller` opens `<dialog>` on `connect()`, Turbo Stream clears modal and calls `turbo_stream.refresh request_id: nil` on success so `index` reloads the listing. No per-row pre-rendered modals, no `params[:modal]` branching, no loading index collections or listing helpers from `create`/`update` just to render tables.
- Admin modal forms use shared CSS classes from `modal_form.css`: `admin-modal-form`, `admin-modal-form__fields`, `admin-modal-form__field`, `admin-modal-form__field--full`, `admin-modal-form__field--half`, `admin-modal-form__field--check`, `admin-modal-form__errors`, `admin-modal-form__actions`, `admin-modal-form__btn`/`--primary`/`--secondary`. Never create resource-specific modal form CSS. The `modal:` local on form partials is deprecated in favor of these shared classes.

## Specs

- Preserve the repo spec templates in `.claude/rules/specs/`; they contain non-default testing rules.
- Service specs must not insert DB records; use `instance_double` or `build_stubbed`, and mock collaborators.
- Controller specs must not insert DB records; assert status/render/redirect and service invocation.
- System specs may use `create`; reserve `js: true` for real Stimulus/Turbo behavior and assert visible browser behavior only.
- Factories are namespaced, e.g. `:core_user`, `:core_tenant`, with explicit `class: "Core::..."`.

## Migrations And Generated Files

- `strong_migrations` is enabled with `start_after = 20260502210008`, 10s lock timeout, 1h statement timeout, and auto-analyze.
- After schema changes, run `bin/rails annotaterb:models:update`; annotations are expected before model/factory/spec class definitions.
- After adding Stimulus controllers, update `app/javascript/controllers/index.js` with `bin/rails stimulus:manifest:update` or generate via Rails.
- Rails Icons defaults to Lucide; CI syncs icons with `rails generate rails_icons:sync --libraries=lucide` before assets.

## Config And Deploy Notes

- Active Storage uses local disk in development/test and Cloudflare R2 in production; R2 credentials live in encrypted credentials under `cloudflare.r2.*`.
- `config/initializers/aws.rb` disables unsupported S3 checksum behavior for Cloudflare R2 compatibility.
- Production deploy is Kamal to `app.kodim.tech`; `.github/workflows/deploy.yml` runs only after successful CI on `main`.
- Repo-local OpenCode skills live under `.opencode/skills/`; `sdd-implement` implements `.claude/plans/*.md` plan files following the SDD red-green workflow.

## Context Files

The following directories contain architecture documentation and implementation rules.
Load them as context at the start of any session to avoid re-exploring the codebase:

- `.claude/docs/` — architecture, auth, multi-tenancy, conventions, phases
- `.claude/rules/` — implementation rules per layer (models, services, components, factories, jobs)
- `.claude/rules/specs/` — spec templates (models, services, controllers, system specs)

> When updating `CLAUDE.md`, update `AGENTS.md` in the same commit. They are the single source of truth for Claude Code and OpenCode respectively.
