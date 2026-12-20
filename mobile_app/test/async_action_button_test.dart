import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surviwer/core/widgets/async_action_button.dart';

void main() {
  for (final kind in ['filled', 'outlined', 'text', 'icon']) {
    testWidgets(
      '$kind keeps progress inside the button until completion and rejects repeat taps',
      (tester) async {
        final response = Completer<void>();
        var calls = 0;
        Future<void> action() {
          calls++;
          return response.future;
        }

        final Widget button = switch (kind) {
          'filled' => AsyncFilledButton(
            onPressed: action,
            child: const Text('Save'),
          ),
          'outlined' => AsyncOutlinedButton.icon(
            onPressed: action,
            icon: const Icon(Icons.save),
            label: const Text('Save'),
          ),
          'text' => AsyncTextButton(
            onPressed: action,
            child: const Text('Save'),
          ),
          _ => AsyncIconButton(
            onPressed: action,
            icon: const Icon(Icons.refresh),
            tooltip: 'Save',
          ),
        };
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: Center(child: button)),
          ),
        );
        final target = kind == 'icon'
            ? find.byTooltip('Save')
            : find.text('Save');
        final size = tester.getSize(target);
        await tester.tap(target);
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(calls, 1);
        await tester.tap(target);
        await tester.pump();
        expect(calls, 1);
        expect(tester.getSize(target), size);
        response.complete();
        await tester.pumpAndSettle();
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'failed request restores the action and shows retryable feedback',
    (tester) async {
      final response = Completer<void>();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AsyncFilledButton(
              onPressed: () => response.future,
              child: const Text('Save'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Save'));
      await tester.pump();
      response.completeError(StateError('Network unavailable'));
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull,
      );
      expect(
        find.textContaining('Could not complete this action'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('completing after navigation does not access disposed state', (
    tester,
  ) async {
    final response = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AsyncFilledButton(
            onPressed: () => response.future,
            child: const Text('Save'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    response.complete();
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
