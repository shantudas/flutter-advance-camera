import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';
import '../constants/storage_keys.dart';
import '../../features/sync/data/models/batch_model.dart';
import '../../features/sync/data/models/image_record_model.dart';
import 'injection_container.config.dart';

final getIt = GetIt.instance;

@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
)
/// Initialize dependency injection
Future<void> configureDependencies() async {
  // Initialize Hive
  await Hive.initFlutter();

  // Register Hive adapters
  if (!Hive.isAdapterRegistered(StorageKeys.batchModelTypeId)) {
    Hive.registerAdapter(BatchModelAdapter());
  }
  if (!Hive.isAdapterRegistered(StorageKeys.imageRecordModelTypeId)) {
    Hive.registerAdapter(ImageRecordModelAdapter());
  }

  // Open Hive boxes
  await Hive.openBox<BatchModel>(StorageKeys.batchesBox);
  await Hive.openBox<ImageRecordModel>(StorageKeys.imageRecordsBox);

  // Register external dependencies
  getIt.registerLazySingleton<Connectivity>(() => Connectivity());
  getIt.registerLazySingleton<Uuid>(() => const Uuid());

  // Initialize injectable dependencies
  getIt.init();
}
