import 'package:flutter_test/flutter_test.dart';
import 'package:pulse_chat/features/chat/data/chat_repository.dart';
import 'package:pulse_chat/main.dart';

void main() {
  testWidgets('room summary and group information', (tester) async {
    await tester.pumpWidget(PulseApp(repository: DemoChatRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Design studio'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Conversation summary'));
    await tester.pumpAndSettle();
    expect(find.text('Recent message excerpts'), findsOneWidget);
    expect(find.textContaining('Morning!'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Group info'));
    await tester.pumpAndSettle();
    expect(find.text('Recent participants (3)'), findsOneWidget);
  });
}
