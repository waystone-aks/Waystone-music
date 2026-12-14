import 'package:flutter_test/flutter_test.dart';
import 'package:waystone_music/main.dart';

void main() {
  testWidgets('home screen renders', (tester) async {
    await tester.pumpWidget(const WaystoneMusicApp());
    expect(find.text('Good music,'), findsOneWidget);
    expect(find.text('good mood.'), findsOneWidget);
    expect(find.text('Add music'), findsOneWidget);
  });
}
