import 'package:equatable/equatable.dart';

import '../../../domain/entities/battle_entities.dart';

final class BattlefieldDetailState extends Equatable {
  const BattlefieldDetailState({
    this.isLoading = true,
    this.detail,
    this.errorMessage,
    this.isOffline = false,
    this.isCreatingRoom = false,
    this.createdRoom,
    this.isDeleting = false,
    this.isDeleted = false,
    this.actionError,
    this.actionErrorOffline = false,
    this.actionRevision = 0,
  });

  final bool isLoading;
  final BattlefieldDetailEntity? detail;
  final String? errorMessage;
  final bool isOffline;

  final bool isCreatingRoom;
  final BattleRoomCreatedEntity? createdRoom;
  final bool isDeleting;
  final bool isDeleted;
  final String? actionError;
  final bool actionErrorOffline;
  final int actionRevision;

  BattlefieldDetailState copyWith({
    bool? isLoading,
    BattlefieldDetailEntity? detail,
    String? errorMessage,
    bool clearError = false,
    bool? isOffline,
    bool? isCreatingRoom,
    BattleRoomCreatedEntity? createdRoom,
    bool clearCreatedRoom = false,
    bool? isDeleting,
    bool? isDeleted,
    String? actionError,
    bool clearActionError = false,
    bool? actionErrorOffline,
    int? actionRevision,
  }) {
    return BattlefieldDetailState(
      isLoading: isLoading ?? this.isLoading,
      detail: detail ?? this.detail,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isOffline: isOffline ?? this.isOffline,
      isCreatingRoom: isCreatingRoom ?? this.isCreatingRoom,
      createdRoom:
          clearCreatedRoom ? null : (createdRoom ?? this.createdRoom),
      isDeleting: isDeleting ?? this.isDeleting,
      isDeleted: isDeleted ?? this.isDeleted,
      actionError:
          clearActionError ? null : (actionError ?? this.actionError),
      actionErrorOffline: actionErrorOffline ?? this.actionErrorOffline,
      actionRevision: actionRevision ?? this.actionRevision,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        detail,
        errorMessage,
        isOffline,
        isCreatingRoom,
        createdRoom,
        isDeleting,
        isDeleted,
        actionError,
        actionErrorOffline,
        actionRevision,
      ];
}
