
class FitnessMeasurements {
  final double? chest;
  final double? waist;
  final double? hips;
  final double? arms;
  final double? thighs;

  FitnessMeasurements({
    this.chest,
    this.waist,
    this.hips,
    this.arms,
    this.thighs,
  });

  factory FitnessMeasurements.fromJson(Map<String, dynamic> json) {
    return FitnessMeasurements(
      chest: (json['chest'] as num?)?.toDouble(),
      waist: (json['waist'] as num?)?.toDouble(),
      hips: (json['hips'] as num?)?.toDouble(),
      arms: (json['arms'] as num?)?.toDouble(),
      thighs: (json['thighs'] as num?)?.toDouble(),
    );
  }
}

class FitnessProgress {
  final String id;
  final String memberId;
  final String trainerId;
  final double? height;
  final double weight;
  final double? bodyFatPercentage;
  final FitnessMeasurements? measurements;
  final String? fitnessGoal;
  final double? targetWeight;
  final String? notes;
  final DateTime recordedAt;

  FitnessProgress({
    required this.id,
    required this.memberId,
    required this.trainerId,
    this.height,
    required this.weight,
    this.bodyFatPercentage,
    this.measurements,
    this.fitnessGoal,
    this.targetWeight,
    this.notes,
    required this.recordedAt,
  });

  factory FitnessProgress.fromJson(Map<String, dynamic> json) {
    final rawMeasurements = json['measurements'];

    return FitnessProgress(
      id: json['_id']?.toString() ?? '',
      memberId: json['memberId']?.toString() ?? '',
      trainerId: json['trainerId'] is Map
          ? json['trainerId']['_id']?.toString() ?? ''
          : json['trainerId']?.toString() ?? '',
      height: (json['height'] as num?)?.toDouble(),
      weight: (json['weight'] as num?)?.toDouble() ?? 0,
      bodyFatPercentage:
          (json['bodyFatPercentage'] as num?)?.toDouble(),
      measurements: rawMeasurements is Map
          ? FitnessMeasurements.fromJson(
              Map<String, dynamic>.from(rawMeasurements),
            )
          : null,
      fitnessGoal: json['fitnessGoal']?.toString(),
      targetWeight: (json['targetWeight'] as num?)?.toDouble(),
      notes: json['notes']?.toString(),
      recordedAt: DateTime.tryParse(
            json['recordedAt']?.toString() ?? '',
          ) ??
          DateTime.now(),
    );
  }
}
