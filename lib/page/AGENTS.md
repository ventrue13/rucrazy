# PAGE KNOWLEDGE BASE

## OVERVIEW
The `lib/page/` directory contains high-level UI screens that tie directly into the main bottom navigation. These files serve as the primary entry points for each major section of the app.

## STRUCTURE
The directory follows a "one file per tab" pattern:
- `home.dart`: Main dashboard and activity feed.
- `chat.dart`: Real-time messaging list and conversations.
- `explore.dart`: Discovery and search features.
- `treehole.dart`: Anonymous posts and community interaction.
- `profile.dart`: User settings, stats, and personal info.
- `login.dart`: Authentication entry point (currently being moved here).

## WHERE TO LOOK
- **Navigation Shell**: `lib/main.dart` contains `MainNavigation`, which uses an `IndexedStack` to switch between these pages.
- **Tab Selection**: The `_onItemTapped` method in `MainNavigation` controls which page is currently visible based on the bottom nav index.

## CONVENTIONS
- Use `StatefulWidget` for complex screens that need to manage local UI state or fetch data on init.
- Keep page-level code lean by delegating data fetching to `lib/services/`.
- Use `StreamBuilder` or `FutureBuilder` to handle Supabase data streams directly in the build method where possible.

## ANTI-PATTERNS
- **Monolithic Pages**: Don't put all feature UI code inside the page file. If a section of the page is complex (like a post card or chat item), move it to `lib/module/` or `lib/widgets/`.
- **Direct DB Access**: Avoid writing raw Supabase queries in the page. Use methods from the appropriate service class instead.

## NOTES
- Pages act as the "orchestrators" for their respective tabs.
- Onboarding and login flows are also located here as they represent full-screen states.
