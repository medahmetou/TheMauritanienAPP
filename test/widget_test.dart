import 'package:flutter_test/flutter_test.dart';

import 'package:the_mouritanien_app/main.dart';

void main() {
  testWidgets('App loads', (WidgetTester tester) async {
    await tester.pumpWidget(const MouritanienApp());
    await tester.pumpAndSettle();
    expect(find.text('الموريتاني'), findsOneWidget);
  });
}
