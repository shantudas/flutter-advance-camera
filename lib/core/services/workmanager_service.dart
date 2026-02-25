// ============================================================================
// WorkManager Integration Guide for Background Sync
// ============================================================================
//
// **STATUS**: ACTIVE - Using workmanager ^0.9.0+3
//
// **Background**: WorkManager is designed to run background tasks that persist
// across app restarts and device reboots, ideal for resilient upload sync.
//
// **Note**: The implementation below is ready to use. Follow the step-by-step
// guide to activate background synchronization in your app.
//
// ============================================================================

// STEP 1: Add WorkManager to pubspec.yaml
// ----------------------------------------
// dependencies:
//   workmanager: ^0.5.2
//
// Note: Check for newer versions that are compatible with current Flutter SDK

// STEP 2: Configure Android-specific setup
// -----------------------------------------
// In android/app/src/main/AndroidManifest.xml, WorkManager requires no special
// permissions beyond what's already configured for network access:
//
// <uses-permission android:name="android.permission.INTERNET" />
// <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
//
// WorkManager automatically handles wake locks and background execution.

// STEP 3: Configure iOS-specific setup
// -------------------------------------
// In ios/Runner/Info.plist, add background modes:
//
// <key>UIBackgroundModes</key>
// <array>
//     <string>fetch</string>
//     <string>processing</string>
// </array>
//
// Note: iOS has stricter background execution policies than Android.

// STEP 4: Initialize WorkManager in main()
// -----------------------------------------
// Import the package:
// import 'package:workmanager/workmanager.dart';
//
// Before runApp(), initialize WorkManager:
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   // Initialize WorkManager with callback
//   await Workmanager().initialize(
//     callbackDispatcher,
//     isInDebugMode: kDebugMode,
//   );
//
//   await configureDependencies();
//   runApp(const MyApp());
// }

// STEP 5: Define the Callback Dispatcher
// ---------------------------------------
// The callback runs in a separate Dart isolate and must be a top-level function:

import 'package:workmanager/workmanager.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../constants/storage_keys.dart';
import '../../features/sync/data/models/batch_model.dart';
import '../../features/sync/data/models/image_record_model.dart';

/// Top-level callback dispatcher for WorkManager tasks
///
/// CRITICAL: This function runs in a separate isolate with no access to
/// the main app's memory, BLoCs, or GetIt registrations.
///
/// It must:
/// 1. Re-initialize Hive with adapters
/// 2. Re-open Hive boxes
/// 3. Perform sync operations directly on Hive data
/// 4. Return true for success, false for failure (triggers retry)
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      // Re-initialize Hive in this isolate
      await Hive.initFlutter();

      // Register adapters
      if (!Hive.isAdapterRegistered(StorageKeys.batchModelTypeId)) {
        Hive.registerAdapter(BatchModelAdapter());
      }
      if (!Hive.isAdapterRegistered(StorageKeys.imageRecordModelTypeId)) {
        Hive.registerAdapter(ImageRecordModelAdapter());
      }

      // Open boxes
      final batchBox = await Hive.openBox<BatchModel>(StorageKeys.batchesBox);

      // Get pending/failed batches
      final pendingBatches = batchBox.values.where((batch) {
        return batch.status == StorageKeys.statusPending ||
            batch.status == StorageKeys.statusFailed;
      }).toList();

      // Process each batch
      for (final batch in pendingBatches) {
        try {
          // Update status to uploading
          final updatedBatch = BatchModel(
            id: batch.id,
            name: batch.name,
            createdAt: batch.createdAt,
            status: StorageKeys.statusUploading,
            retryCount: batch.retryCount,
            imageIds: batch.imageIds,
          );
          await batchBox.put(batch.id, updatedBatch);
          await batchBox.flush();

          // STUB: Simulate API upload (replace with real HTTP call)
          // TODO: Replace with actual HTTP client (dio, http) to upload batch
          // Example: final response = await dio.post('/api/upload', data: ...);
          await Future.delayed(const Duration(seconds: 2));

          // Stubbed success - always succeeds for now
          // When implementing real API, check response status and handle errors
          // Mark as uploaded
          final uploadedBatch = BatchModel(
            id: batch.id,
            name: batch.name,
            createdAt: batch.createdAt,
            status: StorageKeys.statusUploaded,
            retryCount: batch.retryCount,
            imageIds: batch.imageIds,
          );
          await batchBox.put(batch.id, uploadedBatch);
          await batchBox.flush();
        } catch (e) {
          // Increment retry count and mark as failed
          final newRetryCount = batch.retryCount + 1;
          final status = newRetryCount >= 5
              ? StorageKeys.statusPermanentlyFailed
              : StorageKeys.statusFailed;

          final failedBatch = BatchModel(
            id: batch.id,
            name: batch.name,
            createdAt: batch.createdAt,
            status: status,
            retryCount: newRetryCount,
            imageIds: batch.imageIds,
          );
          await batchBox.put(batch.id, failedBatch);
          await batchBox.flush();
        }
      }

      // Ensure all changes are flushed to disk
      await batchBox.flush();

      // Close boxes
      await batchBox.close();

      return true; // Task succeeded
    } catch (e) {
      return false; // Task failed, WorkManager will retry
    }
  });
}

// STEP 6: Register Periodic and One-Off Tasks
// --------------------------------------------
// Call this after app initialization (e.g., in main() or a splash screen):

class WorkManagerService {
  /// Register periodic sync task
  ///
  /// Runs every 15 minutes (minimum allowed on Android) to sync pending batches
  static Future<void> registerPeriodicSync() async {
    await Workmanager().registerPeriodicTask(
      'periodic-sync-task',
      'imageSync',
      frequency: const Duration(minutes: 15), // Minimum on Android
      constraints: Constraints(
        networkType: NetworkType.connected, // Only run when connected
        requiresBatteryNotLow: true, // Don't drain battery
        requiresCharging: false,
      ),
      backoffPolicy: BackoffPolicy.exponential,
      backoffPolicyDelay: const Duration(seconds: 30),
    );
  }

  /// Register one-off sync task triggered by connectivity change
  ///
  /// This is called from SyncBloc when connectivity is restored
  static Future<void> registerOneOffSync() async {
    await Workmanager().registerOneOffTask(
      'one-off-sync-${DateTime.now().millisecondsSinceEpoch}',
      'imageSync',
      constraints: Constraints(networkType: NetworkType.connected),
      initialDelay: const Duration(
        seconds: 5,
      ), // Small delay to ensure stability
    );
  }

  /// Cancel all registered tasks
  static Future<void> cancelAllTasks() async {
    await Workmanager().cancelAll();
  }
}

// STEP 7: Integration with SyncBloc
// ----------------------------------
// In SyncBloc._onConnectivityChanged(), after detecting connectivity restored:
//
// if (event.isConnected) {
//   // Trigger immediate sync via use case
//   add(const TriggerSync());
//
//   // Also schedule a WorkManager one-off task as backup
//   await WorkManagerService.registerOneOffSync();
// }

// STEP 8: UI Integration - Reactive Updates
// ------------------------------------------
// **IMPORTANT: Hive Isolate Cache Synchronization Issue**

// Hive boxes opened in different isolates maintain separate in-memory caches.
// When WorkManager updates Hive in a background isolate, the main isolate's
// cache is NOT automatically updated. Hive's watch() only detects changes
// within the same isolate.

// **Solution Implemented**:
// In BatchLocalDataSourceImpl.getAllBatches(), we call `_batchBox.compact()`
// when creating a new stream subscription. This forces Hive to reload data
// from disk, ensuring background changes are visible.

// **How it works**:
// 1. WorkManager updates Hive directly in background isolate
// 2. Changes are written to disk via flush()
// 3. When app resumes, didChangeAppLifecycleState triggers LoadBatches event
// 4. BatchBloc restarts the subscription to getAllBatches()
// 5. getAllBatches() calls compact() to reload from disk
// 6. Fresh data is emitted through the stream
// 7. UI updates automatically via BlocBuilder

// This creates a reactive system where background sync results appear
// when the app is reopened, with the manual refresh button as a backup.

// STEP 9: Testing Background Execution
// -------------------------------------
// Android:
// - Enable "Don't keep activities" in Developer Options
// - Force stop the app, then trigger connectivity change
// - Check logcat for "WorkManager:" logs
//
// iOS:
// - Simulate background fetch in Xcode: Debug > Simulate Background Fetch
// - iOS limits background execution more strictly than Android
//
// Both:
// - Monitor Hive box contents before/after background execution
// - Verify batch status changes from pending → uploading → uploaded

// STEP 10: Production Considerations
// -----------------------------------
// 1. **Replace stubbed upload**: Swap mock API call with real HTTP client
//    (e.g., dio, http) in callbackDispatcher
//
// 2. **Handle large files**: Consider chunking, compression, resumable uploads
//
// 3. **Battery optimization**: Android Doze mode may delay tasks; use
//    setRequiresDeviceIdle(false) if immediate sync is critical
//
// 4. **iOS limitations**: Background fetch runs infrequently; consider
//    using push notifications to trigger sync when server is ready
//
// 5. **Error monitoring**: Log failures to Firebase Crashlytics or similar
//    for production debugging
//
// 6. **User control**: Provide settings to enable/disable background sync,
//    Wi-Fi-only mode, etc.

// ============================================================================
// End of WorkManager Integration Guide
// ============================================================================
