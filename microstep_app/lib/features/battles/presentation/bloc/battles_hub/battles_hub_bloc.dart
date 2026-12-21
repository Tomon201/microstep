import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../../../domain/usecases/battles_usecases.dart';
import 'battles_hub_event.dart';
import 'battles_hub_state.dart';

/// Hub BLoC for Battles: manual refresh only (zero auto-polling timers).
class BattlesHubBloc extends Bloc<BattlesHubEvent, BattlesHubState> {
  BattlesHubBloc({
    required GetPublicBattleRoomsUseCase getPublicRooms,
    required GetBattlefieldsUseCase getBattlefields,
    required CheckBattleRoomUseCase checkRoom,
  })  : _getPublicRooms = getPublicRooms,
        _getBattlefields = getBattlefields,
        _checkRoom = checkRoom,
        super(const BattlesHubState()) {
    on<BattlesHubStarted>(_onStarted);
    on<BattlesHubTabSelected>(_onTabSelected);
    on<BattlesHubRefreshed>(_onRefreshed);
    on<BattlesHubJoinByCodeSubmitted>(_onJoinByCodeSubmitted);
    on<BattlesHubJoinStateCleared>(_onJoinStateCleared);
  }

  final GetPublicBattleRoomsUseCase _getPublicRooms;
  final GetBattlefieldsUseCase _getBattlefields;
  final CheckBattleRoomUseCase _checkRoom;

  Future<void> _onStarted(
    BattlesHubStarted event,
    Emitter<BattlesHubState> emit,
  ) async {
    await _loadOpenRooms(emit);
  }

  Future<void> _onTabSelected(
    BattlesHubTabSelected event,
    Emitter<BattlesHubState> emit,
  ) async {
    emit(state.copyWith(activeTab: event.tab));
    switch (event.tab) {
      case BattleHubTab.openRooms:
        if (!state.hasLoadedOpenRooms && !state.isLoadingOpenRooms) {
          await _loadOpenRooms(emit);
        }
      case BattleHubTab.publicBattlefields:
        if (!state.hasLoadedPublic && !state.isLoadingPublic) {
          await _loadBattlefields(emit, scope: 'public');
        }
      case BattleHubTab.myBattlefields:
        if (!state.hasLoadedMine && !state.isLoadingMine) {
          await _loadBattlefields(emit, scope: 'mine');
        }
    }
  }

  Future<void> _onRefreshed(
    BattlesHubRefreshed event,
    Emitter<BattlesHubState> emit,
  ) async {
    final tab = event.tab ?? state.activeTab;
    switch (tab) {
      case BattleHubTab.openRooms:
        await _loadOpenRooms(emit);
      case BattleHubTab.publicBattlefields:
        await _loadBattlefields(emit, scope: 'public');
      case BattleHubTab.myBattlefields:
        await _loadBattlefields(emit, scope: 'mine');
    }
  }

  Future<void> _loadOpenRooms(Emitter<BattlesHubState> emit) async {
    emit(
      state.copyWith(
        isLoadingOpenRooms: true,
        clearOpenRoomsError: true,
        openRoomsOffline: false,
      ),
    );
    final res = await _getPublicRooms(const NoParams());
    res.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          isLoadingOpenRooms: false,
          hasLoadedOpenRooms: true,
          openRoomsError: failure.message,
          openRoomsOffline: failure is NetworkFailure,
        ),
      ),
      onSuccess: (rooms) => emit(
        state.copyWith(
          isLoadingOpenRooms: false,
          hasLoadedOpenRooms: true,
          openRooms: rooms,
          clearOpenRoomsError: true,
          openRoomsOffline: false,
        ),
      ),
    );
  }

  Future<void> _loadBattlefields(
    Emitter<BattlesHubState> emit, {
    required String scope,
  }) async {
    final isMine = scope == 'mine';
    emit(
      isMine
          ? state.copyWith(
              isLoadingMine: true,
              clearMineError: true,
              mineOffline: false,
            )
          : state.copyWith(
              isLoadingPublic: true,
              clearPublicError: true,
              publicOffline: false,
            ),
    );
    final res = await _getBattlefields(scope);
    res.fold(
      onFailure: (failure) => emit(
        isMine
            ? state.copyWith(
                isLoadingMine: false,
                hasLoadedMine: true,
                mineError: failure.message,
                mineOffline: failure is NetworkFailure,
              )
            : state.copyWith(
                isLoadingPublic: false,
                hasLoadedPublic: true,
                publicError: failure.message,
                publicOffline: failure is NetworkFailure,
              ),
      ),
      onSuccess: (items) => emit(
        isMine
            ? state.copyWith(
                isLoadingMine: false,
                hasLoadedMine: true,
                myBattlefields: items,
                clearMineError: true,
                mineOffline: false,
              )
            : state.copyWith(
                isLoadingPublic: false,
                hasLoadedPublic: true,
                publicBattlefields: items,
                clearPublicError: true,
                publicOffline: false,
              ),
      ),
    );
  }

  Future<void> _onJoinByCodeSubmitted(
    BattlesHubJoinByCodeSubmitted event,
    Emitter<BattlesHubState> emit,
  ) async {
    if (state.isCheckingCode) return;
    final code = event.roomCode.trim();
    if (code.length != 4) {
      emit(
        state.copyWith(
          joinErrorCode: 'error_room_not_found',
          joinErrorOffline: false,
          clearVerifiedRoom: true,
          joinRevision: state.joinRevision + 1,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isCheckingCode: true,
        clearJoinError: true,
        joinErrorOffline: false,
        clearVerifiedRoom: true,
      ),
    );

    final res = await _checkRoom(code);
    res.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          isCheckingCode: false,
          joinErrorCode: failure.message,
          joinErrorOffline: failure is NetworkFailure,
          joinRevision: state.joinRevision + 1,
        ),
      ),
      onSuccess: (room) {
        if (room.canJoin) {
          emit(
            state.copyWith(
              isCheckingCode: false,
              verifiedRoomCode: room.roomCode,
              clearJoinError: true,
              joinErrorOffline: false,
              joinRevision: state.joinRevision + 1,
            ),
          );
        } else {
          emit(
            state.copyWith(
              isCheckingCode: false,
              joinErrorCode: room.errorCode ?? 'error_generic',
              joinErrorOffline: false,
              clearVerifiedRoom: true,
              joinRevision: state.joinRevision + 1,
            ),
          );
        }
      },
    );
  }

  void _onJoinStateCleared(
    BattlesHubJoinStateCleared event,
    Emitter<BattlesHubState> emit,
  ) {
    emit(
      state.copyWith(
        clearJoinError: true,
        joinErrorOffline: false,
        clearVerifiedRoom: true,
      ),
    );
  }
}
