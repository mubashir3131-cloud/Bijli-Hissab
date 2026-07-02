// test/logic/calculation_engine_test.dart
// Unit tests for the Bijli Hisab calculation engine

import 'package:flutter_test/flutter_test.dart';
import 'package:bijli_hisab/logic/calculation_engine.dart';
import 'package:bijli_hisab/models/tariff_slab_model.dart';

void main() {
  // ─── Helpers ───────────────────────────────────────────────────────────────
  List<TariffSlab> nonProtectedSlabs() => [
        const TariffSlab(minUnits: 1, maxUnits: 100, ratePerUnit: 22.44),
        const TariffSlab(minUnits: 101, maxUnits: 200, ratePerUnit: 28.91),
        const TariffSlab(minUnits: 201, maxUnits: 300, ratePerUnit: 33.10),
        const TariffSlab(minUnits: 301, maxUnits: 400, ratePerUnit: 36.46),
        const TariffSlab(minUnits: 401, maxUnits: 500, ratePerUnit: 38.95),
        const TariffSlab(minUnits: 501, maxUnits: 600, ratePerUnit: 40.22),
        const TariffSlab(minUnits: 601, maxUnits: 700, ratePerUnit: 41.85),
        const TariffSlab(minUnits: 701, maxUnits: 999999, ratePerUnit: 47.20),
      ];

  List<TariffSlab> protectedSlabs() => [
        const TariffSlab(minUnits: 1, maxUnits: 100, ratePerUnit: 10.54),
        const TariffSlab(minUnits: 101, maxUnits: 200, ratePerUnit: 13.01),
      ];

  List<TariffSlab> lifelineSlabs() => [
        const TariffSlab(minUnits: 1, maxUnits: 50, ratePerUnit: 3.95),
        const TariffSlab(minUnits: 51, maxUnits: 100, ratePerUnit: 7.74),
      ];

  // ─── 5.4 Progressive Slab Calculation ─────────────────────────────────────
  group('calculateBill — progressive slab math', () {
    test('280 units non-protected splits across 3 slabs correctly', () {
      final result = calculateBill(
        unitsConsumed: 280,
        tariffCategory: 'non_protected',
        slabs: nonProtectedSlabs(),
        fixedCharge: 500,
        gstPercent: 0, // exclude GST for cleaner math verification
      );

      expect(result.slabItems.length, 3);

      // Slab 1: 100 units × 22.44
      expect(result.slabItems[0].unitsInSlab, closeTo(100, 0.01));
      expect(result.slabItems[0].slabTotal, closeTo(2244.0, 0.1));

      // Slab 2: 100 units × 28.91
      expect(result.slabItems[1].unitsInSlab, closeTo(100, 0.01));
      expect(result.slabItems[1].slabTotal, closeTo(2891.0, 0.1));

      // Slab 3: 80 units × 33.10
      expect(result.slabItems[2].unitsInSlab, closeTo(80, 0.01));
      expect(result.slabItems[2].slabTotal, closeTo(2648.0, 0.1));

      // Energy charge = 2244 + 2891 + 2648 = 7783
      expect(result.energyCharge, closeTo(7783.0, 0.5));

      // Total = energyCharge + fixedCharge (no GST)
      expect(result.totalEstimatedBill, closeTo(8283.0, 0.5));
    });


    test('slab-level fixed charge overrides category fixed charge', () {
      final result = calculateBill(
        unitsConsumed: 280,
        tariffCategory: 'non_protected',
        slabs: const [
          TariffSlab(minUnits: 1, maxUnits: 100, ratePerUnit: 22.44, fixedCharge: 275),
          TariffSlab(minUnits: 101, maxUnits: 200, ratePerUnit: 28.91, fixedCharge: 300),
          TariffSlab(minUnits: 201, maxUnits: 300, ratePerUnit: 33.10, fixedCharge: 350),
        ],
        fixedCharge: 999,
        gstPercent: 0,
      );

      expect(result.fixedCharge, closeTo(350, 0.01));
      expect(result.totalEstimatedBill, closeTo(7783 + 350, 0.5));
    });

    test('100 units protected uses only slab 1', () {
      final result = calculateBill(
        unitsConsumed: 100,
        tariffCategory: 'protected',
        slabs: protectedSlabs(),
        fixedCharge: 200,
        gstPercent: 0,
      );

      expect(result.slabItems.length, 1);
      expect(result.slabItems[0].unitsInSlab, closeTo(100, 0.01));
      expect(result.energyCharge, closeTo(1054.0, 0.1));
    });

    test('162 units protected spans 2 slabs', () {
      final result = calculateBill(
        unitsConsumed: 162,
        tariffCategory: 'protected',
        slabs: protectedSlabs(),
        fixedCharge: 200,
        gstPercent: 0,
      );

      expect(result.slabItems.length, 2);
      // First 100 units × 10.54 = 1054
      expect(result.slabItems[0].slabTotal, closeTo(1054.0, 0.1));
      // Next 62 units × 13.01 = 806.62
      expect(result.slabItems[1].unitsInSlab, closeTo(62, 0.01));
      expect(result.slabItems[1].slabTotal, closeTo(806.62, 0.5));
    });

    test('0 units returns fixed charge and GST correctly', () {
      final result = calculateBill(
        unitsConsumed: 0,
        tariffCategory: 'protected',
        slabs: protectedSlabs(),
        fixedCharge: 200,
        gstPercent: 18,
      );
      expect(result.energyCharge, 0);
      expect(result.gstAmount, closeTo(36.0, 0.1));
      expect(result.totalEstimatedBill, closeTo(236.0, 0.1));
    });

    test('GST is applied to taxable amount including fixed charge', () {
      final result = calculateBill(
        unitsConsumed: 100,
        tariffCategory: 'protected',
        slabs: protectedSlabs(),
        fixedCharge: 200,
        gstPercent: 18,
      );
      // Energy = 1054, taxable = 1054 + 200 = 1254, GST = 1254 × 18% = 225.72
      expect(result.gstAmount, closeTo(225.72, 0.5));
      expect(result.totalEstimatedBill, closeTo(1054 + 200 + 225.72, 0.5));
    });

    test('FPA and QTA are added to total', () {
      final result = calculateBill(
        unitsConsumed: 100,
        tariffCategory: 'protected',
        slabs: protectedSlabs(),
        fixedCharge: 200,
        fpaAmount: 150,
        qtaAmount: 50,
        gstPercent: 0,
      );
      expect(result.totalEstimatedBill, closeTo(1054 + 200 + 150 + 50, 0.5));
    });

    test('Lifeline 75 units spans 2 slabs', () {
      final result = calculateBill(
        unitsConsumed: 75,
        tariffCategory: 'lifeline',
        slabs: lifelineSlabs(),
        fixedCharge: 0,
        gstPercent: 0,
      );
      // First 50 × 3.95 = 197.5
      // Next 25 × 7.74 = 193.5
      expect(result.energyCharge, closeTo(391.0, 0.5));
    });
  });

  // ─── 5.2 Remaining Units ──────────────────────────────────────────────────
  group('calculateRemainingForTier', () {
    test('Protected consumer with 162 units has 38 remaining', () {
      final result = calculateRemainingForTier(
        unitsUsedSoFar: 162,
        tariffCategory: 'protected',
      );
      expect(result.remainingForCurrentTier, closeTo(38, 0.01));
      expect(result.currentTierLabel, 'Protected');
      expect(result.nextTierLabel, 'Non-Protected');
      expect(result.hasExceededProtection, false);
    });

    test('Lifeline consumer with 84 units has 16 remaining', () {
      final result = calculateRemainingForTier(
        unitsUsedSoFar: 84,
        tariffCategory: 'lifeline',
      );
      expect(result.remainingForCurrentTier, closeTo(16, 0.01));
      expect(result.currentTierLabel, 'Lifeline');
    });

    test('Protected consumer at 215 units has negative remaining', () {
      final result = calculateRemainingForTier(
        unitsUsedSoFar: 215,
        tariffCategory: 'protected',
      );
      expect(result.remainingForCurrentTier, closeTo(-15, 0.01));
    });

    test('Percent used is correctly computed for protected at 162/200', () {
      final result = calculateRemainingForTier(
        unitsUsedSoFar: 162,
        tariffCategory: 'protected',
      );
      expect(result.percentUsedInTier, closeTo(0.81, 0.01));
    });
  });

  // ─── 5.1 Reading Validation ───────────────────────────────────────────────
  group('validateReading', () {
    test('Current > previous → valid', () {
      expect(
        validateReading(
            currentReading: 12500, previousReading: 12338, daysSinceLast: 30),
        ReadingValidationResult.valid,
      );
    });

    test('Current < previous → rollover/replacement', () {
      expect(
        validateReading(
            currentReading: 100, previousReading: 12338, daysSinceLast: 30),
        ReadingValidationResult.rolloverOrReplacement,
      );
    });

    test('Current == previous → duplicate', () {
      expect(
        validateReading(
            currentReading: 12338, previousReading: 12338, daysSinceLast: 30),
        ReadingValidationResult.duplicate,
      );
    });

    test('First reading (no previous) → valid', () {
      expect(
        validateReading(
            currentReading: 12338, previousReading: null, daysSinceLast: 0),
        ReadingValidationResult.valid,
      );
    });
  });

  // ─── 5.5 Mid-Cycle Projection ─────────────────────────────────────────────
  group('calculateMidCycleProjection', () {
    test('Correct daily average and projection at day 15 of 30', () {
      final result = computeProjection(
        unitsUsedSoFar: 93,
        daysElapsed: 15,
        totalCycleDays: 30,
        tariffCategory: 'protected',
        slabs: protectedSlabs(),
      );
      // 15 days elapsed, 93 units → 6.2/day, 186 projected
      expect(result.dailyAverage, closeTo(6.2, 0.1));
      expect(result.projectedEndUnits, closeTo(186, 1));
      expect(result.willCrossTier, false); // 186 < 200
    });

    test('Flags tier crossing when projection exceeds 200 for protected', () {
      final result = computeProjection(
        unitsUsedSoFar: 140,
        daysElapsed: 15,
        totalCycleDays: 30,
        tariffCategory: 'protected',
        slabs: protectedSlabs(),
      );
      // 140/15 × 30 = 280 → crosses protected
      expect(result.willCrossTier, true);
    });
  });

  // ─── 5.6 Status Classification ────────────────────────────────────────────
  group('classifyStatus', () {
    test('Green when well under threshold', () {
      final status = classifyStatus(
        unitsUsedSoFar: 80,
        tariffCategory: 'protected',
        projectedEndUnits: 140,
      );
      expect(status, UsageStatus.green);
    });

    test('Orange when within 15% of threshold', () {
      final status = classifyStatus(
        unitsUsedSoFar: 175, // 87.5% of 200
        tariffCategory: 'protected',
        projectedEndUnits: 175,
      );
      expect(status, UsageStatus.orange);
    });

    test('Red when already exceeded', () {
      final status = classifyStatus(
        unitsUsedSoFar: 215,
        tariffCategory: 'protected',
        projectedEndUnits: 215,
      );
      expect(status, UsageStatus.red);
    });

    test('Orange when projected to exceed even if current is green', () {
      final status = classifyStatus(
        unitsUsedSoFar: 100,
        tariffCategory: 'protected',
        projectedEndUnits: 210, // will exceed 200
      );
      expect(status, UsageStatus.orange);
    });
  });
}
