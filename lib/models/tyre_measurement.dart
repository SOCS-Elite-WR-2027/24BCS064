enum TyrePosition { frontLeft, frontRight, rearLeft, rearRight, spare }

extension TyrePositionX on TyrePosition {
  String get displayName => switch (this) {
        TyrePosition.frontLeft => 'Front Left (FL)',
        TyrePosition.frontRight => 'Front Right (FR)',
        TyrePosition.rearLeft => 'Rear Left (RL)',
        TyrePosition.rearRight => 'Rear Right (RR)',
        TyrePosition.spare => 'Spare Tyre',
      };
}

class TyreMeasurement {
  const TyreMeasurement({
    required this.position,
    this.treadMm,
    this.pressurePsi,
    this.dotCode = '',
    this.unevenWear = false,
    this.cracks = false,
  });

  final TyrePosition position;
  final double? treadMm;
  final double? pressurePsi;
  final String dotCode;
  final bool unevenWear;
  final bool cracks;

  bool get isInspected =>
      treadMm != null || pressurePsi != null || dotCode.isNotEmpty || unevenWear || cracks;

  /// Parses WWYY DOT manufacturing code into age in full years if valid.
  int? estimateAgeYears({int? currentYear}) {
    final digits = dotCode.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 4) return null;
    final week = int.tryParse(digits.substring(0, 2));
    final yy = int.tryParse(digits.substring(2, 4));
    if (week == null || yy == null || week < 1 || week > 53) return null;
    final mfgYear = 2000 + yy;
    final nowYear = currentYear ?? DateTime.now().year;
    if (mfgYear > nowYear) return null;
    return nowYear - mfgYear;
  }

  List<String> recommendations({int? currentYear}) {
    if (!isInspected) return const ['Not yet inspected'];
    final notes = <String>[];
    if (treadMm != null) {
      if (treadMm! < 1.6) {
        notes.add('Critical: tread below 1.6 mm legal limit — replace immediately.');
      } else if (treadMm! < 3.0) {
        notes.add('Low tread (< 3.0 mm) — plan replacement soon.');
      }
    }
    if (pressurePsi != null) {
      if (pressurePsi! < 28) {
        notes.add('Low pressure (< 28 PSI) — check for slow puncture or valve leak.');
      } else if (pressurePsi! > 40) {
        notes.add('High pressure (> 40 PSI) — compare with manufacturer door-jamb spec.');
      }
    }
    if (unevenWear) {
      notes.add('Uneven wear — inspect wheel alignment, balancing, and suspension.');
    }
    if (cracks) {
      notes.add('Sidewall/tread cracks detected — replace tyre for safety.');
    }
    final age = estimateAgeYears(currentYear: currentYear);
    if (age != null && age >= 6) {
      notes.add('Tyre is ~$age years old — rubber hardening risk, inspect closely or replace.');
    }
    if (notes.isEmpty) {
      notes.add('Looks healthy based on recorded checks.');
    }
    return notes;
  }

  TyreMeasurement copyWith({
    double? treadMm,
    double? pressurePsi,
    String? dotCode,
    bool? unevenWear,
    bool? cracks,
  }) {
    return TyreMeasurement(
      position: position,
      treadMm: treadMm ?? this.treadMm,
      pressurePsi: pressurePsi ?? this.pressurePsi,
      dotCode: dotCode ?? this.dotCode,
      unevenWear: unevenWear ?? this.unevenWear,
      cracks: cracks ?? this.cracks,
    );
  }
}
