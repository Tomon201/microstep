import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Immutable pair item consumed by [MatchingPairsWidget].
@immutable
class MatchingPairData {
  const MatchingPairData({
    required this.id,
    required this.left,
    required this.right,
  });

  final String id;
  final String left;
  final String right;
}

/// Reusable 2-column matching pairs widget with curved [CustomPainter] lines,
/// designed for both Stage 3B (`LessonPlayerPage`) and Stage 5 (Quizlet Match mode).
///
/// - [connections] maps `leftIndex -> rightOriginalIndex`.
/// - Supports tap-to-connect (left -> right or right -> left, tap connected
///   card to disconnect) AND drag-to-connect across the center gutter.
/// - When [isChecked] is true, correct pairs highlight in `colors.success`
///   and incorrect/missing pairs highlight in `theme.colorScheme.error`.
class MatchingPairsWidget extends StatefulWidget {
  const MatchingPairsWidget({
    super.key,
    required this.pairs,
    required this.onConnectionsChanged,
    this.connections = const {},
    this.isChecked = false,
    this.shuffleSeed,
    this.instructionText,
  });

  final List<MatchingPairData> pairs;
  final Map<int, int> connections;
  final ValueChanged<Map<int, int>> onConnectionsChanged;
  final bool isChecked;
  final int? shuffleSeed;
  final String? instructionText;

  @override
  State<MatchingPairsWidget> createState() => _MatchingPairsWidgetState();
}

class _MatchingPairsWidgetState extends State<MatchingPairsWidget> {
  final GlobalKey _stackKey = GlobalKey();
  late List<GlobalKey> _leftKeys;
  late List<GlobalKey> _rightKeys;
  late List<int> _shuffledRightIndices;

  Map<int, Offset> _leftAnchors = const {};
  Map<int, Offset> _rightAnchors = const {};
  Map<int, Rect> _leftRects = const {};
  Map<int, Rect> _rightRects = const {};

  int? _selectedLeftIndex;
  int? _selectedRightOrigIndex;

  bool _isDragging = false;
  bool _dragFromLeft = true;
  int? _dragSourceIndex;
  Offset? _dragPointerLocal;

  @override
  void initState() {
    super.initState();
    _initKeysAndShuffle();
    _scheduleMeasure();
  }

  @override
  void didUpdateWidget(covariant MatchingPairsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final seedChanged = oldWidget.shuffleSeed != widget.shuffleSeed;
    final pairsChanged = oldWidget.pairs.length != widget.pairs.length ||
        _pairsSignature(oldWidget.pairs) != _pairsSignature(widget.pairs);
    if (seedChanged || pairsChanged) {
      _selectedLeftIndex = null;
      _selectedRightOrigIndex = null;
      _initKeysAndShuffle();
    }
    _scheduleMeasure();
  }

  String _pairsSignature(List<MatchingPairData> list) =>
      list.map((p) => '${p.id}:${p.left}=>${p.right}').join('|');

  void _initKeysAndShuffle() {
    final count = widget.pairs.length;
    _leftKeys = List.generate(count, (_) => GlobalKey());
    _rightKeys = List.generate(count, (_) => GlobalKey());
    _shuffledRightIndices = List<int>.generate(count, (i) => i);

    if (count >= 2) {
      final seed = widget.shuffleSeed ??
          widget.pairs.fold<int>(
            17,
            (acc, p) => acc * 31 + p.left.hashCode ^ p.right.hashCode,
          );
      _shuffledRightIndices.shuffle(math.Random(seed));
      final isIdentity = List<int>.generate(count, (i) => i)
          .every((i) => _shuffledRightIndices[i] == i);
      if (isIdentity) {
        final tmp = _shuffledRightIndices[0];
        _shuffledRightIndices[0] = _shuffledRightIndices[1];
        _shuffledRightIndices[1] = tmp;
      }
    }
  }

  void _scheduleMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _measureAnchors();
    });
  }

  void _measureAnchors() {
    final stackBox =
        _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (stackBox == null || !stackBox.hasSize) return;

    final nextLeftAnchors = <int, Offset>{};
    final nextRightAnchors = <int, Offset>{};
    final nextLeftRects = <int, Rect>{};
    final nextRightRects = <int, Rect>{};

    for (var i = 0; i < _leftKeys.length; i++) {
      final box = _leftKeys[i].currentContext?.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        final topLeft = stackBox.globalToLocal(box.localToGlobal(Offset.zero));
        final rect = topLeft & box.size;
        nextLeftRects[i] = rect;
        nextLeftAnchors[i] = Offset(rect.right, rect.center.dy);
      }
    }

    for (var pos = 0; pos < _rightKeys.length; pos++) {
      final origIdx = _shuffledRightIndices[pos];
      final box =
          _rightKeys[pos].currentContext?.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        final topLeft = stackBox.globalToLocal(box.localToGlobal(Offset.zero));
        final rect = topLeft & box.size;
        nextRightRects[origIdx] = rect;
        nextRightAnchors[origIdx] = Offset(rect.left, rect.center.dy);
      }
    }

    if (!_mapsApproxEqual(_leftAnchors, nextLeftAnchors) ||
        !_mapsApproxEqual(_rightAnchors, nextRightAnchors)) {
      setState(() {
        _leftAnchors = nextLeftAnchors;
        _rightAnchors = nextRightAnchors;
        _leftRects = nextLeftRects;
        _rightRects = nextRightRects;
      });
    } else {
      _leftRects = nextLeftRects;
      _rightRects = nextRightRects;
    }
  }

  bool _mapsApproxEqual(Map<int, Offset> a, Map<int, Offset> b) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      final other = b[entry.key];
      if (other == null) return false;
      if ((entry.value - other).distance > 0.75) return false;
    }
    return true;
  }

  bool _isPairCorrect(int leftIndex, int rightOrigIndex) {
    if (leftIndex < 0 ||
        leftIndex >= widget.pairs.length ||
        rightOrigIndex < 0 ||
        rightOrigIndex >= widget.pairs.length) {
      return false;
    }
    return widget.pairs[leftIndex].right.trim() ==
        widget.pairs[rightOrigIndex].right.trim();
  }

  int? _connectedLeftForRight(int rightOrigIndex) {
    for (final entry in widget.connections.entries) {
      if (entry.value == rightOrigIndex) return entry.key;
    }
    return null;
  }

  void _connectPair(int leftIndex, int rightOrigIndex) {
    if (widget.isChecked) return;
    final next = Map<int, int>.from(widget.connections);
    next.removeWhere((_, v) => v == rightOrigIndex);
    next[leftIndex] = rightOrigIndex;
    setState(() {
      _selectedLeftIndex = null;
      _selectedRightOrigIndex = null;
    });
    widget.onConnectionsChanged(next);
  }

  void _disconnectLeft(int leftIndex) {
    if (widget.isChecked) return;
    if (!widget.connections.containsKey(leftIndex)) return;
    final next = Map<int, int>.from(widget.connections)..remove(leftIndex);
    widget.onConnectionsChanged(next);
  }

  void _handleLeftTap(int leftIndex) {
    if (widget.isChecked) return;
    if (_selectedRightOrigIndex != null) {
      _connectPair(leftIndex, _selectedRightOrigIndex!);
      return;
    }
    if (_selectedLeftIndex == leftIndex) {
      if (widget.connections.containsKey(leftIndex)) {
        _disconnectLeft(leftIndex);
      }
      setState(() => _selectedLeftIndex = null);
      return;
    }
    if (_selectedLeftIndex == null &&
        widget.connections.containsKey(leftIndex)) {
      _disconnectLeft(leftIndex);
      return;
    }
    setState(() => _selectedLeftIndex = leftIndex);
  }

  void _handleRightTap(int rightOrigIndex) {
    if (widget.isChecked) return;
    if (_selectedLeftIndex != null) {
      _connectPair(_selectedLeftIndex!, rightOrigIndex);
      return;
    }
    final existingLeft = _connectedLeftForRight(rightOrigIndex);
    if (_selectedRightOrigIndex == rightOrigIndex) {
      if (existingLeft != null) {
        _disconnectLeft(existingLeft);
      }
      setState(() => _selectedRightOrigIndex = null);
      return;
    }
    if (_selectedRightOrigIndex == null && existingLeft != null) {
      _disconnectLeft(existingLeft);
      return;
    }
    setState(() => _selectedRightOrigIndex = rightOrigIndex);
  }

  void _onDragStart(bool fromLeft, int index, Offset globalPos) {
    if (widget.isChecked) return;
    final stackBox =
        _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (stackBox == null) return;
    _measureAnchors();
    setState(() {
      _isDragging = true;
      _dragFromLeft = fromLeft;
      _dragSourceIndex = index;
      _dragPointerLocal = stackBox.globalToLocal(globalPos);
      _selectedLeftIndex = fromLeft ? index : null;
      _selectedRightOrigIndex = fromLeft ? null : index;
    });
  }

  void _onDragUpdate(Offset globalPos) {
    if (!_isDragging || widget.isChecked) return;
    final stackBox =
        _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (stackBox == null) return;
    setState(() {
      _dragPointerLocal = stackBox.globalToLocal(globalPos);
    });
  }

  void _onDragEnd() {
    if (!_isDragging) return;
    final pointer = _dragPointerLocal;
    final sourceIdx = _dragSourceIndex;
    if (pointer != null && sourceIdx != null && !widget.isChecked) {
      if (_dragFromLeft) {
        for (final entry in _rightRects.entries) {
          if (entry.value.inflate(14).contains(pointer)) {
            _connectPair(sourceIdx, entry.key);
            break;
          }
        }
      } else {
        for (final entry in _leftRects.entries) {
          if (entry.value.inflate(14).contains(pointer)) {
            _connectPair(entry.key, sourceIdx);
            break;
          }
        }
      }
    }
    setState(() {
      _isDragging = false;
      _dragSourceIndex = null;
      _dragPointerLocal = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    final dragStartOffset = _isDragging && _dragSourceIndex != null
        ? (_dragFromLeft
            ? _leftAnchors[_dragSourceIndex!]
            : _rightAnchors[_dragSourceIndex!])
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.instructionText != null &&
            widget.instructionText!.trim().isNotEmpty) ...[
          Text(
            widget.instructionText!,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
        ],
        Stack(
          key: _stackKey,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < widget.pairs.length; i++) ...[
                        if (i > 0) const SizedBox(height: 12),
                        _buildLeftCard(context, i),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 34),
                Expanded(
                  flex: 13,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var pos = 0;
                          pos < _shuffledRightIndices.length;
                          pos++) ...[
                        if (pos > 0) const SizedBox(height: 12),
                        _buildRightCard(
                          context,
                          pos,
                          _shuffledRightIndices[pos],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _MatchingLinesPainter(
                    pairs: widget.pairs,
                    connections: widget.connections,
                    leftAnchors: _leftAnchors,
                    rightAnchors: _rightAnchors,
                    isChecked: widget.isChecked,
                    primaryColor: theme.colorScheme.primary,
                    successColor: colors.success,
                    errorColor: theme.colorScheme.error,
                    dragStart: dragStartOffset,
                    dragEnd: _dragPointerLocal,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLeftCard(BuildContext context, int leftIndex) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final connectedRight = widget.connections[leftIndex];
    final isConnected = connectedRight != null;
    final isSelected = _selectedLeftIndex == leftIndex;

    Color bg = theme.colorScheme.surface;
    Color border = colors.cardBorder;
    double borderWidth = 1.0;

    if (widget.isChecked) {
      final correct =
          isConnected && _isPairCorrect(leftIndex, connectedRight);
      final accent = correct ? colors.success : theme.colorScheme.error;
      bg = accent.withValues(alpha: 0.14);
      border = accent;
      borderWidth = 1.8;
    } else if (isSelected) {
      bg = theme.colorScheme.primary.withValues(alpha: 0.16);
      border = theme.colorScheme.primary;
      borderWidth = 2.0;
    } else if (isConnected) {
      bg = theme.colorScheme.primary.withValues(alpha: 0.10);
      border = theme.colorScheme.primary.withValues(alpha: 0.85);
      borderWidth = 1.6;
    }

    return GestureDetector(
      key: _leftKeys[leftIndex],
      onPanStart: widget.isChecked
          ? null
          : (d) => _onDragStart(true, leftIndex, d.globalPosition),
      onPanUpdate: widget.isChecked ? null : (d) => _onDragUpdate(d.globalPosition),
      onPanEnd: widget.isChecked ? null : (_) => _onDragEnd(),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: widget.isChecked ? null : () => _handleLeftTap(leftIndex),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(minHeight: 62),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border, width: borderWidth),
            ),
            alignment: Alignment.centerLeft,
            child: Text(
              widget.pairs[leftIndex].left,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRightCard(
    BuildContext context,
    int position,
    int rightOrigIndex,
  ) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final connectedLeft = _connectedLeftForRight(rightOrigIndex);
    final isConnected = connectedLeft != null;
    final isSelected = _selectedRightOrigIndex == rightOrigIndex;

    Color bg = theme.colorScheme.surface;
    Color border = colors.cardBorder;
    double borderWidth = 1.0;

    if (widget.isChecked) {
      final correct =
          isConnected && _isPairCorrect(connectedLeft, rightOrigIndex);
      final accent = correct ? colors.success : theme.colorScheme.error;
      bg = accent.withValues(alpha: 0.14);
      border = accent;
      borderWidth = 1.8;
    } else if (isSelected) {
      bg = theme.colorScheme.primary.withValues(alpha: 0.16);
      border = theme.colorScheme.primary;
      borderWidth = 2.0;
    } else if (isConnected) {
      bg = theme.colorScheme.primary.withValues(alpha: 0.10);
      border = theme.colorScheme.primary.withValues(alpha: 0.85);
      borderWidth = 1.6;
    }

    return GestureDetector(
      key: _rightKeys[position],
      onPanStart: widget.isChecked
          ? null
          : (d) => _onDragStart(false, rightOrigIndex, d.globalPosition),
      onPanUpdate: widget.isChecked ? null : (d) => _onDragUpdate(d.globalPosition),
      onPanEnd: widget.isChecked ? null : (_) => _onDragEnd(),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap:
              widget.isChecked ? null : () => _handleRightTap(rightOrigIndex),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(minHeight: 62),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border, width: borderWidth),
            ),
            alignment: Alignment.centerLeft,
            child: Text(
              widget.pairs[rightOrigIndex].right,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MatchingLinesPainter extends CustomPainter {
  const _MatchingLinesPainter({
    required this.pairs,
    required this.connections,
    required this.leftAnchors,
    required this.rightAnchors,
    required this.isChecked,
    required this.primaryColor,
    required this.successColor,
    required this.errorColor,
    this.dragStart,
    this.dragEnd,
  });

  final List<MatchingPairData> pairs;
  final Map<int, int> connections;
  final Map<int, Offset> leftAnchors;
  final Map<int, Offset> rightAnchors;
  final bool isChecked;
  final Color primaryColor;
  final Color successColor;
  final Color errorColor;
  final Offset? dragStart;
  final Offset? dragEnd;

  @override
  void paint(Canvas canvas, Size size) {
    for (final entry in connections.entries) {
      final start = leftAnchors[entry.key];
      final end = rightAnchors[entry.value];
      if (start == null || end == null) continue;

      final Color lineColor;
      if (isChecked) {
        final correct = entry.key >= 0 &&
            entry.key < pairs.length &&
            entry.value >= 0 &&
            entry.value < pairs.length &&
            pairs[entry.key].right.trim() == pairs[entry.value].right.trim();
        lineColor = correct ? successColor : errorColor;
      } else {
        lineColor = primaryColor;
      }

      _drawBezierConnection(
        canvas,
        start,
        end,
        lineColor,
        strokeWidth: 2.6,
        drawEndpoints: true,
      );
    }

    if (dragStart != null && dragEnd != null && !isChecked) {
      _drawBezierConnection(
        canvas,
        dragStart!,
        dragEnd!,
        primaryColor.withValues(alpha: 0.72),
        strokeWidth: 2.4,
        drawEndpoints: true,
      );
    }
  }

  void _drawBezierConnection(
    Canvas canvas,
    Offset start,
    Offset end,
    Color color, {
    required double strokeWidth,
    required bool drawEndpoints,
  }) {
    final dx = (end.dx - start.dx).abs() * 0.55;
    final controlOffset = math.max(18.0, dx);
    final c1 = Offset(
      start.dx + (end.dx >= start.dx ? controlOffset : -controlOffset),
      start.dy,
    );
    final c2 = Offset(
      end.dx - (end.dx >= start.dx ? controlOffset : -controlOffset),
      end.dy,
    );

    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);

    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 4.0
      ..strokeCap = StrokeCap.round;

    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, linePaint);

    if (drawEndpoints) {
      final dotPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;
      canvas.drawCircle(start, 4.5, dotPaint);
      canvas.drawCircle(end, 4.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MatchingLinesPainter oldDelegate) {
    return oldDelegate.connections != connections ||
        oldDelegate.leftAnchors != leftAnchors ||
        oldDelegate.rightAnchors != rightAnchors ||
        oldDelegate.isChecked != isChecked ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.successColor != successColor ||
        oldDelegate.errorColor != errorColor ||
        oldDelegate.dragStart != dragStart ||
        oldDelegate.dragEnd != dragEnd;
  }
}
