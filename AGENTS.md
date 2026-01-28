# Agent Guidelines for this Repository

This document orients agentic coding agents (and human contributors) to the mad Flutter app repository. It contains run/build/test commands, conventions, style rules, and practical guidance so agents can make safe, consistent edits.

--

1) Quick commands

- Install dependencies: `flutter pub get`
- Run app (debug): `flutter run` (specify device with `-d` if needed)
- Run analyzer: `flutter analyze`
- Run all tests: `flutter test`
- Run a single test file: `flutter test test/path/to/file_test.dart`
- Run a single test case (by name): `flutter test --name "partial test name"`
- Format code: `dart format .` (run before committing)
- Check outdated deps: `flutter pub outdated`
- Upgrade deps: `flutter pub upgrade`

2) Recommended build/test flow for agents

- Pull latest main branch and run `flutter pub get`.
- Run `dart format .` and `flutter analyze`; fix warnings marked as errors.
- Run `flutter test` or a targeted `flutter test test/..._test.dart` for the area you modified.
- Commit with a clear message and the repo prefix convention (see commit rules below).

3) Commit & branch rules

- Branches: create feature branches for larger changes. Use `feature/` or `fix/` prefixes.
- Commit message prefix: every automated-agent commit must start with the release tag provided by the maintainer. For this project use: `[v0.3.1/oc] ` then a short type(scope): description. Example:
  - `[v0.3.1/oc] feat(onboarding): add profile onboarding UI`
- Avoid amending commits unless explicitly requested.

4) File layout and import conventions

- Top-level layout:
  - `lib/main.dart` — app entry and routing
  - `lib/page/` — full-screen app pages
  - `lib/module/` — feature modules and sub-pages
  - `lib/model/` — data models mapping DB rows
  - `lib/utils/` — pure helpers (e.g., `zodiac.dart`)
  - `assets/` — static JSON, images, etc.

- Import ordering (three groups):
  1. Dart SDK imports (e.g., `dart:async`, `dart:convert`)
  2. Pub package imports (e.g., `package:flutter/...`) sorted alphabetically
  3. Local relative imports (e.g., `../model/profile.dart`) sorted alphabetically

- Use relative imports within `lib/` (not `package:`) for internal modules to keep editors fast.

5) Formatting, types and null-safety

- Run `dart format .` for all code before committing.
- Prefer immutable `final` fields where possible; use `const` for widgets and constructors.
- Type annotations: prefer explicit types on public APIs and model fields. Use `Future<void>` for async functions without return.
- Null safety: use nullable types `T?` for optional fields and guard with `if (value == null)` or `if (mounted)` before state updates.

6) Naming conventions

- Files: snake_case (e.g., `profile_onboarding.dart`).
- Classes: PascalCase (e.g., `ProfileOnboardingPage`).
- Private members: prefix with underscore (e.g., `_loadData`).
- Constants: SCREAMING_SNAKE_CASE or top-level `const kPrimaryColor` style.

7) Widgets and state

- Stateful widgets: expose `const` constructor and `createState()` pattern. Keep UI code readable by splitting into private helper widgets (`_buildHeader()`).
- Always `dispose()` controllers (TextEditingController, AnimationController) in `dispose()`.
- Check `mounted` before calling `setState()` in async callbacks.

8) Error handling and logging

- Use try/catch around async calls to Supabase and I/O. Log errors with `debugPrint("context: $e")`.
- For user-facing errors show `ScaffoldMessenger.of(context).showSnackBar(...)` but avoid exposing raw exception text in production.

9) Supabase usage patterns

- Use global `supabase` object from `lib/data.dart` for DB/storage/auth operations.
- For optional single-row queries use `.maybeSingle()`; for expected single row use `.single()`.
- Storage: store avatar URLs in `avatar_url` column and keep bucket name configurable. If bucket is private, use signed URLs via `createSignedUrl`.

10) Tests

- Unit tests: put under `test/` with `_test.dart` suffix.
- Use `flutter_test` and `testWidgets` for widget tests. Use `expect` and descriptive messages.
- Run a single test file: `flutter test test/zodiac_test.dart`.

11) Linting and static analysis

- The repo includes `flutter_lints`. Run `flutter analyze` and fix issues before committing.
- Treat `info` rules as guidance but fix `warning` and `error` level issues.

12) Assets and localization

- Register assets in `pubspec.yaml` under `flutter.assets`.
- For region lists or large JSON, store under `assets/` and load with `rootBundle.loadString(...)`.

13) Platform quirks

- Web: some native plugins (e.g., old image_cropper web versions) can cause build failures. Guard platform-specific code with kIsWeb checks and conditional imports when necessary.
- Desktop: ensure Developer Mode / symlink support on Windows for plugin builds.

14) Cursor/Copilot rules

- If `.cursor/rules/` or `.cursorrules` exist, follow them. No such rules were found in this repo.
- If `.github/copilot-instructions.md` exists, follow its guidance; none found in this repository.

15) Security and privacy

- Do not commit secrets (env files, keys). Use environment variables or CI secrets for publishing keys.
- Verify bucket privacy rules for avatar storage.

16) Agent-specific safety

- Agents must not run destructive git commands (no `git reset --hard`, no force pushes) unless explicitly authorized.
- If making DB schema changes, prefer additive migrations (ADD COLUMN) and include rollback SQL.

17) Example commit flow (for agents)

- Make changes on a feature branch: `git checkout -b feature/onboarding`.
- Run tests: `flutter test` and `dart format .`.
- Stage files: `git add .` and commit with prefix: `git commit -m "[v0.3.1/oc] feat(onboarding): ..."`.

--

If you need this converted into a PR template, or want me to generate a CI workflow (GitHub Actions) that runs analyzer and tests on PRs, tell me and I will add it.
