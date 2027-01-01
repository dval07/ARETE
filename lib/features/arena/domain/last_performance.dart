/// The best working set from the last finished session for one exercise.
class LastPerformance {
  const LastPerformance({
    required this.weight,
    required this.reps,
    required this.doneSets,
    required this.date,
  });

  final double weight;
  final int reps;
  final int doneSets;
  final DateTime date;

  factory LastPerformance.fromJson(Map<String, dynamic> json) {
    return LastPerformance(
      weight: (json['weight'] as num?)?.toDouble() ?? 0,
      reps: (json['reps'] as num?)?.toInt() ?? 0,
      doneSets: (json['doneSets'] as num?)?.toInt() ?? 0,
      date:
          DateTime.tryParse(json['date'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'weight': weight,
      'reps': reps,
      'doneSets': doneSets,
      'date': date.toIso8601String(),
    };
  }

  String get summary => '${formatWeight(weight)} kg × $reps';

  String get shortDate {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]}';
  }
}

/// Shows whole numbers without decimals and other weights with one decimal.
String formatWeight(double weight) {
  if (weight == weight.roundToDouble()) return weight.toStringAsFixed(0);
  return weight.toStringAsFixed(1);
}
