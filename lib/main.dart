import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:workmanager/workmanager.dart';
import 'core/di/injection_container.dart';
import 'core/services/workmanager_service.dart';
import 'core/utils/date_formatter.dart';
import 'features/sync/domain/usecases/create_batch.dart';
import 'features/camera/presentation/bloc/camera/camera_bloc.dart';
import 'features/camera/presentation/pages/camera_preview_screen.dart';
import 'features/sync/presentation/pages/pending_uploads_screen.dart';

// ============================================================================
// WORKMANAGER INTEGRATION
// ============================================================================
// WorkManager is now enabled with version ^0.9.0+3 for background sync operations.
//
// To activate background sync:
// 1. Import: import 'package:workmanager/workmanager.dart';
// 2. Import: import 'core/services/workmanager_service.dart';
// 3. Initialize in main() before runApp():
//    await Workmanager().initialize(
//      callbackDispatcher,
//      isInDebugMode: kDebugMode,
//    );
// 4. Register periodic task after app launch:
//    await WorkManagerService.registerPeriodicSync();
//
// See lib/core/services/workmanager_service.dart for complete integration guide
// ============================================================================

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize dependencies
  await configureDependencies();

  // Initialize WorkManager for background sync
  await Workmanager().initialize(
    callbackDispatcher,
    isInDebugMode: true, // Set to false in production
  );

  // Register periodic sync task (runs every 15 minutes)
  await WorkManagerService.registerPeriodicSync();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Advanced Camera',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.yellow,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
      ),
      home: const HomeScreen(),
    );
  }
}

/// Home screen with option to create a new batch and start camera
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _createBatchAndStartCamera(BuildContext context) async {
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // Create a new batch with timestamp name
      final createBatch = getIt<CreateBatch>();
      final batchName =
          'Batch_${DateFormatter.formatBatchDate(DateTime.now())}';
      final result = await createBatch(CreateBatchParams(batchName));

      if (!context.mounted) return;

      // Close loading dialog
      Navigator.of(context).pop();

      result.fold(
        (failure) {
          // Show error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to create batch: ${failure.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        },
        (batch) {
          // Navigate to camera screen with the created batch ID
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => BlocProvider(
                create: (context) => getIt<CameraBloc>(),
                child: CameraPreviewScreen(batchId: batch.id),
              ),
            ),
          );
        },
      );
    } catch (e) {
      if (!context.mounted) return;
      Navigator.of(context).pop(); // Close loading dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Advanced Camera')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.camera_alt, size: 100, color: Colors.yellow),
              const SizedBox(height: 32),
              const Text(
                'Advanced Camera & Sync Engine',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'Capture images with advanced zoom controls and tap-to-focus',
                style: TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              ElevatedButton.icon(
                onPressed: () => _createBatchAndStartCamera(context),
                icon: const Icon(Icons.camera),
                label: const Text('Start New Batch'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  textStyle: const TextStyle(fontSize: 18),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const PendingUploadsScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.upload),
                label: const Text('View Pending Uploads'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  textStyle: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
