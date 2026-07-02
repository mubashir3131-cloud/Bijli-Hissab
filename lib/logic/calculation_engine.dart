// lib/logic/calculation_engine.dart
// Pure Dart, zero UI/Flutter dependencies.
// All billing math lives here.

import '../models/tariff_slab_model.dart';

// ─── Return types ─────────────────────────────────────────────────────────────

enum UsageStatus { green, orange, red }

/// One line item in the slab-by-slab energy charge breakdown
class SlabLineItem {
  final int slabMin;
  final int slabMax;
  final double unitsInSlab;
  final double ratePerUnit;
  final double slabTotal;

  const SlabLineItem({
    required this.slabMin,
    required this.slabMax,
    required this.unitsInSlab,
    required this.ratePerUnit,
    required this.slabTotal,
  });

  Map<String, dynamic> toMap() {
    return {
      'slabMin': slabMin,
      'slabMax': slabMax,
      'unitsInSlab': unitsInSlab,
      'ratePerUnit': ratePerUnit,
      'slabTotal': slabTotal,
    };
  }
}

/// Full bill calculation result
class BillResult {
  final double energyCharge;
  final double fixedCharge;
  final double fpaAmount;
  final double qtaAmount;
  final double gstAmount;
  final double totalEstimatedBill;
  final List<SlabLineItem> slabItems;

  const BillResult({
    required this.energyCharge,
    required this.fixedCharge,
    required this.fpaAmount,
    required this.qtaAmount,
    required this.gstAmount,
    required this.totalEstimatedBill,
    required this.slabItems,
  });
}

/// How many units remain before the next tier
class RemainingInfo {
  final double remainingForCurrentTier;
  final double percentUsedInTier;
  final String currentTierLabel;
  final String nextTierLabel;

  const RemainingInfo({
    required this.remainingForCurrentTier,
    required this.percentUsedInTier,
    required this.currentTierLabel,
    required this.nextTierLabel,
  });

  bool get hasExceededProtection =>
      currentTierLabel.toLowerCase() == 'protected' &&
      remainingForCurrentTier <= 0;
}

/// Projection data based on daily average consumption
class ProjectionInfo {
  final double dailyAverage;
  final double projectedEndUnits;
  final bool willCrossTier;
  final BillResult? projectedBill;

  const ProjectionInfo({
    required this.dailyAverage,
    required this.projectedEndUnits,
    required this.willCrossTier,
    this.projectedBill,
  });
}

/// Full dashboard state — everything needed to render the home screen hero
class DashboardState {
  final double unitsUsedSoFar;
  final UsageStatus status;
  final RemainingInfo remaining;
  final BillResult liveCostSoFar;
  final ProjectionInfo projection;
  final int daysRemaining;
  final int totalCycleDays;
  final double percentOfCycleElapsed;

  const DashboardState({
    required this.unitsUsedSoFar,
    required this.status,
    required this.remaining,
    required this.liveCostSoFar,
    required this.projection,
    required this.daysRemaining,
    required this.totalCycleDays,
    required this.percentOfCycleElapsed,
  });
}

/// Reading validation result
enum ReadingValidationResult {
  valid,
  rolloverOrReplacement, // new reading < previous (meter replaced or 9999 rollover)
  impossiblyHigh, // >300 units/day
  duplicate, // already entered for this date
}

// ─── Core functions ───────────────────────────────────────────────────────────

/// Calculate the bill for a given number of units consumed.
/// Uses progressive/marginal billing — each slab gets its own rate.
BillResult calculateBill({
  required double unitsConsumed,
  required String tariffCategory,
  required List<TariffSlab> slabs,
  double fixedCharge = 0,
  double fpaAmount = 0,
  double qtaAmount = 0,
  double gstPercent = 18.0,
}) {
  final items = <SlabLineItem>[];
  double energyCharge = 0;
  double remaining = unitsConsumed;

  for (final slab in slabs) {
    if (remaining <= 0) break;
    final slabCapacity = (slab.maxUnits - slab.minUnits + 1).toDouble();
    final unitsInThisSlab = remaining.clamp(0.0, slabCapacity);
    final slabTotal = unitsInThisSlab * slab.ratePerUnit;

    items.add(SlabLineItem(
      slabMin: slab.minUnits,
      slabMax: slab.maxUnits,
      unitsInSlab: unitsInThisSlab,
      ratePerUnit: slab.ratePerUnit,
      slabTotal: slabTotal,
    ));

    energyCharge += slabTotal;
    remaining -= unitsInThisSlab;
  }

  final appliedFixedCharge = _resolveFixedCharge(
    unitsConsumed: unitsConsumed,
    slabs: slabs,
    fallbackFixedCharge: fixedCharge,
  );

  // GST tax-base assumption, verified for V1 against public Power Division FAQ
  // language that GST applies to the electricity bill and that FCA/FPA is
  // recovered through the bill, plus current DISCO bill explainers that show GST
  // being applied over energy cost + adjustment lines. Keep this centralized: if
  // a real DISCO bill sample proves FPA/FCA or QTA is taxed separately for a
  // category/month, this is the single formula to adjust.
  final taxableAmount =
      energyCharge + appliedFixedCharge + fpaAmount + qtaAmount;
  final gstAmount = taxableAmount * (gstPercent / 100);
  final total = taxableAmount + gstAmount;

  return BillResult(
    energyCharge: energyCharge,
    fixedCharge: appliedFixedCharge,
    fpaAmount: fpaAmount,
    qtaAmount: qtaAmount,
    gstAmount: gstAmount,
    totalEstimatedBill: total,
    slabItems: items,
  );
}


/// Resolve the monthly fixed charge. CY-2026 residential tariffs can define
/// different fixed charges per slab, while older configs still use one category
/// level fixedCharge. Slab-level values win when present.
double _resolveFixedCharge({
  required double unitsConsumed,
  required List<TariffSlab> slabs,
  required double fallbackFixedCharge,
}) {
  final matchingSlabs = slabs.where((slab) {
    if (unitsConsumed <= 0) return slab.minUnits <= 1;
    return unitsConsumed >= slab.minUnits && unitsConsumed <= slab.maxUnits;
  });

  if (matchingSlabs.isNotEmpty) {
    return matchingSlabs.first.fixedCharge ?? fallbackFixedCharge;
  }

  final openEndedSlabs = slabs.where((slab) => slab.maxUnits >= 999999);
  if (openEndedSlabs.isNotEmpty) {
    return openEndedSlabs.first.fixedCharge ?? fallbackFixedCharge;
  }

  return fallbackFixedCharge;
}

/// How many units remain before reaching the next tier boundary.
RemainingInfo calculateRemainingForTier({
  required double unitsUsedSoFar,
  required String tariffCategory,
}) {
  switch (tariffCategory.toLowerCase()) {
    case 'lifeline':
      const tierLimit = 100.0;
      final remaining = tierLimit - unitsUsedSoFar;
      return RemainingInfo(
        remainingForCurrentTier: remaining,
        percentUsedInTier: (unitsUsedSoFar / tierLimit).clamp(0.0, 1.0),
        currentTierLabel: 'Lifeline',
        nextTierLabel: 'Protected',
      );

    case 'protected':
      const tierLimit = 200.0;
      final remaining = tierLimit - unitsUsedSoFar;
      return RemainingInfo(
        remainingForCurrentTier: remaining,
        percentUsedInTier: (unitsUsedSoFar / tierLimit).clamp(0.0, 1.0),
        currentTierLabel: 'Protected',
        nextTierLabel: 'Non-Protected',
      );

    default: // non_protected — show distance from next slab boundary
      // Find the nearest 100-unit boundary above current usage
      final nextBoundary = ((unitsUsedSoFar / 100).ceil() * 100).toDouble();
      final remaining = nextBoundary - unitsUsedSoFar;
      return RemainingInfo(
        remainingForCurrentTier: remaining,
        percentUsedInTier: ((unitsUsedSoFar % 100) / 100).clamp(0.0, 1.0),
        currentTierLabel: 'Non-Protected',
        nextTierLabel: 'Higher Slab',
      );
  }
}

/// Classify usage status for the dashboard color indicator
UsageStatus classifyStatus({
  required double unitsUsedSoFar,
  required String tariffCategory,
  required double projectedEndUnits,
}) {
  final remaining = calculateRemainingForTier(
    unitsUsedSoFar: unitsUsedSoFar,
    tariffCategory: tariffCategory,
  );

  if (remaining.remainingForCurrentTier <= 0) return UsageStatus.red;
  if (remaining.remainingForCurrentTier <= 25 ||
      projectedEndUnits > _tierLimit(tariffCategory)) {
    return UsageStatus.orange;
  }
  return UsageStatus.green;
}

double _tierLimit(String category) {
  switch (category.toLowerCase()) {
    case 'lifeline':
      return 100;
    case 'protected':
      return 200;
    default:
      return double.infinity;
  }
}

/// Compute projection based on daily average
ProjectionInfo computeProjection({
  required double unitsUsedSoFar,
  required int daysElapsed,
  required int totalCycleDays,
  required String tariffCategory,
  required List<TariffSlab> slabs,
  double fixedCharge = 0,
  double gstPercent = 18.0,
}) {
  if (daysElapsed <= 0) {
    return const ProjectionInfo(
      dailyAverage: 0,
      projectedEndUnits: 0,
      willCrossTier: false,
    );
  }

  final dailyAvg = unitsUsedSoFar / daysElapsed;
  final remaining = totalCycleDays - daysElapsed;
  final projectedTotal = unitsUsedSoFar + (dailyAvg * remaining);
  final tierLim = _tierLimit(tariffCategory);

  final projBill = calculateBill(
    unitsConsumed: projectedTotal,
    tariffCategory: tariffCategory,
    slabs: slabs,
    fixedCharge: fixedCharge,
    gstPercent: gstPercent,
  );

  return ProjectionInfo(
    dailyAverage: dailyAvg,
    projectedEndUnits: projectedTotal,
    willCrossTier: projectedTotal > tierLim,
    projectedBill: projBill,
  );
}

/// Master function that computes the full DashboardState
DashboardState computeDashboardState({
  required double unitsUsedSoFar,
  required String tariffCategory,
  required List<TariffSlab> slabs,
  required double fixedCharge,
  required DateTime cycleStart,
  required DateTime today,
  required int totalCycleDays,
  double gstPercent = 18.0,
}) {
  final daysElapsed = today
      .difference(cycleStart)
      .inDays
      .clamp(1, totalCycleDays)
      .toInt();
  final daysRemaining =
      (totalCycleDays - daysElapsed).clamp(0, totalCycleDays).toInt();

  final liveBill = calculateBill(
    unitsConsumed: unitsUsedSoFar,
    tariffCategory: tariffCategory,
    slabs: slabs,
    fixedCharge: fixedCharge,
    gstPercent: gstPercent,
  );

  final remaining = calculateRemainingForTier(
    unitsUsedSoFar: unitsUsedSoFar,
    tariffCategory: tariffCategory,
  );

  final projection = computeProjection(
    unitsUsedSoFar: unitsUsedSoFar,
    daysElapsed: daysElapsed,
    totalCycleDays: totalCycleDays,
    tariffCategory: tariffCategory,
    slabs: slabs,
    fixedCharge: fixedCharge,
    gstPercent: gstPercent,
  );

  final status = classifyStatus(
    unitsUsedSoFar: unitsUsedSoFar,
    tariffCategory: tariffCategory,
    projectedEndUnits: projection.projectedEndUnits,
  );

  return DashboardState(
    unitsUsedSoFar: unitsUsedSoFar,
    status: status,
    remaining: remaining,
    liveCostSoFar: liveBill,
    projection: projection,
    daysRemaining: daysRemaining,
    totalCycleDays: totalCycleDays,
    percentOfCycleElapsed: daysElapsed / totalCycleDays,
  );
}

/// Validate a new meter reading before accepting it
ReadingValidationResult validateReading({
  required double currentReading,
  required double? previousReading,
  required int daysSinceLast,
}) {
  if (previousReading != null) {
    // Duplicate reading if the value did not change
    if (currentReading == previousReading) {
      return ReadingValidationResult.duplicate;
    }

    // Rollover check
    if (currentReading < previousReading) {
      return ReadingValidationResult.rolloverOrReplacement;
    }

    // Impossibly high check — more than 300 units/day is extremely unusual
    final units = currentReading - previousReading;
    if (daysSinceLast > 0 && (units / daysSinceLast) > 300) {
      return ReadingValidationResult.impossiblyHigh;
    }
  }

  return ReadingValidationResult.valid;
}

/// Calculate monthly cost for a single appliance
double calculateApplianceMonthlyCost({
  required double wattage,
  required double dailyHours,
  required double ratePerUnit,
}) {
  final monthlyUnits = (wattage / 1000) * dailyHours * 30;
  return monthlyUnits * ratePerUnit;
}
