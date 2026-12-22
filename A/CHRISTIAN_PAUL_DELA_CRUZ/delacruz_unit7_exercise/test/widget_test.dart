import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unit6_org_fair/data/orgs.dart';
import 'package:unit6_org_fair/main.dart';

void main() {
  testWidgets('Org fair app loads the organization list', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MyApp(repository: OrgRepository(delay: Duration.zero)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Computer Science Circle'), findsOneWidget);
    expect(find.text('Loading organizations...'), findsNothing);
  });
}
