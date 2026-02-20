import 'package:flutter_test/flutter_test.dart';
import 'package:shared_notes/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SharedNotesApp());
  });
}
