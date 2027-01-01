import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/ids.dart';
import '../../arena/domain/active_workout.dart';
import '../../onboarding/application/profile_controller.dart';
import '../data/strength_repository.dart';
import '../domain/ascension_summary.dart';
import '../domain/rank.dart';
import '../domain/strength_assessment.dart';
import '../domain/strength_record.dart';
import '../domain/strength_score.dart';
import '../domain/strength_standard.dart';
import '../domain/workout_strength.dart';

/// Thrown when a strength entry fails validation.
class StrengthEntryException implements Exception {
  const StrengthEntryException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Local ASCENSION data: assessment, strength records, and rank history.
class AscensionState {
  const AscensionState({
    this.assessment,
    this.records = const [],
    this.history = const [],
  });

  final StrengthAssessment? assessment;
  final List<StrengthRecord> records;
  final List<RankEvent> history;
}

final ascensionProvider =
    AsyncNotifierProvider<AscensionController, AscensionState>(
      AscensionController.new,
    );

class AscensionController extends AsyncNotifier<AscensionState> {
  static const AscensionConfig config = AscensionConfig.standard;

  StrengthRepository get _repository =>
      StrengthRepository(ref.read(sharedPreferencesProvider));

  @override
  Future<AscensionState> build() async {
    final repository = StrengthRepository(ref.watch(sharedPreferencesProvider));
    return AscensionState(
      assessment: repository.loadAssessment(),
      records: repository.loadRecords(),
      history: repository.loadHistory(),
    );
  }

  AscensionState _readState() {
    final repository = _repository;
    return AscensionState(
      assessment: repository.loadAssessment(),
      records: repository.loadRecords(),
      history: repository.loadHistory(),
    );
  }

  double _bodyWeightFor(AscensionState state, {double? override}) {
    if (override != null) return override;
    final profile = ref.read(profileProvider).value;
    if (profile != null && profile.weightKg > 0) return profile.weightKg;
    return state.assessment?.bodyWeightKg ?? 0;
  }

  AscensionSummary _summaryFor(AscensionState state, {double? bodyWeightKg}) {
    return AscensionSummary.from(
      assessment: state.assessment,
      records: state.records,
      history: state.history,
      bodyWeightKg: _bodyWeightFor(state, override: bodyWeightKg),
      config: config,
    );
  }

  /// Saves the initial (or corrected) strength assessment and replaces the
  /// previous assessment records. Returns a promotion when an existing user
  /// moves to a higher rank.
  Future<RankPromotion?> saveAssessment({
    required double bodyWeightKg,
    required String experience,
    required List<AssessmentLift> lifts,
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();
    final current = _readState();
    final validLifts = lifts
        .where((lift) => benchmarkLiftFor(lift.exerciseId) != null)
        .where(
          (lift) =>
              validateStrengthEntry(weightKg: lift.weightKg, reps: lift.reps) ==
              null,
        )
        .toList();
    final assessment = StrengthAssessment(
      bodyWeightKg: bodyWeightKg,
      experience: experience,
      lifts: validLifts,
      completedAt: timestamp,
    );
    final records = <StrengthRecord>[
      ...current.records.where(
        (record) => record.source != StrengthRecordSource.assessment,
      ),
      for (final lift in validLifts)
        StrengthRecord(
          id: newId('strength'),
          exerciseId: lift.exerciseId,
          weightKg: lift.weightKg,
          reps: lift.reps,
          isVerifiedPr: lift.isVerifiedPr,
          source: StrengthRecordSource.assessment,
          achievedAt: timestamp,
        ),
    ];
    return _apply(
      current: current,
      assessment: assessment,
      records: records,
      reason: 'initial_assessment',
      now: timestamp,
    );
  }

  /// Returns the workout's valid benchmark lifts that would beat the current
  /// best estimated one-rep max for each lift.
  Future<List<StrengthCandidate>> previewWorkoutRecords(
    ActiveWorkout workout,
  ) async {
    final current = _readState();
    final bestByExercise = _bestByExercise(current);
    return [
      for (final candidate in strengthCandidatesFromWorkout(workout))
        if (candidate.estimatedOneRepMaxKg >
            (bestByExercise[candidate.standard.exerciseId] ?? 0) + 0.05)
          candidate,
    ];
  }

  /// Saves workout strength improvements. Sets that do not beat the current
  /// best for their lift are skipped.
  Future<RankPromotion?> recordWorkoutRecords(
    ActiveWorkout workout, {
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();
    final current = _readState();
    final bestByExercise = _bestByExercise(current);
    final candidates = [
      for (final candidate in strengthCandidatesFromWorkout(workout))
        if (candidate.estimatedOneRepMaxKg >
            (bestByExercise[candidate.standard.exerciseId] ?? 0) + 0.05)
          candidate,
    ];
    if (candidates.isEmpty) return null;
    final records = [
      ...current.records,
      for (final candidate in candidates)
        StrengthRecord(
          id: newId('strength'),
          exerciseId: candidate.standard.exerciseId,
          weightKg: candidate.weightKg,
          reps: candidate.reps,
          source: StrengthRecordSource.workout,
          achievedAt: timestamp,
          sessionId: workout.id,
        ),
    ];
    return _apply(
      current: current,
      assessment: current.assessment,
      records: records,
      reason: 'workout',
      now: timestamp,
    );
  }

  /// Adds a manually entered strength record.
  Future<RankPromotion?> addRecord({
    required String exerciseId,
    required double weightKg,
    required int reps,
    bool isVerifiedPr = false,
    DateTime? achievedAt,
  }) async {
    final standard = benchmarkLiftFor(exerciseId);
    if (standard == null) {
      throw const StrengthEntryException('Pick one of the benchmark lifts.');
    }
    _validate(weightKg, reps);
    final timestamp = achievedAt ?? DateTime.now();
    final current = _readState();
    final records = [
      ...current.records,
      StrengthRecord(
        id: newId('strength'),
        exerciseId: exerciseId,
        weightKg: weightKg,
        reps: reps,
        isVerifiedPr: isVerifiedPr,
        source: StrengthRecordSource.manual,
        achievedAt: timestamp,
      ),
    ];
    return _apply(
      current: current,
      assessment: current.assessment,
      records: records,
      reason: 'record',
      now: timestamp,
    );
  }

  /// Corrects an existing record. Replaces the record with the same ID.
  Future<RankPromotion?> updateRecord(StrengthRecord record) async {
    if (benchmarkLiftFor(record.exerciseId) == null) {
      throw const StrengthEntryException('Pick one of the benchmark lifts.');
    }
    _validate(record.weightKg, record.reps);
    final current = _readState();
    final index = current.records.indexWhere((item) => item.id == record.id);
    if (index == -1) return null;
    final previous = current.records[index];
    final records = [...current.records]..[index] = record;
    final assessment = previous.source == StrengthRecordSource.assessment
        ? _assessmentSyncedWithRecords(current.assessment, records)
        : current.assessment;
    return _apply(
      current: current,
      assessment: assessment,
      records: records,
      reason: 'correction',
      now: DateTime.now(),
    );
  }

  /// Removes a record. Scores and rank are recalculated without it.
  Future<RankPromotion?> deleteRecord(String id) async {
    final current = _readState();
    final index = current.records.indexWhere((record) => record.id == id);
    if (index == -1) return null;
    final removed = current.records[index];
    final records = [...current.records]..removeAt(index);
    final assessment = removed.source == StrengthRecordSource.assessment
        ? _assessmentSyncedWithRecords(current.assessment, records)
        : current.assessment;
    return _apply(
      current: current,
      assessment: assessment,
      records: records,
      reason: 'correction',
      now: DateTime.now(),
    );
  }

  void _validate(double weightKg, int reps) {
    final error = validateStrengthEntry(weightKg: weightKg, reps: reps);
    if (error != null) throw StrengthEntryException(error);
  }

  Map<String, double> _bestByExercise(AscensionState state) {
    final best = <String, double>{};
    void consider(String exerciseId, double? estimate) {
      if (estimate == null) return;
      if (benchmarkLiftFor(exerciseId) == null) return;
      if (estimate > (best[exerciseId] ?? 0)) {
        best[exerciseId] = estimate;
      }
    }

    for (final record in state.records) {
      consider(record.exerciseId, record.estimatedOneRepMax);
    }
    for (final lift in state.assessment?.lifts ?? const <AssessmentLift>[]) {
      consider(lift.exerciseId, lift.estimatedOneRepMax);
    }
    return best;
  }

  /// Rebuilds the saved assessment lifts from its records, so an edit or
  /// delete of an assessment record cannot leave an old lift behind.
  StrengthAssessment? _assessmentSyncedWithRecords(
    StrengthAssessment? assessment,
    List<StrengthRecord> records,
  ) {
    if (assessment == null) return null;
    final byExercise = <String, AssessmentLift>{};
    for (final record in records) {
      if (record.source != StrengthRecordSource.assessment) continue;
      if (benchmarkLiftFor(record.exerciseId) == null) continue;
      if (record.estimatedOneRepMax == null) continue;
      byExercise[record.exerciseId] = AssessmentLift(
        exerciseId: record.exerciseId,
        weightKg: record.weightKg,
        reps: record.reps,
        isVerifiedPr: record.isVerifiedPr,
      );
    }
    return StrengthAssessment(
      bodyWeightKg: assessment.bodyWeightKg,
      experience: assessment.experience,
      lifts: [
        for (final standard in benchmarkLifts)
          if (byExercise[standard.exerciseId] != null)
            byExercise[standard.exerciseId]!,
      ],
      completedAt: assessment.completedAt,
    );
  }

  Future<RankPromotion?> _apply({
    required AscensionState current,
    required StrengthAssessment? assessment,
    required List<StrengthRecord> records,
    required String reason,
    required DateTime now,
  }) async {
    final oldRank = _summaryFor(current).currentRank;

    final draft = AscensionState(
      assessment: assessment,
      records: records,
      history: current.history,
    );
    final newSummary = _summaryFor(draft);
    final newRank = newSummary.currentRank;

    final history = [...current.history];
    RankPromotion? promotion;
    if (history.isEmpty || history.last.rank != newRank.name) {
      final isPromotion = newRank.isHigherThan(oldRank);
      history.add(
        RankEvent(
          rank: newRank.name,
          score: newSummary.currentScore,
          achievedAt: now,
          reason: history.isEmpty
              ? reason
              : (isPromotion ? 'promotion' : 'correction'),
        ),
      );
      if (history.length > 1 && isPromotion) {
        promotion = RankPromotion(
          from: oldRank,
          to: newRank,
          score: newSummary.currentScore,
        );
      }
    }

    final next = AscensionState(
      assessment: assessment,
      records: records,
      history: history,
    );
    final repository = _repository;
    await repository.saveAssessment(assessment);
    await repository.saveRecords(records);
    await repository.saveHistory(history);
    state = AsyncData(next);
    return promotion;
  }
}
