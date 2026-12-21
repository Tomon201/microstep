import 'package:equatable/equatable.dart';

import '../../../domain/entities/battle_entities.dart';
import 'battles_hub_event.dart';

final class BattlesHubState extends Equatable {
  const BattlesHubState({
    this.activeTab = BattleHubTab.openRooms,
    this.isLoadingOpenRooms = false,
    this.isLoadingPublic = false,
    this.isLoadingMine = false,
    this.hasLoadedOpenRooms = false,
    this.hasLoadedPublic = false,
    this.hasLoadedMine = false,
    this.openRooms = const [],
    this.publicBattlefields = const [],
    this.myBattlefields = const [],
    this.openRoomsError,
    this.publicError,
    this.mineError,
    this.openRoomsOffline = false,
    this.publicOffline = false,
    this.mineOffline = false,
    this.isCheckingCode = false,
    this.joinErrorCode,
    this.joinErrorOffline = false,
    this.verifiedRoomCode,
    this.joinRevision = 0,
  });

  final BattleHubTab activeTab;
  final bool isLoadingOpenRooms;
  final bool isLoadingPublic;
  final bool isLoadingMine;
  final bool hasLoadedOpenRooms;
  final bool hasLoadedPublic;
  final bool hasLoadedMine;
  final List<PublicBattleRoomEntity> openRooms;
  final List<BattlefieldSummaryEntity> publicBattlefields;
  final List<BattlefieldSummaryEntity> myBattlefields;
  final String? openRoomsError;
  final String? publicError;
  final String? mineError;
  final bool openRoomsOffline;
  final bool publicOffline;
  final bool mineOffline;

  final bool isCheckingCode;
  final String? joinErrorCode;
  final bool joinErrorOffline;
  final String? verifiedRoomCode;
  final int joinRevision;

  BattlesHubState copyWith({
    BattleHubTab? activeTab,
    bool? isLoadingOpenRooms,
    bool? isLoadingPublic,
    bool? isLoadingMine,
    bool? hasLoadedOpenRooms,
    bool? hasLoadedPublic,
    bool? hasLoadedMine,
    List<PublicBattleRoomEntity>? openRooms,
    List<BattlefieldSummaryEntity>? publicBattlefields,
    List<BattlefieldSummaryEntity>? myBattlefields,
    String? openRoomsError,
    bool clearOpenRoomsError = false,
    String? publicError,
    bool clearPublicError = false,
    String? mineError,
    bool clearMineError = false,
    bool? openRoomsOffline,
    bool? publicOffline,
    bool? mineOffline,
    bool? isCheckingCode,
    String? joinErrorCode,
    bool clearJoinError = false,
    bool? joinErrorOffline,
    String? verifiedRoomCode,
    bool clearVerifiedRoom = false,
    int? joinRevision,
  }) {
    return BattlesHubState(
      activeTab: activeTab ?? this.activeTab,
      isLoadingOpenRooms: isLoadingOpenRooms ?? this.isLoadingOpenRooms,
      isLoadingPublic: isLoadingPublic ?? this.isLoadingPublic,
      isLoadingMine: isLoadingMine ?? this.isLoadingMine,
      hasLoadedOpenRooms: hasLoadedOpenRooms ?? this.hasLoadedOpenRooms,
      hasLoadedPublic: hasLoadedPublic ?? this.hasLoadedPublic,
      hasLoadedMine: hasLoadedMine ?? this.hasLoadedMine,
      openRooms: openRooms ?? this.openRooms,
      publicBattlefields: publicBattlefields ?? this.publicBattlefields,
      myBattlefields: myBattlefields ?? this.myBattlefields,
      openRoomsError: clearOpenRoomsError
          ? null
          : (openRoomsError ?? this.openRoomsError),
      publicError:
          clearPublicError ? null : (publicError ?? this.publicError),
      mineError: clearMineError ? null : (mineError ?? this.mineError),
      openRoomsOffline: openRoomsOffline ?? this.openRoomsOffline,
      publicOffline: publicOffline ?? this.publicOffline,
      mineOffline: mineOffline ?? this.mineOffline,
      isCheckingCode: isCheckingCode ?? this.isCheckingCode,
      joinErrorCode:
          clearJoinError ? null : (joinErrorCode ?? this.joinErrorCode),
      joinErrorOffline: joinErrorOffline ?? this.joinErrorOffline,
      verifiedRoomCode: clearVerifiedRoom
          ? null
          : (verifiedRoomCode ?? this.verifiedRoomCode),
      joinRevision: joinRevision ?? this.joinRevision,
    );
  }

  @override
  List<Object?> get props => [
        activeTab,
        isLoadingOpenRooms,
        isLoadingPublic,
        isLoadingMine,
        hasLoadedOpenRooms,
        hasLoadedPublic,
        hasLoadedMine,
        openRooms,
        publicBattlefields,
        myBattlefields,
        openRoomsError,
        publicError,
        mineError,
        openRoomsOffline,
        publicOffline,
        mineOffline,
        isCheckingCode,
        joinErrorCode,
        joinErrorOffline,
        verifiedRoomCode,
        joinRevision,
      ];
}
