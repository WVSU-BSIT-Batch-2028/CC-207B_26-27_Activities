import 'package:flutter_test/flutter_test.dart';
import 'package:alejandro_unit5_exercise/main.dart';

void main() {
  testWidgets('Profile screen shows personal information and navigation', (tester) async {
    await tester.pumpWidget(const ProfileApp());
    await tester.pumpAndSettle();
    expect(find.text('Personal Information'), findsOneWidget);
    expect(find.text('My Biography'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('My Pet'), findsOneWidget);
  });
}
