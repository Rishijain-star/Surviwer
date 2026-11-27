import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:surviwer/app/app.dart';

void main() {
  testWidgets('foundation app renders without Firebase configuration', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: VesselDraftSurveyApp()));
    await tester.pumpAndSettle();

    expect(find.text('Vessel Draft\nSurvey'), findsOneWidget);
    expect(find.text('Vessel Draft\nSurvey'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Work Offline'), findsOneWidget);
  });
}
