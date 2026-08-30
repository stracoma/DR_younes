import 'package:flutter_test/flutter_test.dart';

import 'package:dr_younes/main.dart';

void main() {
  testWidgets('Dr Younes home screen shows 7 tools', (WidgetTester tester) async {
    await tester.pumpWidget(const DrYounesApp());

    expect(find.text('Dr Younes'), findsOneWidget);
    expect(find.text('Choisissez un outil clinique'), findsOneWidget);

    expect(find.text('Anémie'), findsOneWidget);
    expect(find.text('Thyroïde'), findsOneWidget);
    expect(find.text('Grossesse'), findsOneWidget);
    expect(find.text('Hépatite B'), findsOneWidget);
    expect(find.text('Diabeto'), findsOneWidget);
    expect(find.text('Risque Cardiovasculaire'), findsOneWidget);
    expect(find.text('Croissance Pédiatrique'), findsOneWidget);
  });
}
