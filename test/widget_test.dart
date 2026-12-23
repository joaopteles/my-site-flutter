import 'package:flutter_test/flutter_test.dart';
import 'package:my_site_flutter/app.dart';

void main() {
  testWidgets('mostra nome e cargo no hero', (WidgetTester tester) async {
    await tester.pumpWidget(const MySiteApp());
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('João'), findsWidgets);
    expect(find.textContaining('Mobile Engineering Lead'), findsWidgets);
  });
}
