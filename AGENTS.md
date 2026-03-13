# PROJECT KNOWLEDGE BASE

**Generated:** 2026-03-11T13:25:00Z
**Commit:** 874157b
**Branch:** main

## OVERVIEW
Flutter front-end UI for the "Are You Crazy?" application. Uses Supabase for Auth, DB, and Realtime features.

## STRUCTURE
```
mad/
├── lib/
│   ├── main.dart       # App entry, Supabase init, MainNavigation
│   ├── page/           # Full-screen pages (Home, Chat, Profile, etc.)
│   ├── module/         # Functional sub-modules (Chat features, Treehole, etc.)
│   ├── model/          # Data models mapping DB rows
│   ├── services/       # Supabase service wrappers (Auth, Chat, Post)
│   ├── utils/          # Pure helpers (Zodiac, etc.)
│   └── widgets/        # Reusable UI components
├── assets/             # Static JSON, images
├── supabase/           # Migrations and SQL
└── test/               # Unit and Widget tests
```

## WHERE TO LOOK
| Task | Location | Notes |
|------|----------|-------|
| App Bootstrap | `lib/main.dart` | Supabase initialization & Root Auth check |
| Navigation/Tabs | `lib/main.dart` | `MainNavigation` with `IndexedStack` |
| Auth logic | `lib/services/auth.dart` | Global `supabase` getter |
| Realtime Chat | `lib/services/chat.dart` | Supabase `.stream()` usage |
| Page UI | `lib/page/` | One file per major bottom-nav tab |
| Feature UI | `lib/module/` | Sub-features and detail screens |

## CODE MAP
| Symbol | Type | Location | Role |
|--------|------|----------|------|
| `CrazyHubApp` | Widget | `lib/main.dart` | Root MaterialApp |
| `MainNavigation` | Widget | `lib/main.dart` | Bottom Navigation Shell |
| `AuthService` | Class | `lib/services/auth.dart` | Auth & Profile helpers |
| `ChatService` | Class | `lib/services/chat.dart` | Realtime messaging logic |
| `PostService` | Class | `lib/services/post.dart` | Treehole DB operations |

## CONVENTIONS
- **Imports**: 1. Dart SDK, 2. Pub packages, 3. Local relative (alphabetized).
- **Naming**: `snake_case` files, `PascalCase` classes, `lowerCamelCase` variables/methods.
- **Types**: Explicit return types (e.g., `Future<void>`), `final` for instance fields.
- **State**: `StatefulWidget` + `setState` or `StreamBuilder` for Supabase data.

## ANTI-PATTERNS (THIS PROJECT)
- **Optimistic UI**: Many modules use "Fire and Forget" sync. Re-fetch is used for recovery—prefer explicit rollback.
- **Mock Data**: "模拟" comments indicate placeholders in `pets`, `treehole`, `mystery_box`.
- **Logic Duplication**: "Rot logic" re-implemented in `bottle/detail.dart`—move to `utils`.
- **Top-level UI**: `login.dart` is at `lib/` root—should be in `lib/page/`.

## UNIQUE STYLES
- **Module Folders**: Large features get their own directory in `lib/module/`.
- **Service Statics**: Services use static methods and global `supabase` getter.

## COMMANDS
```bash
flutter pub get      # Install deps
flutter analyze      # Static analysis
flutter test         # Run tests
dart format .        # Format code
```

## NOTES
- Supabase URL/AnonKey are currently hard-coded in `lib/main.dart`.
- No global state management (Provider/Riverpod) is currently implemented.

