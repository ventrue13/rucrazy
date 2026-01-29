# Agent Guidelines for this Repository

This document orients agentic coding agents (and human contributors) to the mad Flutter app repository.
It collects the most important build/test commands, coding style rules, commit and safety policies, and practical
guidance so automated agents make safe, consistent edits.

--

1) Quick commands

- Install dependencies: `flutter pub get`
- Run app (debug): `flutter run` (specify device with `-d` if needed)
- Run analyzer: `flutter analyze`
- Run all tests: `flutter test`
- Run a single test file: `flutter test test/path/to/file_test.dart`
- Run a single test case by name: `flutter test --name "partial test name"`
- Update golden files: `flutter test --update-goldens test/my_widget_test.dart`
- Format code: `dart format .` (run before committing)
- Check outdated deps: `flutter pub outdated`
- Upgrade deps: `flutter pub upgrade`

2) Recommended build/test flow for agents

- Pull latest main and run `flutter pub get`.
- Run `dart format .` then `flutter analyze` and resolve analyzer errors/warnings.
- Run focused tests first: `flutter test test/<module>_test.dart`.
- If tests fail, run the failing file locally and inspect stack traces; add mocks where appropriate.
- Commit on a feature branch and open a PR with a short description and testing notes.

3) Commit, branch and PR rules

- Branch naming: use `feature/`, `fix/`, or `chore/` prefixes, e.g. `feature/onboarding`.
- Commit message prefix: automated-agent commits must start with the release tag: `[v0.x.x/oc] ` then `type(scope): short description`.
  Example: `[v0.3.1/oc] feat(onboarding): add profile onboarding UI`.
- Avoid amending commits or force-pushing unless explicitly requested and approved.
- Include test instructions in PR description and list files that changed.

4) File layout and import conventions

- Top-level layout (convention):
  - `lib/main.dart` — app entry and routing
  - `lib/page/` — full-screen pages
  - `lib/module/` — feature modules and sub-pages
  - `lib/model/` — data models mapping DB rows
  - `lib/utils/` — pure helpers
  - `assets/` — static JSON, images, etc.
- Import ordering (three groups):
  1. Dart SDK imports (e.g., `dart:async`, `dart:convert`)
  2. Pub package imports (e.g., `package:flutter/...`) sorted alphabetically
  3. Local relative imports (e.g., `../model/profile.dart`) sorted alphabetically
- Prefer relative imports for internal modules within `lib/` (avoid `package:` for local code unless required).

5) Formatting, types and null-safety

- Run `dart format .` before committing.
- Prefer immutable `final` for fields and `const` for compile-time constants and widgets.
- Use explicit types on public APIs and model fields. For async functions with no value return use `Future<void>`.
- Null-safety: prefer non-nullable types; for optional values use `T?` and guard access with null checks.

6) Naming conventions

- Files: snake_case (e.g., `profile_onboarding.dart`).
- Classes & enums: PascalCase (e.g., `ProfileOnboardingPage`).
- Constants: SCREAMING_SNAKE_CASE or top-level `const kPrimaryColor` style.
- Private members: prefix with underscore (e.g., `_loadData`).
- Methods: use lowerCamelCase. Avoid abbreviations unless standard in the domain.

7) Widgets, state and lifecycle

- Prefer `const` constructors when possible.
- Keep `build` methods short; extract subtrees into private widgets or helper methods (`_buildHeader()`).
- Dispose controllers (TextEditingController, AnimationController) in `dispose()`.
- Check `mounted` before calling `setState()` inside async callbacks.

8) Error handling and logging

- Wrap network and I/O operations in try/catch and handle expected failure cases explicitly.
- Log with `debugPrint('context: $e')` or `logger` but never print secrets.
- Surface user-friendly errors with `ScaffoldMessenger.of(context).showSnackBar(...)` and avoid raw exception text in production.

9) Supabase and DB schema guidance

- Use the global `supabase` object from `lib/data.dart` for DB/storage/auth operations.
- For single-row queries use `.maybeSingle()` if the row may be missing; use `.single()` when presence is guaranteed.
- Store avatar URLs in `avatar_url` column; keep bucket name configurable. For private buckets generate signed URLs via `createSignedUrl`.
- Schema changes: prefer additive migrations (ADD COLUMN). When proposing schema SQL, output SQL migration files under `supabase/` (example: `supabase/2026_01_add_age_to_users.sql`) and include rollback SQL.
  - Agents must NOT apply schema changes directly; produce the SQL migration file and a short README for maintainers.

10) Tests and test conventions

- Tests live under `test/` and filenames end with `_test.dart`.
- Use `flutter_test` for widget tests (`testWidgets`) and `test` for pure unit tests.
- Run a single test file: `flutter test test/foo_test.dart`.
- Run a single test case by name: `flutter test --name "partial test name"`.
- Prefer deterministic tests: avoid fragile timing-based expectations and rely on dependency injection/mocks for network.

11) Linting and static analysis

- Repo uses `flutter_lints`. Run `flutter analyze` and fix `error` and `warning` level issues before committing.
- Run `dart format .` to keep consistent formatting. Consider adding a CI job to enforce format and analyze.

12) Assets, localization and large JSON

- Register assets in `pubspec.yaml` under `flutter.assets`.
- For large JSON or region lists place files in `assets/` and load via `rootBundle.loadString(...)`.

13) Platform-specific notes

- Web: guard native plugin code with `kIsWeb` and conditional imports when necessary.
- Desktop/Windows: ensure developer mode / symlink support for plugin builds.

14) Cursor / Copilot rules

- If `.cursor/rules/` or `.cursorrules` exist, follow them. No Cursor rules were found when this file was created.
- If `.github/copilot-instructions.md` exists, follow its guidance. No Copilot instruction file was found.

15) Security and privacy

- Never commit secrets (env files, API keys). Use environment variables or CI secrets.
- Review storage and DB permission changes carefully; avoid exposing private buckets.

16) Agent safety and Git rules

- Agents must not run destructive git commands (no `git reset --hard`, no force pushes) unless explicitly authorized.
- Do not amend public commits. Create new commits for fixes.

17) When an agent should ask questions

- Ask a single targeted question only when blocked after trying reasonable defaults.
- Typical blockers: destructive changes, credentials, or ambiguous UX/flow that materially affects behavior.

18) Example commit flow and verification

- Create branch: `git checkout -b feature/short-description`.
- Run: `flutter pub get && dart format . && flutter analyze && flutter test test/affected_test.dart`.
- Stage and commit: `git add . && git commit -m "[v0.x.x/oc] fix(module): short summary"`.

--

Notes:
- There is a `database.md` referenced by maintainers; agents should review it if present in the repo root to understand DB conventions (schema naming, typical tables). If you need to change the Supabase schema, produce additive SQL migration files under `supabase/` and include rollback statements.
- If you want this converted into a PR template, CI workflow, or need a SQL migration scaffold under `supabase/`, ask and I will add the files.
