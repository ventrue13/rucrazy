# Agent Guidelines for this Repository

This document orients agentic coding agents (and human contributors) to the mad Flutter app repository.
It collects the most important build/test commands, coding style rules, commit and safety policies, and practical
guidance so automated agents make safe, consistent edits.

--

1) Quick commands (local development)
- Install dependencies: `flutter pub get`
- Run app (debug): `flutter run` (use `-d <device-id>` to select device)
- Run analyzer (static analysis): `flutter analyze`
- Run all tests: `flutter test`
- Run a single test file: `flutter test test/path/to/file_test.dart`
- Run a single test case by name: `flutter test --name "partial test name"`
- Run a single test with verbose stack traces: `flutter test test/foo_test.dart -r expanded`
- Update golden files for a test: `flutter test --update-goldens test/my_widget_test.dart`
- Format code: `dart format .` (run before committing)
- Check outdated deps: `flutter pub outdated`
- Upgrade deps: `flutter pub upgrade`

2) Recommended build/test flow for agents
- Fetch latest main and rebase: `git fetch origin && git rebase origin/main`
- Run: `flutter pub get`
- Enforce formatting: `dart format .`
- Run static analysis: `flutter analyze` and fix errors/warnings
- Run focused tests first: `flutter test test/<module>_test.dart`
- If tests fail: run the failing file locally, inspect stack traces, add/adjust mocks, and re-run
- Create a feature branch and open a PR with a short description and testing notes

3) Commit, branch and PR rules
- Branch naming: use `feature/`, `fix/`, or `chore/` prefixes, e.g. `feature/onboarding`
- Commit message prefix for agent-created commits: `[v0.x.x/oc] ` then conventional message: `type(scope): short description`
  - Example: `[v0.3.1/oc] feat(auth): add google sign-in flow`
- Do NOT amend public commits or force-push unless explicitly approved
- Include test instructions and list of changed files in the PR description
- Keep each commit focussed and atomic when possible

4) File layout and import conventions
- Project layout (convention):
  - `lib/main.dart` — app entry and routing
  - `lib/page/` — full-screen pages
  - `lib/module/` — feature modules and sub-pages
  - `lib/model/` — data models mapping DB rows
  - `lib/utils/` — pure helpers
  - `assets/` — static JSON, images, etc.
- Import ordering (3 groups, each group alphabetized):
  1. Dart SDK imports (e.g., `dart:async`, `dart:convert`)
  2. Pub package imports (e.g., `package:flutter/...`)
  3. Local relative imports (e.g., `../model/profile.dart`)
- Prefer relative imports for internal modules inside `lib/` to keep refactors easier
- Keep import blocks compact and avoid unused imports; the analyzer will catch them

5) Formatting, types and null-safety
- Run `dart format .` before committing
- Prefer immutable fields: use `final` for instance fields and `const` for compile-time constants/widgets
- Use explicit types on public APIs, models, and top-level functions. For `async` methods that don't return, use `Future<void>`
- Prefer non-nullable types; for optional values use `T?` and guard access with null checks
- Use `late` only when you can guarantee initialization before use; prefer constructor-initialized final fields

6) Naming conventions
- Files: snake_case (e.g., `profile_onboarding.dart`)
- Classes & enums: PascalCase (e.g., `ProfileOnboardingPage`)
- Constants: SCREAMING_SNAKE_CASE (or top-level `const kPrimaryColor` style) — be consistent across the repo
- Private members: prefix with underscore (e.g., `_loadData`)
- Methods, variables: lowerCamelCase; avoid abbreviations unless domain standard
- Widgets: suffix stateful widgets with `State` class: `class FooWidget extends StatefulWidget` + `class _FooWidgetState extends State<FooWidget>`

7) Widgets, state and lifecycle
- Prefer `const` constructors when possible for widgets
- Keep `build()` concise; extract subtrees into private widgets or helper methods like `_buildHeader()`
- Dispose controllers (e.g., `TextEditingController`, `AnimationController`) in `dispose()`
- Check `mounted` before calling `setState()` inside async callbacks
- Favor composition over large widgets; split complex UIs into smaller, testable widgets

8) Error handling and logging
- Wrap network and I/O operations in try/catch and handle expected failure cases explicitly
- Prefer returning typed error results or using Result/Either patterns for recoverable failures
- Log with `debugPrint(...)` or a logging package (e.g., `logger`) and avoid printing secrets
- Surface user-friendly errors to users with `ScaffoldMessenger.of(context).showSnackBar(...)` and avoid raw exception text in UIs
- For unexpected errors, capture enough context in logs to reproduce but avoid leaking PII or secrets

9) Supabase and DB schema guidance
- Use the global `supabase` object from `lib/data.dart` for DB/storage/auth operations
- For single-row queries: `.maybeSingle()` if the row may be missing; `.single()` if presence is guaranteed
- Store avatar URLs in `avatar_url` column; keep bucket name configurable via constants or env
- For private storage, generate signed URLs via `createSignedUrl` where appropriate
- Schema changes: prefer additive migrations (ADD COLUMN). When producing SQL migrations:
  - Add files under `supabase/` (e.g., `supabase/2026_01_add_age_to_users.sql`) with rollback SQL
  - Agents MUST NOT apply schema changes directly — produce migration files and a short README for maintainers

10) Tests and test conventions
- Tests live under `test/` and filenames end with `_test.dart`
- Use `flutter_test` for widget tests (`testWidgets`) and `test` for pure unit tests
- Run a single test file: `flutter test test/foo_test.dart`
- Run a single test case by name: `flutter test --name "partial test name"`
- Use `setUp` / `tearDown` and avoid global mutable state in tests
- Prefer deterministic tests: avoid fragile timing-based expectations; use dependency injection or mocks for network/async behavior
- For golden tests, use `--update-goldens` explicitly and add notes in the PR when updating goldens

11) Linting and static analysis
- Repo uses `flutter_lints` (or equivalent). Run `flutter analyze` and fix high-severity issues before committing
- Run `dart format .` to enforce style
- Consider adding a CI job to enforce `dart format` and `flutter analyze` before merging

12) Assets, localization and large JSON
- Register assets in `pubspec.yaml` under `flutter.assets`
- For large JSON or regional lists place files in `assets/` and load via `rootBundle.loadString(...)`
- For localization prefer `intl` or similar tooling; keep localized strings in ARB/json with clear keys

13) Platform-specific notes
- Web: guard native plugin code with `kIsWeb` and conditional imports
- Desktop/Windows: ensure developer mode / symlink support for plugin builds
- Mobile: avoid platform-specific code paths unless required; keep code guarded and well-tested

14) Cursor / Copilot rules
- If `.cursor/rules/` or `.cursorrules` exist, follow them — they may contain repository-specific agent constraints
- If `.github/copilot-instructions.md` exists, follow its guidance for AI-assisted changes
- Current repository scan: no Cursor rules found and no `.github/copilot-instructions.md` detected (agents should re-check before making large changes)

15) Security and privacy
- Never commit secrets (env files, credentials). Use environment variables or CI secrets
- Review storage and DB permission changes carefully; avoid exposing private buckets
- When logging, avoid PII and sensitive tokens. Use redaction or safe logging strategies

16) Agent safety and Git rules
- Agents must not run destructive git commands (no `git reset --hard`, no force pushes) unless explicitly authorized
- Do not amend public commits. Create new commits for fixes
- When committing, include relevant tests and explain how to verify the change
- If pre-commit hooks fail, fix the root cause and create a NEW commit instead of amending

17) When an agent should ask questions
- Ask a single targeted question only when blocked after trying reasonable defaults
- Typical blockers:
  - Destructive changes or DB migrations that touch production schemas
  - Credentials or secrets needed to run services
  - Ambiguous UX/flow or security-sensitive choices
- If you must ask, provide a recommended default and explain the impact of each choice

18) Example commit flow and verification
- Create branch: `git checkout -b feature/short-description`
- Run: `flutter pub get && dart format . && flutter analyze && flutter test test/affected_test.dart`
- Stage and commit: `git add . && git commit -m "[v0.x.x/oc] fix(module): short summary"`
- In PR description add: summary, files changed, test instructions, and any special verification steps

19) Suggested agent behavior checklist (for automated agents)
- [ ] Read `AGENTS.md` before making changes
- [ ] Run `flutter pub get` and `dart format .`
- [ ] Run `flutter analyze` and fix issues of severity `error` and `warning` before committing
- [ ] Run the focused tests locally and ensure they pass
- [ ] Produce small, reviewable commits with a descriptive message
- [ ] If creating DB migrations, only produce SQL files under `supabase/` and include rollback steps (do not apply them)

Notes:
- There is a `database.md` referenced by maintainers; agents should review it if present in the repo root to understand DB conventions (schema naming, typical tables). If you need to change the Supabase schema, produce additive SQL migration files under `supabase/` and include rollback statements.
- If you want this converted into a PR template, CI workflow, or need a SQL migration scaffold under `supabase/`, request it explicitly and I will prepare the files.

End of AGENTS.md
