# MODULE KNOWLEDGE BASE

**Generated:** 2026-03-11T13:30:00Z
**Focus:** Functional sub-modules and feature-specific UI/logic.

## OVERVIEW
The `lib/module/` directory houses the core functional features of the "Are You Crazy?" application. Each module contains the UI, local state, and logic specific to a single domain (e.g., Chat, Mental Health, Treehole).

## STRUCTURE
- **Complex Features**: Organized into sub-folders when multiple files are needed (e.g., `chat/`, `treehole/`, `mental/`).
- **Simple Features**: Contained in single files at the root of the module directory (e.g., `vent.dart`, `fortune.dart`, `meditation.dart`).

## WHERE TO LOOK
| Feature | Path | Role |
|---------|------|------|
| Chat | `lib/module/chat/` | Real-time messaging, contact lists, and chat bubbles. |
| Treehole | `lib/module/treehole/` | Anonymous posts, comments, and community interactions. |
| Mental | `lib/module/mental/` | Psychological tests, mood tracking, and mental health tools. |
| Fortune | `lib/module/fortune.dart` | Daily luck and divination features. |
| Vent | `lib/module/vent.dart` | One-off emotional release tools. |

## CONVENTIONS
- **Entry Points**: Each sub-folder typically has a main entry file named after the folder, such as `chat/base.dart` or `treehole/treehole.dart`.
- **Naming**: Follows the project-wide `snake_case` for files and `PascalCase` for Widgets.
- **Service Dependency**: Most modules are tightly coupled to Supabase services found in `lib/services/`.

## ANTI-PATTERNS
- **Logic Duplication**: Do not re-implement shared logic like `rot_text` or date formatting inside module files. Use `lib/utils/` instead.
- **Service Logic in UI**: Avoid placing heavy database queries directly in `build` methods. Use the appropriate service wrapper.

## NOTES
- Most modules rely on the global `supabase` client for real-time updates and data persistence.
- State management is currently handled locally via `setState` or `StreamBuilder`.
