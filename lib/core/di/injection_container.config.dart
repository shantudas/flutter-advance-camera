// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:connectivity_plus/connectivity_plus.dart' as _i895;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:uuid/uuid.dart' as _i706;

import '../../features/camera/data/datasources/camera_local_data_source.dart'
    as _i694;
import '../../features/camera/data/repositories/camera_repository_impl.dart'
    as _i145;
import '../../features/camera/domain/repositories/camera_repository.dart'
    as _i491;
import '../../features/camera/domain/usecases/capture_image.dart' as _i843;
import '../../features/camera/domain/usecases/initialize_camera.dart' as _i156;
import '../../features/camera/domain/usecases/set_zoom.dart' as _i493;
import '../../features/camera/domain/usecases/tap_to_focus.dart' as _i225;
import '../../features/camera/presentation/bloc/camera/camera_bloc.dart'
    as _i493;
import '../../features/sync/data/datasources/batch_local_data_source.dart'
    as _i524;
import '../../features/sync/data/datasources/sync_local_data_source.dart'
    as _i1037;
import '../../features/sync/data/datasources/upload_data_source.dart' as _i224;
import '../../features/sync/data/repositories/batch_repository_impl.dart'
    as _i832;
import '../../features/sync/data/repositories/sync_repository_impl.dart'
    as _i91;
import '../../features/sync/domain/repositories/batch_repository.dart' as _i912;
import '../../features/sync/domain/repositories/sync_repository.dart' as _i129;
import '../../features/sync/domain/usecases/create_batch.dart' as _i387;
import '../../features/sync/domain/usecases/delete_batch.dart' as _i253;
import '../../features/sync/domain/usecases/finalize_batch.dart' as _i495;
import '../../features/sync/domain/usecases/get_pending_batches.dart' as _i354;
import '../../features/sync/domain/usecases/retry_batch.dart' as _i484;
import '../../features/sync/domain/usecases/trigger_sync.dart' as _i109;
import '../../features/sync/presentation/bloc/batch/batch_bloc.dart' as _i629;
import '../../features/sync/presentation/bloc/sync/sync_bloc.dart' as _i741;
import '../network/network_info.dart' as _i932;
import '../utils/permission_handler.dart' as _i245;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    gh.lazySingleton<_i245.AppPermissionHandler>(
        () => _i245.AppPermissionHandler());
    gh.lazySingleton<_i224.UploadDataSource>(
        () => _i224.MockUploadDataSource());
    gh.lazySingleton<_i524.BatchLocalDataSource>(
        () => _i524.BatchLocalDataSourceImpl());
    gh.lazySingleton<_i932.NetworkInfo>(
        () => _i932.NetworkInfoImpl(gh<_i895.Connectivity>()));
    gh.lazySingleton<_i694.CameraLocalDataSource>(
        () => _i694.CameraLocalDataSourceImpl());
    gh.lazySingleton<_i1037.SyncLocalDataSource>(
        () => _i1037.SyncLocalDataSourceImpl(gh<_i524.BatchLocalDataSource>()));
    gh.lazySingleton<_i912.BatchRepository>(() => _i832.BatchRepositoryImpl(
          gh<_i524.BatchLocalDataSource>(),
          gh<_i706.Uuid>(),
        ));
    gh.lazySingleton<_i129.SyncRepository>(() => _i91.SyncRepositoryImpl(
          gh<_i524.BatchLocalDataSource>(),
          gh<_i224.UploadDataSource>(),
          gh<_i932.NetworkInfo>(),
        ));
    gh.lazySingleton<_i354.GetPendingBatches>(
        () => _i354.GetPendingBatches(gh<_i912.BatchRepository>()));
    gh.lazySingleton<_i387.CreateBatch>(
        () => _i387.CreateBatch(gh<_i912.BatchRepository>()));
    gh.lazySingleton<_i495.FinalizeBatch>(
        () => _i495.FinalizeBatch(gh<_i912.BatchRepository>()));
    gh.lazySingleton<_i253.DeleteBatch>(
        () => _i253.DeleteBatch(gh<_i912.BatchRepository>()));
    gh.lazySingleton<_i491.CameraRepository>(
        () => _i145.CameraRepositoryImpl(gh<_i694.CameraLocalDataSource>()));
    gh.lazySingleton<_i109.TriggerSync>(
        () => _i109.TriggerSync(gh<_i129.SyncRepository>()));
    gh.lazySingleton<_i484.RetryBatch>(
        () => _i484.RetryBatch(gh<_i129.SyncRepository>()));
    gh.factory<_i629.BatchBloc>(() => _i629.BatchBloc(
          gh<_i354.GetPendingBatches>(),
          gh<_i253.DeleteBatch>(),
          gh<_i484.RetryBatch>(),
        ));
    gh.lazySingleton<_i225.TapToFocus>(
        () => _i225.TapToFocus(gh<_i491.CameraRepository>()));
    gh.lazySingleton<_i156.InitializeCamera>(
        () => _i156.InitializeCamera(gh<_i491.CameraRepository>()));
    gh.lazySingleton<_i493.SetZoom>(
        () => _i493.SetZoom(gh<_i491.CameraRepository>()));
    gh.lazySingleton<_i843.CaptureImage>(() => _i843.CaptureImage(
          gh<_i491.CameraRepository>(),
          gh<_i912.BatchRepository>(),
          gh<_i706.Uuid>(),
        ));
    gh.factory<_i741.SyncBloc>(() => _i741.SyncBloc(
          gh<_i109.TriggerSync>(),
          gh<_i484.RetryBatch>(),
          gh<_i354.GetPendingBatches>(),
          gh<_i895.Connectivity>(),
        ));
    gh.factory<_i493.CameraBloc>(() => _i493.CameraBloc(
          initializeCamera: gh<_i156.InitializeCamera>(),
          setZoom: gh<_i493.SetZoom>(),
          tapToFocus: gh<_i225.TapToFocus>(),
          captureImage: gh<_i843.CaptureImage>(),
        ));
    return this;
  }
}
