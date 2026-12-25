import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/storage/secure_token_storage.dart';
import '../../domain/entities/battle_ws_entities.dart';
import '../models/battle_models.dart';

abstract interface class BattleWsDataSource {
  Future<BattleRoomConnection> connect({
    required String roomCode,
    String? accessToken,
  });
}

final class BattleWsDataSourceImpl implements BattleWsDataSource {
  const BattleWsDataSourceImpl({
    required TokenStorage tokenStorage,
    this.baseUrl = AppConfig.apiBaseUrl,
    this.connectTimeout = AppConfig.connectTimeout,
  }) : _tokenStorage = tokenStorage;

  final TokenStorage _tokenStorage;
  final String baseUrl;
  final Duration connectTimeout;

  @override
  Future<BattleRoomConnection> connect({
    required String roomCode,
    String? accessToken,
  }) async {
    final token =
        (accessToken ?? await _tokenStorage.readAccessToken())?.trim() ?? '';
    if (token.isEmpty) {
      throw const UnauthorizedException('error_unauthorized');
    }

    final uri = ApiEndpoints.battleRoomWsUri(
      roomCode: roomCode,
      accessToken: token,
      baseUrl: baseUrl,
    );

    final channel = WebSocketChannel.connect(uri);
    try {
      await channel.ready.timeout(connectTimeout);
    } catch (_) {
      try {
        await channel.sink.close();
      } catch (_) {}
      throw const NetworkException();
    }
    return _BattleRoomChannelConnection(channel);
  }
}

final class _BattleRoomChannelConnection implements BattleRoomConnection {
  _BattleRoomChannelConnection(this._channel) {
    _subscription = _channel.stream.listen(
      _onMessage,
      onError: _onError,
      onDone: _onDone,
      cancelOnError: false,
    );
  }

  final WebSocketChannel _channel;
  final StreamController<BattleServerEvent> _eventsController =
      StreamController<BattleServerEvent>.broadcast();
  StreamSubscription<dynamic>? _subscription;
  bool _isClosed = false;
  bool _hasTerminalServerEvent = false;

  @override
  Stream<BattleServerEvent> get events => _eventsController.stream;

  void _onMessage(dynamic raw) {
    if (_isClosed || _eventsController.isClosed) return;
    try {
      final decoded = raw is String ? jsonDecode(raw) : raw;
      if (decoded is! Map) return;
      final event = BattleServerEventParser.tryParse(
        Map<String, dynamic>.from(decoded),
      );
      if (event != null && !_eventsController.isClosed) {
        if (event is BattleServerErrorEvent ||
            event is BattleMatchCancelledEvent) {
          _hasTerminalServerEvent = true;
        }
        _eventsController.add(event);
      }
    } catch (_) {
      // Ignore malformed frames safely.
    }
  }

  void _onError(Object error, StackTrace stackTrace) {
    if (_isClosed || _eventsController.isClosed) return;
    _eventsController.addError(error, stackTrace);
  }

  String? _errorCodeFromCloseCode(int? closeCode) => switch (closeCode) {
        4401 => 'error_unauthorized',
        4000 => 'error_invalid_params',
        4002 => 'error_room_expired',
        4003 => 'error_match_started',
        4004 => 'error_room_not_found',
        4005 => 'error_room_full',
        _ => null,
      };

  void _onDone() {
    if (_isClosed || _eventsController.isClosed) return;
    final closeError = _errorCodeFromCloseCode(_channel.closeCode);
    if (!_hasTerminalServerEvent && closeError != null) {
      _hasTerminalServerEvent = true;
      _eventsController.add(BattleServerErrorEvent(code: closeError));
    }
    _eventsController.close();
  }

  void _send(Map<String, dynamic> payload) {
    if (_isClosed) return;
    try {
      _channel.sink.add(jsonEncode(payload));
    } catch (_) {
      // Socket already closed or disconnecting.
    }
  }

  @override
  void sendStartMatch() => _send({'type': 'start_match'});

  @override
  void sendSubmitAnswer(int answerIndex) => _send({
        'type': 'submit_answer',
        'answer_index': answerIndex,
      });

  @override
  void sendPickQuestion(String questionId) => _send({
        'type': 'pick_question',
        'question_id': questionId,
      });

  @override
  void sendRematch() => _send({'type': 'rematch'});

  @override
  void sendLeave() => _send({'type': 'leave'});

  @override
  Future<void> close() async {
    if (_isClosed) return;
    _isClosed = true;
    await _subscription?.cancel();
    _subscription = null;
    try {
      await _channel.sink.close();
    } catch (_) {}
    if (!_eventsController.isClosed) {
      await _eventsController.close();
    }
  }
}
