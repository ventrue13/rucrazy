# AGENTS.md

This file contains guidelines and commands for agentic coding agents working on this Flutter project.

## Project Overview

**Project Name:** mad (CRAZY HUB)
**Description:** A mental health and wellness app with features including mood tracking, chat, tree hole (anonymous posting), virtual pets, and daily fortune.
**Framework:** Flutter with Dart SDK ^3.10.7
**Backend:** Supabase
**Main Package Dependencies:**
- supabase_flutter: ^2.12.0
- screenshot: ^3.0.0
- image_gallery_saver_plus: ^4.0.1
- permission_handler: ^12.0.1
- intl: ^0.20.2

## Development Commands

### Build and Test Commands
```bash
# Install dependencies
flutter pub get

# Run the app in debug mode
flutter run

# Build for production
flutter build apk
flutter build ios

# Run tests
flutter test

# Run a specific test file
flutter test test/widget_test.dart

# Analyze code for issues
flutter analyze

# Check for outdated dependencies
flutter pub outdated

# Upgrade dependencies
flutter pub upgrade
```

## Code Style Guidelines

### File Organization
- **Main app entry:** `lib/main.dart`
- **Pages:** `lib/page/` - Full-screen pages accessible via bottom navigation
- **Modules:** `lib/module/` - Reusable components and feature modules
- **Models:** `lib/model/` - Data models for Supabase tables and local data
- **Utilities:** `lib/data.dart` - Global functions and Supabase client

### Naming Conventions
- **Files:** snake_case (e.g., `home_page.dart`, `chat_message.dart`)
- **Classes:** PascalCase (e.g., `HomePage`, `ChatMessage`, `Conversation`)
- **Variables/Functions:** camelCase (e.g., `userName`, `fetchUserData()`)
- **Constants:** SCREAMING_SNAKE_CASE (e.g., `API_BASE_URL`)
- **Private members:** Prefix with underscore (e.g., `_loadUserData()`, `_selectedIndex`)

### Import Organization
```dart
// Flutter/Dart core imports
import 'package:flutter/material.dart';
import 'dart:async';

// Package imports
import 'package:supabase_flutter/supabase_flutter.dart';

// Local imports (relative)
import '../page/home.dart';
import '../model/chat.dart';
import 'data.dart';
```

### Widget Structure
```dart
class MyWidget extends StatefulWidget {
  const MyWidget({super.key}); // Always include super.key

  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  // State variables first
  bool _isLoading = false;
  String _data = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Private methods
  Future<void> _loadData() async {
    // Implementation
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    // Build widget tree
  }
}
```

### Error Handling
```dart
try {
  final result = await supabase.from('profiles').select().single();
  setState(() => _data = result);
} catch (e) {
  debugPrint("Operation failed: $e"); // Use debugPrint for debug logs
  if (mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Error: $e")),
    );
  }
}
```

### Asynchronous Patterns
- Always check `if (mounted)` before calling `setState()` after async operations
- Use `Future<void>` for async functions that don't return data
- Handle null safety properly with nullable types and null checks

### Supabase Integration
- Use the global `supabase` instance from `data.dart`
- Follow the existing table structure for consistency
- Always handle authentication state changes properly
- Use `.maybeSingle()` for optional queries, `.single()` for required queries

### Styling Guidelines
- Use consistent color palette: primary black/white theme with accent colors
- Border radius: 24px for cards, 15-16px for buttons, 12px for small containers
- Font weights: `FontWeight.w900` for titles, `FontWeight.bold` for emphasis
- Standard padding: 20px for page padding, 24px for card padding

### Database Models
```dart
class TableName {
  final Type field;
  final Type? nullableField;

  TableName({
    required this.field,
    this.nullableField,
  });

  factory TableName.fromJson(Map<String, dynamic> json) {
    return TableName(
      field: json['field'],
      nullableField: json['nullable_field'],
    );
  }
}
```

### Navigation Patterns
```dart
// Page navigation
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => const TargetPage()),
);

// Full-screen dialog
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const DialogPage(),
    fullscreenDialog: true,
  ),
);

// Return data
Navigator.of(context).pop(returnData);
```

## Testing
- Use `flutter_test` package for widget and unit tests
- Name test files with `_test.dart` suffix
- Use descriptive test names following the pattern "what it does when condition"
- Test widgets using `WidgetTester` and `testWidgets`

## Linting
- Uses `flutter_lints` package for code quality
- Configuration in `analysis_options.yaml`
- Run `flutter analyze` before committing changes
- Fix any lint warnings/errors before submitting PRs

## Specific Patterns Used
- **Bottom Navigation:** Uses custom styled navigation with centered action button
- **Authentication Flow:** Stream-based auth state management with onboarding flow
- **Data Loading:** Async data fetching with loading states and error handling
- **Modal Bottom Sheets:** For additional actions and forms
- **Custom Dialogs:** Themed dialog boxes for user interactions

## Key Features Implementation
- **Points System:** User points stored in profiles table
- **Mental Health Tracking:** Daily mood assessment with history
- **Chat System:** Real-time messaging with Supabase realtime subscriptions
- **Anonymous Posts:** Tree hole feature for anonymous sharing
- **Gamification:** Virtual pets, mystery boxes, and daily fortune

## Best Practices
- Always dispose controllers and listeners properly
- Use `const` constructors where possible for performance
- Implement proper null safety throughout the codebase
- Use semantic widget names and proper accessibility features
- Follow Material Design 3 guidelines for UI components
- Implement proper error boundaries and user feedback
- Use `debugPrint` instead of `print` for logging