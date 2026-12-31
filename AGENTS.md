# FindBack - Project Instructions

## Project Overview

FindBack is a Flutter mobile application for reporting lost and found
belongings and helping users coordinate their return.

This is an individual university project with a 10-day implementation
deadline. It must demonstrate the OOP concepts covered in the Flutter
course and be suitable for a software development portfolio.

## Technology Stack

- Flutter and Dart
- Firebase Authentication (email and password)
- Cloud Firestore
- Provider for state management
- Material 3 for the UI

Do not introduce a custom backend.

## Functional Requirements

The application must include:

1. Splash screen
2. Login screen
3. Registration screen
4. Dashboard
5. Explore listings
6. Item details
7. Report lost/found item
8. My Reports
9. User Profile

Navigation must include:
- Bottom navigation bar
- Navigation drawer

Users must be able to:
- Register, log in and log out.
- Create lost-item reports.
- Create found-item reports.
- Browse and search reports.
- Filter reports by type and category.
- View report details.
- Submit claims on found items.
- Accept or reject claims on their own found-item listings.
- Manage their own reports.

## Object-Oriented Programming Requirements

The implementation must meaningfully demonstrate:

- Classes and constructors.
- Encapsulation through private fields and getters/setters
  where appropriate.
- Methods and object behavior.
- Inheritance.
- Abstract classes and interfaces using Dart.
- Lists and collection operations.
- Enums where appropriate.

Avoid artificial or unnecessary OOP patterns created only
to satisfy a checklist.

The domain model should make the distinction between
lost items and found items clear.

## Architecture and Code Quality

- Keep the code modular and maintainable.
- Use the approved layer-first structure: models, repositories,
  providers, screens and widgets (see docs/architecture.md).
- Keep Firebase access out of UI widgets.
- All Firebase Authentication and Firestore access belongs inside
  repository implementations.
- Do not introduce a separate services layer without explicit
  approval; repositories are the only data-access layer.
- Use repository abstractions for database operations.
- Avoid putting application logic inside build methods.
- Use descriptive names and consistent Dart conventions.
- Prefer simple solutions that can be explained by a student.

Do not overengineer the application or introduce unnecessary
architectural layers.

## AI Agent Workflow

- Read this file and the project documentation before
  implementing features.
- Implement one milestone at a time.
- Do not implement unrelated features without approval.
- Inspect existing code before changing it.
- Do not replace working implementations unnecessarily.
- Explain important design decisions and newly introduced
  dependencies.
- Do not claim a feature works without testing it.
- Report commands executed and their results.
- Keep documentation updated when project decisions change.

## Firebase and Security

- Use Firebase Authentication for authentication.
- Use Cloud Firestore for persistent application data.
- Enforce authentication and ownership checks in Firestore
  Security Rules.
- Users must not be able to modify other users' listings.
- Never put private credentials, service account keys or
  secrets into source control.
- Do not leave Firestore in unrestricted test mode.

## Testing and Validation

After each meaningful implementation milestone:

1. Run dart format on changed Dart files.
2. Run flutter analyze.
3. Run relevant Flutter tests.
4. Fix errors before moving to the next milestone.

The application must remain runnable throughout development.

## Scope Control

The priority is a complete, reliable application within
the 10-day deadline.

Do not add the following to the initial scope:

- In-app chat.
- Push notifications.
- Google Maps integration.
- AI-powered item matching.
- Payment functionality.
- Complex administrator dashboards.

These can only be considered after all required features
are implemented and tested.
