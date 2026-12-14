import 'package:flutter_test/flutter_test.dart';
import 'package:appakademik/main.dart';

void main() {
  testWidgets('Menampilkan halaman Mata Kuliah', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Mata Kuliah'), findsOneWidget);
  });
}
