import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gestion_commerciale_mobile/core/widgets/section_card.dart';

void main() {
  testWidgets('section card renders title and content', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SectionCard(
            title: 'Titre',
            child: Text('Contenu'),
          ),
        ),
      ),
    );

    expect(find.text('Titre'), findsOneWidget);
    expect(find.text('Contenu'), findsOneWidget);
  });
}
