/// Highest rep count used for an estimated one-rep max.
///
/// The Epley formula loses accuracy at high reps, so ARETE does not use sets
/// above this limit for strength scoring.
const int maxEstimateReps = 12;

/// Lowest and highest accepted weights for a strength entry, in kilograms.
const double minEntryWeightKg = 1;
const double maxEntryWeightKg = 500;

/// Estimates a one-rep max with the Epley formula.
///
/// Epley: `weight × (1 + reps / 30)`.
///
/// A single rep returns the weight itself, because it is already a one-rep
/// effort. The result is an estimate, not a tested maximum. Returns `null` when
/// the entry is out of range or `reps` is above [maxEstimateReps].
double? estimateOneRepMax({required double weightKg, required int reps}) {
  if (!weightKg.isFinite || weightKg < minEntryWeightKg) return null;
  if (weightKg > maxEntryWeightKg) return null;
  if (reps < 1 || reps > maxEstimateReps) return null;
  if (reps == 1) return weightKg;
  return weightKg * (1 + reps / 30);
}
