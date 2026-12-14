import 'package:equatable/equatable.dart';

import '../../domain/entities/sync_media_entities.dart';

sealed class OfflineSyncEvent extends Equatable {
  const OfflineSyncEvent();

  @override
  List<Object?> get props => const [];
}

final class OfflineSyncMonitoringStarted extends OfflineSyncEvent {
  const OfflineSyncMonitoringStarted();
}

final class OfflineSyncConnectivityChanged extends OfflineSyncEvent {
  const OfflineSyncConnectivityChanged({required this.isOnline});
  final bool isOnline;

  @override
  List<Object?> get props => [isOnline];
}

final class OfflineSyncFlushRequested extends OfflineSyncEvent {
  const OfflineSyncFlushRequested();
}

final class OfflineSyncStatsRefreshed extends OfflineSyncEvent {
  const OfflineSyncStatsRefreshed();
}

final class OfflineSyncCacheClearRequested extends OfflineSyncEvent {
  const OfflineSyncCacheClearRequested();
}

final class MediaImageUploadRequested extends OfflineSyncEvent {
  const MediaImageUploadRequested(this.params);
  final UploadMediaParams params;

  @override
  List<Object?> get props => [params];
}
