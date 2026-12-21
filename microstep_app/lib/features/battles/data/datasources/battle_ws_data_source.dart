import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/entities/battle_ws_entities.dart';
import '../models/battle_models.dart';

abstract interface class BattleWsDataSource {
  Future<BattleRoomConnection> connect({
    required String roomCode,
    required String playerId,
    required String displayName,
  });
}

final class BattleWsDataSourceImpl implements BattleWsDataSource {
  const BattleWsDataSourceImpl({this.baseUrl = AppConfig.apiBaseUrl});

  final String baseUrl;

  @override
  Future<BattleRoomConnection> connect({
    required String roomCode,
    required String playerId,
    required String displayName,
  }) async {
    final uri = ApiEndpoints.battleRoomWsUri(
      roomCode: roomCode,
      playerId: playerId,
      displayName: displayName,
      baseUrl: baseUrl,
    );

    final channel = WebSocketChannel.connect(uri);
    try {
      await channel.ready;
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

  void _onDone() {
    if (_isClosed || _eventsController.isClosed) return;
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
