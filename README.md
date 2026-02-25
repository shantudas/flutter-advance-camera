# Advanced Camera & Sync Engine

![Flutter](https://img.shields.io/badge/Flutter-3.8.1-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.8.1-0175C2?logo=dart)
![BLoC](https://img.shields.io/badge/State%20Management-BLoC-blueviolet)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-lightgrey)
![License](https://img.shields.io/badge/License-MIT-green)

> A professional camera application with batch image capture and intelligent background sync engine. Features offline-first architecture, automatic connectivity-aware uploads, and batch management with retry mechanisms for enterprise-grade image collection workflows.

---

## Table of Contents

- [Technical Stack](#technical-stack)
- [Architecture & Project Structure](#architecture--project-structure)
- [Core Features](#core-features)
- [How to Run](#how-to-run)
- [Screenshots](#screenshots)
- [License](#license)

---

## Technical Stack

| Layer | Technology | Purpose |
|---|---|---|
| UI Framework | [Flutter](https://flutter.dev) 3.8.1 | Cross-platform UI rendering |
| Language | Dart 3.8.1 | Primary programming language |
| State Management | [flutter_bloc](https://pub.dev/packages/flutter_bloc) 8.1.3 | BLoC pattern implementation |
| Dependency Injection | [get_it](https://pub.dev/packages/get_it) 7.6.4 + [injectable](https://pub.dev/packages/injectable) 2.3.2 | Service locator with code generation |
| Local Storage | [hive](https://pub.dev/packages/hive) 2.2.3 & [hive_flutter](https://pub.dev/packages/hive_flutter) 1.1.0 | Offline-first NoSQL database |
| Camera | [camera](https://pub.dev/packages/camera) 0.11.0+2 | Native camera access and control |
| Connectivity | [connectivity_plus](https://pub.dev/packages/connectivity_plus) 6.0.5 | Network status monitoring |
| Background Tasks | [workmanager](https://pub.dev/packages/workmanager) 0.9.0+3 | Background sync execution |
| Permissions | [permission_handler](https://pub.dev/packages/permission_handler) 11.1.0 | Runtime permission management |
| File System | [path_provider](https://pub.dev/packages/path_provider) 2.1.1 | Platform-specific directory paths |
| Functional Programming | [dartz](https://pub.dev/packages/dartz) 0.10.1 | Either type for error handling |
| Utilities | [equatable](https://pub.dev/packages/equatable) 2.0.5 | Value equality for entities and models |
| UUID | [uuid](https://pub.dev/packages/uuid) 4.2.1 | Unique identifier generation |
| Internationalization | [intl](https://pub.dev/packages/intl) 0.19.0 | Date/time formatting |

> For the full dependency list refer to [`pubspec.yaml`](./pubspec.yaml).

---

## Architecture & Project Structure

### Architectural Approach

This project follows **Clean Architecture** principles with strict layer separation across **Presentation**, **Domain**, and **Data** layers. Each layer maintains clear boundaries and dependencies flow inward, ensuring the core business logic (Domain layer) remains framework-agnostic and fully testable.

**State management** is handled exclusively through the **BLoC (Business Logic Component) pattern**. UI components are stateless and reactive—they dispatch `Events` to BLoCs and rebuild in response to emitted `States`. This unidirectional data flow eliminates imperative state mutations and keeps the UI declarative.

**Offline-first design** is achieved through Hive local storage with TypeAdapters for persistence. All critical data (batches, image records, sync status) is stored locally, ensuring full functionality without network connectivity. Background sync automatically uploads pending images when connectivity is restored.

**Background sync architecture** uses WorkManager for reliable, battery-efficient periodic sync tasks that persist across app restarts and device reboots. The system monitors network connectivity and automatically queues/retries failed uploads with exponential backoff.

### Project Structure

```
lib/
├── core/                        # App-wide utilities, constants, theme, services
│   ├── constants/
│   │   ├── app_constants.dart          # Camera, zoom, sync, retry constants
│   │   └── storage_keys.dart           # Hive box names and type IDs
│   ├── error/
│   │   ├── failures.dart               # Abstract failure types
│   │   └── exceptions.dart             # Custom exception classes
│   ├── usecases/
│   │   └── usecase.dart                # Base UseCase abstract class
│   ├── utils/
│   │   ├── date_formatter.dart         # Date/time formatting utilities
│   │   └── permission_handler.dart     # Permission request helpers
│   ├── di/
│   │   ├── injection_container.dart    # GetIt + Injectable DI setup
│   │   └── injection_container.config.dart  # Generated DI config
│   ├── network/
│   │   └── network_info.dart           # Connectivity checking
│   ├── services/
│   │   └── workmanager_service.dart    # Background sync service
│   └── theme/
│       ├── app_theme.dart              # Material theme configuration
│       └── app_colors.dart             # Color palette
├── config/
│   └── theme/                   # Additional theme configurations
│       ├── app_colors.dart
│       └── app_theme.dart
├── features/                    # Feature modules (Clean Architecture)
│   ├── camera/                  # Camera feature module
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   └── camera_local_data_source.dart  # Image file operations
│   │   │   └── repositories/
│   │   │       └── camera_repository_impl.dart    # Camera SDK wrapper
│   │   ├── domain/
│   │   │   ├── repositories/
│   │   │   │   └── camera_repository.dart         # Abstract interface
│   │   │   └── usecases/
│   │   │       ├── initialize_camera.dart
│   │   │       ├── capture_image.dart
│   │   │       ├── set_zoom.dart
│   │   │       └── tap_to_focus.dart
│   │   └── presentation/
│   │       ├── bloc/
│   │       │   └── camera/
│   │       │       ├── camera_bloc.dart
│   │       │       ├── camera_event.dart
│   │       │       └── camera_state.dart
│   │       ├── pages/
│   │       │   └── camera_preview_screen.dart     # Main camera UI
│   │       └── widgets/
│   │           ├── capture_button.dart
│   │           ├── zoom_slider_widget.dart
│   │           ├── zoom_preset_buttons.dart
│   │           ├── focus_indicator_widget.dart
│   │           ├── loading_indicator.dart
│   │           └── error_widget.dart
│   └── sync/                    # Sync feature module
│       ├── data/
│       │   ├── models/
│       │   │   ├── batch_model.dart
│       │   │   ├── batch_model.g.dart             # Hive generated
│       │   │   ├── image_record_model.dart
│       │   │   └── image_record_model.g.dart      # Hive generated
│       │   ├── datasources/
│       │   │   ├── batch_local_data_source.dart   # Batch CRUD operations
│       │   │   ├── sync_local_data_source.dart    # Sync state management
│       │   │   └── upload_data_source.dart        # Network upload operations
│       │   └── repositories/
│       │       ├── batch_repository_impl.dart
│       │       └── sync_repository_impl.dart
│       ├── domain/
│       │   ├── entities/
│       │   │   ├── batch.dart                     # Batch entity with status
│       │   │   └── image_record.dart              # Image metadata entity
│       │   ├── repositories/
│       │   │   ├── batch_repository.dart          # Abstract interface
│       │   │   └── sync_repository.dart           # Abstract interface
│       │   └── usecases/
│       │       ├── create_batch.dart
│       │       ├── finalize_batch.dart
│       │       ├── get_pending_batches.dart
│       │       ├── delete_batch.dart
│       │       ├── retry_batch.dart
│       │       └── trigger_sync.dart
│       └── presentation/
│           ├── bloc/
│           │   ├── batch/
│           │   │   ├── batch_bloc.dart
│           │   │   ├── batch_event.dart
│           │   │   └── batch_state.dart
│           │   └── sync/
│           │       ├── sync_bloc.dart
│           │       ├── sync_event.dart
│           │       └── sync_state.dart
│           ├── pages/
│           │   └── pending_uploads_screen.dart    # Batch management UI
│           └── widgets/
│               ├── batch_list_item.dart
│               ├── sync_status_badge.dart
│               ├── loading_indicator.dart
│               └── error_widget.dart
└── main.dart                    # App entry point with Hive & WorkManager init
```

### BLoC Classes

| BLoC | Responsibility |
|---|---|
| `CameraBloc` | Manages camera lifecycle, initialization, zoom control (pinch & presets), tap-to-focus, image capture with batch assignment, and camera disposal |
| `BatchBloc` | Handles batch CRUD operations, fetching pending/uploaded/failed batches, batch deletion, and retry logic with counters |
| `SyncBloc` | Orchestrates background sync operations, monitors connectivity status, triggers manual/automatic uploads, tracks upload progress with real-time feedback, and integrates WorkManager callbacks |

### Key Use Cases

**Camera Feature:**
- `InitializeCamera` - Initializes camera with permission checks and configuration
- `CaptureImage` - Captures photo and saves to batch with metadata
- `SetZoom` - Applies zoom level to camera (supports pinch and presets)
- `TapToFocus` - Focuses camera at screen coordinate with visual feedback

**Sync Feature:**
- `CreateBatch` - Creates new batch with timestamp-based name
- `FinalizeBatch` - Marks batch as ready for upload
- `GetPendingBatches` - Retrieves all batches with various statuses
- `DeleteBatch` - Removes batch and associated image files
- `RetryBatch` - Resets failed batch for retry (respects max retry count)
- `TriggerSync` - Initiates manual or background sync operation

---

## Core Features

### 📷 Advanced Camera Controls
- **Native camera integration** with high-resolution capture
- **Pinch-to-zoom** with smooth gesture handling
- **Quick zoom presets** (0.5x, 1.0x, 2.0x, 5.0x) for rapid zoom changes
- **Tap-to-focus** with animated focus indicator
- **Real-time zoom slider** with min/max bounds enforcement
- **Camera permission handling** with user-friendly prompts

### 📦 Batch Management System
- **Timestamp-based batch creation** for organized image collections
- **Batch lifecycle tracking** (pending → uploading → uploaded/failed)
- **Image-to-batch association** with unique IDs
- **Batch finalization** to mark capture completion
- **Batch deletion** with cascade file cleanup
- **Visual status indicators** (pending, uploading, uploaded, failed, permanently failed)

### 🔄 Intelligent Sync Engine
- **Offline-first architecture** - all operations work without connectivity
- **Automatic background sync** using WorkManager (runs every 15 minutes)
- **Connectivity-aware uploads** - only syncs when network is available
- **Real-time upload progress** tracking (batch-level and image-level)
- **Exponential backoff retry** mechanism with configurable max retries
- **Permanent failure detection** to prevent infinite retry loops
- **Manual sync trigger** for immediate upload attempts
- **Batch-level retry** for granular control over failed uploads

### 💾 Data Persistence
- **Hive NoSQL database** for blazing-fast local storage
- **Type-safe models** with generated TypeAdapters
- **Structured data schema** with indexed fields
- **Efficient batch queries** for status filtering
- **Cascading deletes** for data integrity

### 🎨 User Experience
- **Material 3 design** with modern UI patterns
- **Responsive layouts** optimized for portrait orientation
- **Real-time status updates** via reactive BLoC states
- **Loading states** with progress indicators
- **Error handling** with user-friendly messages
- **Permission flows** with clear explanations

---

## How to Run

### Prerequisites

Ensure the following are installed and configured on your machine before proceeding.

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (version 3.8.1 or above)
- Dart SDK (bundled with Flutter)
- Android Studio or Xcode (for running on a simulator or physical device)
- A connected device or running emulator

Verify your Flutter environment is ready by running:

```bash
flutter doctor
```

All checkmarks should be green before continuing.

### Setup & Run

**1. Clone the repository**

```bash
git clone https://github.com/yourusername/advanced_camera.git
cd advanced_camera
```

**2. Install dependencies**

```bash
flutter pub get
```

**3. Generate code (Hive TypeAdapters & Injectable)**

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

**4. Run the app**

```bash
# Run on a connected device or emulator
flutter run

# Run on a specific device
flutter run -d <device-id>

# Run in release mode
flutter run --release
```

**5. Run tests** (optional but recommended)

```bash
flutter test
```

### Platform-Specific Configuration

**Android:**
- Minimum SDK: 21 (Android 5.0 Lollipop)
- Camera and storage permissions are automatically requested at runtime
- WorkManager requires no additional configuration

**iOS:**
- Minimum iOS version: 12.0
- Requires camera permission descriptions in `Info.plist` (already configured)
- Background modes configured for background sync

### Key App Flows

**Creating a New Batch:**
1. Launch app → Home screen displays "Create New Batch" button
2. Tap button → Batch created with timestamp name (e.g., "Batch_20260225_153045")
3. Camera screen opens automatically with batch ID

**Capturing Images:**
1. Use pinch or zoom slider to adjust zoom level
2. Tap screen to focus at specific point (shows animated focus indicator)
3. Tap capture button → Image saved to current batch with metadata
4. Continue capturing multiple images in same batch

**Viewing & Managing Batches:**
1. From camera screen, tap "Pending Uploads" button
2. View all batches with status badges and image counts
3. Tap batch to see details (creation time, status, retry count)
4. Delete batch or manually retry failed uploads

**Background Sync:**
1. Finalized batches automatically sync when network is available
2. WorkManager runs periodic checks every 15 minutes
3. Progress updates shown in real-time during active sync
4. Failed batches automatically retry with exponential backoff

---

## Screenshots

<div align="center">
  <img src="./screenshots/advance_camera.gif" alt="Advanced Camera Demo" width="300"/>
</div>

<div align="center">
  <img src="./screenshots/Screenshot_20260225_232042.png" width="250"/>
  <img src="./screenshots/Screenshot_20260225_232053.png" width="250"/>
  <img src="./screenshots/Screenshot_20260225_232141.png" width="250"/>
</div>

<div align="center">
  <img src="./screenshots/Screenshot_20260225_232239.png" width="250"/>
  <img src="./screenshots/Screenshot_20260225_232304.png" width="250"/>
  <img src="./screenshots/Screenshot_20260225_232328.png" width="250"/>
</div>

<div align="center">
  <img src="./screenshots/Screenshot_20260225_232340.png" width="250"/>
  <img src="./screenshots/Screenshot_20260225_232436.png" width="250"/>
  <img src="./screenshots/Screenshot_20260225_232457.png" width="250"/>
</div>

<div align="center">
  <img src="./screenshots/Screenshot_20260225_232515.png" width="250"/>
</div>

---

## License

This project is licensed under the [MIT License](./LICENSE).