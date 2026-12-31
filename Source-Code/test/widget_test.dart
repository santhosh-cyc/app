import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:grandparentbox/app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('GrandparentBox shows the story-focused navigation', (
    tester,
  ) async {
    await tester.pumpWidget(const GrandparentBoxApp());
    await tester.pumpAndSettle();

    expect(find.text('grandparentbox'), findsOneWidget);
    expect(find.bySemanticsLabel('GrandparentBox family logo'), findsOneWidget);
    expect(find.text('Stories'), findsOneWidget);
    expect(find.text('Add memory'), findsOneWidget);
    expect(find.text('Family'), findsOneWidget);
    expect(
      find.text('The stories we carry\nmake us who we are.'),
      findsOneWidget,
    );
  });

  testWidgets('A written memory can be saved to the story box', (tester) async {
    await tester.pumpWidget(const GrandparentBoxApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add memory'));
    await tester.pumpAndSettle();
    expect(find.text('Save a memory'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'The old apple tree',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Grandpa built a swing for us every summer.',
    );
    await tester.scrollUntilVisible(
      find.text('Tuck this memory away'),
      400,
      scrollable: find
          .descendant(
            of: find.byType(CreateMemoryTab),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Tuck this memory away'));
    await tester.pumpAndSettle();

    expect(find.text('The old apple tree'), findsOneWidget);
    expect(find.text('4 memories'), findsOneWidget);
  });

  testWidgets('The daily prompt opens a prefilled memory draft', (
    tester,
  ) async {
    await tester.pumpWidget(const GrandparentBoxApp());
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('What was your favorite family tradition?'),
      350,
      scrollable: find
          .descendant(
            of: find.byType(HomeTab),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('What was your favorite family tradition?'));
    await tester.pumpAndSettle();

    expect(find.text('Save a memory'), findsOneWidget);
    final storyField = tester.widget<TextFormField>(
      find.byType(TextFormField).at(1),
    );
    expect(
      storyField.controller!.text,
      startsWith('What was your favorite family tradition?'),
    );
  });
}
