import 'package:flutter/material.dart';

/// Shows a dialog and disposes [controllers] only after the dialog route is
/// fully removed (after its exit animation), avoiding
/// "TextEditingController was used after being disposed".
Future<T?> showDialogWithControllers<T>({
  required BuildContext context,
  required List<ChangeNotifier> controllers,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (dialogCtx) => _DisposeOnUnmount(
      controllers: controllers,
      child: Builder(builder: builder),
    ),
  );
}

class _DisposeOnUnmount extends StatefulWidget {
  const _DisposeOnUnmount({
    required this.controllers,
    required this.child,
  });

  final List<ChangeNotifier> controllers;
  final Widget child;

  @override
  State<_DisposeOnUnmount> createState() => _DisposeOnUnmountState();
}

class _DisposeOnUnmountState extends State<_DisposeOnUnmount> {
  @override
  void dispose() {
    for (final c in widget.controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
