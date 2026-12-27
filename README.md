# User Listing Application

A Flutter application that fetches and displays a list of users from the JSONPlaceholder API (`https://jsonplaceholder.typicode.com/users`), with real-time search filtering, responsive layout, error handling, and a detailed user profile view.

## Features

- **API Integration**: Fetches user data from `https://jsonplaceholder.typicode.com/users` using the `http` package with timeout and error handling.
- **User Listing**: Displays each user's name, email, and phone number in a clean Material 3 card layout.
- **Search by Name**: Real-time search bar to filter users by name, with a clear button and empty-state feedback.
- **User Details Screen**: Tapping any user navigates to a details screen showing contact information, address, coordinates, and company details.
- **Loading & Error States**: Displays a loading indicator while fetching data, pull-to-refresh support, and a retryable error state if the request fails.
- **Responsive UI**: Adapts between a single-column list on mobile and a multi-column grid on tablets/desktops.

## Project Structure

```text
lib/
├── main.dart                      # App entry point and Material 3 theme
├── models/
│   └── user.dart                  # User, Address, Geo, and Company models
├── providers/
│   └── user_provider.dart         # ChangeNotifier state management & search filtering
├── services/
│   └── user_api_service.dart      # HTTP client & API error handling
├── screens/
│   ├── user_list_screen.dart      # Responsive user list & search screen
│   └── user_detail_screen.dart    # Full user details screen
└── widgets/
    ├── error_state_widget.dart    # Reusable error & retry widget
    ├── search_bar_widget.dart     # Reusable search input widget
    └── user_card.dart             # Reusable user summary card
```

## Getting Started

### Prerequisites

- Flutter SDK installed and configured (`flutter doctor`)
- Dart SDK (included with Flutter)

### Steps to Run

1. Clone the repository:
   ```bash
   git clone <your-github-repository-url>
   cd <repository-folder>
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application:
   ```bash
   flutter run
   ```
4. Run tests and static analysis:
   ```bash
   flutter analyze
   flutter test
   ```
