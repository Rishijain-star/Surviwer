import 'package:flutter_test/flutter_test.dart';
import 'package:surviwer/features/draft_survey/domain/services/draft_survey_calculator.dart';

void main() {
  final table = [
    for (var index = 0; index <= 40; index++)
      HydrostaticPoint(
        draft: 8 + (index * 0.05),
        displacement: 70_000 + ((8 + (index * 0.05) - 9) * 1_000),
        lcf: 10 + (8 + (index * 0.05)),
        tpc: 20 + ((8 + (index * 0.05)) * 0.5),
        mctc: 100 + ((8 + (index * 0.05)) * 2),
      ),
  ];

  const profile = ShipHydrostaticProfile(
    lbp: 200,
    lbm: 180,
    lightShip: 10_000,
    forwardMarkDistance: 18,
    midMarkDistance: 9,
    aftMarkDistance: -3.6,
  );

  const readings = DraftSurveyReadings(
    forwardPort: 9.40,
    forwardStarboard: 9.42,
    midPort: 9.48,
    midStarboard: 9.50,
    aftPort: 9.55,
    aftStarboard: 9.58,
  );

  test('uses all six readings and produces deterministic corrected drafts', () {
    final result = DraftSurveyCalculator.calculate(
      readings: readings,
      profile: profile,
      hydrostaticTable: table,
      deductables: const [100, 50, 25],
      density: 1.025,
    );

    expect(result.meanForward, 9.41);
    expect(result.meanMid, 9.49);
    expect(result.meanAft, 9.565);
    expect(result.apparentTrim, 0.155);
    expect(result.quarterMeanDraft, 9.497);
    expect(result.realTrim, 0.136);
    expect(result.hogSag, '0.4 cm Sag');
    expect(result.totalDeductables, 175);
    expect(result.netDisplacement, 70_354.654);
  });

  test('interpolates MCTC at both offset bounds', () {
    final result = DraftSurveyCalculator.calculate(
      readings: readings,
      profile: profile,
      hydrostaticTable: table,
      deductables: const [],
    );

    expect(result.mctcPlus50, closeTo(119.993, 0.001));
    expect(result.mctcMinus50, closeTo(117.993, 0.001));
    expect(result.mctcPlus50, isNot(result.mctcMinus50));
  });

  test('applies dock-water density to trim-corrected displacement', () {
    final result = DraftSurveyCalculator.calculate(
      readings: readings,
      profile: profile,
      hydrostaticTable: table,
      deductables: const [],
      density: 1.0185,
    );

    expect(result.densityCorrection, -447.261);
    expect(result.finalDisplacement, 70_082.393);
  });

  test('rejects a hydrostatic table that cannot cover the reading', () {
    expect(
      () => DraftSurveyCalculator.calculate(
        readings: readings,
        profile: profile,
        hydrostaticTable: table.take(2).toList(),
        deductables: const [],
      ),
      throwsStateError,
    );
  });
}
