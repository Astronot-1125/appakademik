import 'package:flutter_test/flutter_test.dart';
import 'package:appakademik/main.dart';

void main() {
  testWidgets('Menampilkan halaman HomeScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('PRAKTIKUM MOBILE SEMESTER 7/8'), findsOneWidget);
  });
}
