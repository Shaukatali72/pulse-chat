import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pulse_chat/features/chat/data/chat_repository.dart';
import 'package:pulse_chat/main.dart';

void main() {
  testWidgets('open room and send message', (tester) async {
    await tester.pumpWidget(PulseApp(repository: DemoChatRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Design studio'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('message')), 'Hello team');
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    expect(find.text('Hello team'), findsOneWidget);
  });
}
