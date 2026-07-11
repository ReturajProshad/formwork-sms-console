import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formwork_sms_console/main.dart';

void main() {
  testWidgets('App boots and shows SMS Console', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SmsConsoleApp()));
    await tester.pumpAndSettle();
    expect(find.text('SMS Console'), findsAtLeastNWidgets(1));
    expect(find.text('Send SMS'), findsOneWidget);
  });
}
