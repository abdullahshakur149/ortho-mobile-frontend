# orthorec - Orthodontics Department Management System

A Flutter application for managing an orthodontics department, handling patient records, appointments, and treatment progress.

## Project Structure

```
lib/
├── core/                    # Core functionality and utilities
│   ├── constants/          # App-wide constants
│   ├── data/              # Core data implementations
│   ├── di/                # Dependency injection
│   ├── error/             # Error handling
│   ├── network/           # Network related utilities
│   ├── routes/            # App routing
│   ├── theme/             # App theme configuration
│   └── widgets/           # Reusable widgets
├── features/              # Feature modules
│   ├── appointment/       # Appointment management
│   ├── auth/             # Authentication
│   ├── global_screens/   # Shared screens
│   ├── patient/          # Patient management
│   ├── reception/        # Reception management
│   ├── supervisor/       # Supervisor management
│   └── tmo/             # TMO management
└── main.dart             # Application entry point
```

## Features

- User authentication and role-based access control
- Patient registration and management
- Appointment scheduling and tracking
- Treatment progress monitoring
- TMO (Treatment Management Officer) management
- Reception management
- Supervisor dashboard
- Calendar integration
- Medical record management with image support

## Getting Started

### Prerequisites

- Flutter SDK (>=3.0.0)
- Dart SDK (>=3.0.0)
- Android Studio / VS Code with Flutter extensions
- Git

### Setup

1. Clone the repository:
   ```bash
   git clone [repository-url]
   cd orthoric
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Configure environment:
   - Create a `.env` file in the root directory
   - Add necessary environment variables (API keys, endpoints, etc.)

4. Run the application:
   ```bash
   flutter run
   ```

### Building for Production

- For Android:
  ```bash
  flutter build apk --release
  ```
- For iOS:
  ```bash
  flutter build ios --release
  ```

## Dependencies

### Core Dependencies
- dio: ^5.3.2 - For API calls
- shared_preferences: ^2.2.2 - For local storage
- flutter_svg: ^2.0.9 - For SVG support
- image_picker: ^1.0.4 - For image selection
- permission_handler: ^11.3.0 - For handling permissions
- dropdown_button2: ^2.3.9 - For enhanced dropdowns
- intl: ^0.19.0 - For internationalization

### State Management & Architecture
- get_it: ^7.6.0 - For dependency injection
- provider: any - For state management
- dartz: ^0.10.1 - For functional programming
- equatable: ^2.0.5 - For value equality

### UI & Features
- table_calendar: ^3.1.3 - For calendar functionality
- flutter_launcher_icons: ^0.14.3 - For app icons

### Utilities
- uuid: ^4.2.1 - For unique identifiers
- path_provider: ^2.1.2 - For file system access
- path: ^1.8.3 - For path manipulation
- flutter_dotenv: ^5.2.1 - For environment variables

## Architecture

The application follows a clean architecture pattern with:

- Presentation Layer (UI)
  - Screens
  - Widgets
  - BLoC (Business Logic Components)
- Domain Layer (Business Logic)
  - Entities
  - Use Cases
  - Repository Interfaces
- Data Layer (Data Sources)
  - Models
  - Repository Implementations
  - Data Sources (Local/Remote)

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Create a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

For support, please contact [hamzaaliusterzai@gmail.com] or create an issue in the repository.
