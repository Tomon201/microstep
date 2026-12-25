import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/errors/failures.dart';
import '../../../domain/usecases/battles_usecases.dart';
import 'battlefield_detail_event.dart';
import 'battlefield_detail_state.dart';

class BattlefieldDetailBloc
    extends Bloc<BattlefieldDetailEvent, BattlefieldDetailState> {
  BattlefieldDetailBloc({
    required GetBattlefieldDetailUseCase getDetail,
    required CreateBattleRoomUseCase createRoom,
    required DeleteBattlefieldUseCase deleteBattlefield,
  })  : _getDetail = getDetail,
        _createRoom = createRoom,
        _deleteBattlefield = deleteBattlefield,
        super(const BattlefieldDetailState()) {
    on<BattlefieldDetailRequested>(_onDetailRequested);
    on<BattlefieldRoomCreateRequested>(_onCreateRoomRequested);
    on<BattlefieldDeleteRequested>(_onDeleteRequested);
    on<BattlefieldCreatedRoomCleared>(
      (_, emit) => emit(state.copyWith(clearCreatedRoom: true)),
    );
  }

  final GetBattlefieldDetailUseCase _getDetail;
  final CreateBattleRoomUseCase _createRoom;
  final DeleteBattlefieldUseCase _deleteBattlefield;

  Future<void> _onDetailRequested(
    BattlefieldDetailRequested event,
    Emitter<BattlefieldDetailState> emit,
  ) async {
    emit(
      state.copyWith(
        isLoading: true,
        clearCreatedRoom: true,
        clearError: true,
        isOffline: false,
      ),
    );
    final res = await _getDetail(event.battlefieldId);
    res.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
          isOffline: failure is NetworkFailure,
        ),
      ),
      onSuccess: (detail) => emit(
        state.copyWith(
          isLoading: false,
          detail: detail,
          clearError: true,
          isOffline: false,
        ),
      ),
    );
  }

  Future<void> _onCreateRoomRequested(
    BattlefieldRoomCreateRequested event,
    Emitter<BattlefieldDetailState> emit,
  ) async {
    if (state.isCreatingRoom) return;
    emit(
      state.copyWith(
        isCreatingRoom: true,
        clearCreatedRoom: true,
        clearActionError: true,
        actionErrorOffline: false,
      ),
    );
    final res = await _createRoom(
      CreateBattleRoomParams(
        battlefieldId: event.battlefieldId,
        isPublic: event.isPublic,
        maxPlayers: event.maxPlayers,
      ),
    );
    res.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          isCreatingRoom: false,
          actionError: failure.message,
          actionErrorOffline: failure is NetworkFailure,
          actionRevision: state.actionRevision + 1,
        ),
      ),
      onSuccess: (room) => emit(
        state.copyWith(
          isCreatingRoom: false,
          createdRoom: room,
          clearActionError: true,
          actionErrorOffline: false,
          actionRevision: state.actionRevision + 1,
        ),
      ),
    );
  }

  Future<void> _onDeleteRequested(
    BattlefieldDeleteRequested event,
    Emitter<BattlefieldDetailState> emit,
  ) async {
    if (state.isDeleting) return;
    emit(
      state.copyWith(
        isDeleting: true,
        clearCreatedRoom: true,
        clearActionError: true,
        actionErrorOffline: false,
      ),
    );
    final res = await _deleteBattlefield(event.battlefieldId);
    res.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          isDeleting: false,
          clearCreatedRoom: true,
          actionError: failure.message,
          actionErrorOffline: failure is NetworkFailure,
          actionRevision: state.actionRevision + 1,
        ),
      ),
      onSuccess: (_) => emit(
        state.copyWith(
          isDeleting: false,
          isDeleted: true,
          clearCreatedRoom: true,
          clearActionError: true,
          actionErrorOffline: false,
          actionRevision: state.actionRevision + 1,
        ),
      ),
    );
  }
}
