import 'package:flutter_test/flutter_test.dart';
import 'package:vangtichai/main.dart';

void main() {
  testWidgets('VangtiChai basic functionality test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const VangtiChaiApp());

    // Verify that our amount starts at ৳ 0.
    expect(find.text('৳ 0'), findsOneWidget);

    // Tap '5', '0', '0'
    await tester.tap(find.text('5'));
    await tester.pump();
    await tester.tap(find.text('0'));
    await tester.pump();
    await tester.tap(find.text('0'));
    await tester.pump();

    // Verify amount is 500
    expect(find.text('৳ 500'), findsOneWidget);

    // Verify breakdown: 500 denomination should have '1'
    // The breakdown table has denomination labels and counts.
    // In _DenomColumn: Text('$d:') and Text('$count')
    expect(find.text('500:'), findsOneWidget);
    expect(find.text('1'), findsOneWidget); // 500 count

    // Tap backspace
    await tester.tap(find.text('⌫'));
    await tester.pump();
    expect(find.text('৳ 50'), findsOneWidget);

    // Tap CLEAR
    await tester.tap(find.text('CLEAR'));
    await tester.pump();
    expect(find.text('৳ 0'), findsOneWidget);
  });
}
