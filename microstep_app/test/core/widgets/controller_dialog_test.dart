import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:microstep_app/core/widgets/controller_dialog.dart';

void main() {
  testWidgets(
    'showDialogWithControllers disposes controller only after exit animation',
    (tester) async {
      late TextEditingController ctrl;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    ctrl = TextEditingController();
                    showDialogWithControllers<void>(
                      context: context,
                      controllers: [ctrl],
                      builder: (dialogCtx) => AlertDialog(
                        content: TextField(controller: ctrl),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(dialogCtx).pop(),
                            child: const Text('Cancel'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'Hello');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(TextField), findsNothing);
      expect(() => ctrl.addListener(() {}), throwsFlutterError);
    },
  );
}
