# Change Log

## v0.6.4

- **Redesigned Profile Page**: Overhauled User Profile with a modern, high-hierarchy layout inspired by Instagram and Xiaohongshu.
- **Improved Header UI**: Added a gradient banner, overlapping avatar, and side-by-side "Edit Profile" and "Share" action buttons.
- **Tabbed Content Navigation**: Implemented a sticky TabBar for "Posts" and "Likes/Collections" with smooth scrolling.
- **Interactive Posts Grid**: Defaulted to a 3-column Grid View for posts with text-preview fallback and a List View toggle.
- **Enhanced Settings**: Moved logout and account deletion to a new full-screen Settings module, adding a phone verification change flow.
- **UI Cleanup**: Simplified the Home dashboard by removing the "Today's Moments" section and cleaned up the Profile list.
- **Database Optimization**: Deleted 14 unused Supabase tables (Blind Box, Match Requests, etc.) to streamline the backend schema.

## v0.6.3

- Unified messaging stream for private and group chats in Gossip page.
- Replaced friend requests with a mutual-follow "Bee Friends" social system.
- Relocated Meditation and Psychological Testing to the Home dashboard.
- Integrated Group Square with real-time Supabase data and search.
- Added AI Chat access points and resolved Hero tag animation conflicts.
- Fixed stream subscription errors and friend list synchronization issues.

## v0.6.2

- Overhauled "Hummingbird" (Treehole) community with enhanced browsing and interaction.
- Integrated `Chewie` and `video_player` for video posting and auto-play in details.
- Added discovery sub-categories: Recommended, Hot, Nearby, Video, and Real-time.
- Implemented Weibo-style "Bee Chart" (Hot List) for topic-based filtering.
- Refactored search system inspired by Xiaohongshu with post (Latest/Hottest) and user filters.
- Redesigned posting UI with dual-mode (Image+Text vs. Video) support.
- Refactored User Profile to full-screen page with personal status (Tags & Images) display.
- Added "Friend Circle" toggle in Following tab for mutual-follow filtering.
- Implemented unfollow confirmation dialog to prevent accidental operations.
- Migrated `treehole_search.dart` to `lib/module/treehole/search.dart` and cleaned up code.

## v0.6.1

Bump version to v0.6.1.

Bump version to v0.6.0. Older change log is omitted, and in brief, we've already set up the main framework of the App, namely Home, Treehole, Chat, Profile pages and the corresponding Supabase backend. From now on, most of the work will be done entirely by AI agents, including the Flutter frontend, the Supabase backend, and even the change log and git commit mesaages.
