# SERVICES KNOWLEDGE BASE

**Generated:** 2026-03-11T13:30:00Z
**Category:** lib/services/

## OVERVIEW
Wrappers for Supabase Auth, DB, and Realtime features. Services are the single source of truth for Supabase interactions. Most methods are static and can be called without instantiating the class.

## STRUCTURE
- `auth.dart`: Authentication logic and user profile management. Holds the global `supabase` getter.
- `chat.dart`: Realtime messaging. Handles `.stream()` connections and auth state changes.
- `post.dart`: Treehole posts and comments. DB queries for fetching and creating posts.
- `social.dart`: User relationships, follows, and friends.
- `bottle.dart`: Drift bottle feature logic.

## WHERE TO LOOK
- **Auth/Supabase Init**: `auth.dart` contains the global `supabase` instance and session handling.
- **Realtime Streams**: `chat.dart` manages the main message streams and auth state listeners.

## CONVENTIONS
- Use static methods for one-off DB queries (fetching, inserting, updating).
- Use `Stream` for realtime data, especially in `ChatService`.
- Return explicit types like `Future<void>` or `Future<List<T>>`.

## ANTI-PATTERNS
- Hardcoding Supabase URL or AnonKey. These should live in `main.dart` or an environment file.
- Putting business logic in UI widgets. Keep logic in services and call them from the UI.

## NOTES
- Most services use `AuthService.supabase` to access the database.
- Realtime features depend on Supabase's `.stream()` and `onAuthStateChange`.
