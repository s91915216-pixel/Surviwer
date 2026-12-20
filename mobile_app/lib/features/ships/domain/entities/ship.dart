import 'package:flutter/material.dart';

class Ship {
  const Ship({
    this.id = '',
    required this.name,
    required this.imo,
    required this.alignment,
    this.showPlaceholder = false,
    this.flag = '—',
    this.length = '—',
    this.breadth = '—',
    this.maxDraft = '—',
    this.lightship = '—',
    this.lbpM = double.nan,
    this.lbmM = double.nan,
    this.lightshipMt = double.nan,
    this.forwardMarkDistanceM = double.nan,
    this.midMarkDistanceM = double.nan,
    this.aftMarkDistanceM = double.nan,
  });

  factory Ship.fromJson(Map<String, dynamic> json) {
    double parseNum(dynamic val, double fallback) {
      if (val == null) return fallback;
      if (val is num) return val.toDouble();
      return double.tryParse(val.toString()) ?? fallback;
    }

    final lbp = parseNum(json['lbp_m'], double.nan);
    final lbm = parseNum(json['lbm_m'], double.nan);
    final lightship = parseNum(json['lightship_mt'], double.nan);
    final lengthVal = json['length_m'];
    final breadthVal = json['breadth_m'];
    final maxDraftVal = json['max_draft_m'];

    return Ship(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Unknown Ship').toString(),
      imo: (json['imo_number'] ?? '—').toString(),
      alignment: Alignment.topCenter,
      flag: (json['flag'] ?? '—').toString(),
      length: lengthVal != null ? '$lengthVal m' : '—',
      breadth: breadthVal != null ? '$breadthVal m' : '—',
      maxDraft: maxDraftVal != null ? '$maxDraftVal m' : '—',
      lightship: lightship.isFinite && lightship >= 0
          ? '${lightship.toStringAsFixed(0)} MT'
          : '—',
      lbpM: lbp,
      lbmM: lbm,
      lightshipMt: lightship,
      forwardMarkDistanceM: parseNum(
        json['forward_mark_distance_m'],
        double.nan,
      ),
      midMarkDistanceM: parseNum(json['mid_mark_distance_m'], double.nan),
      aftMarkDistanceM: parseNum(json['aft_mark_distance_m'], double.nan),
    );
  }

  static const sample = Ship(
    name: 'MV Ocean Star',
    imo: '9823456',
    alignment: Alignment.topCenter,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'imo_number': imo,
    'flag': flag,
    'length_m': double.tryParse(length.replaceFirst(' m', '')),
    'breadth_m': double.tryParse(breadth.replaceFirst(' m', '')),
    'max_draft_m': double.tryParse(maxDraft.replaceFirst(' m', '')),
    'lbp_m': lbpM,
    'lbm_m': lbmM,
    'lightship_mt': lightshipMt,
    'forward_mark_distance_m': forwardMarkDistanceM,
    'mid_mark_distance_m': midMarkDistanceM,
    'aft_mark_distance_m': aftMarkDistanceM,
  };

  List<String> get missingCalculationFields => [
    if (!lbpM.isFinite || lbpM <= 0) 'LBP (m)',
    if (!lbmM.isFinite || lbmM <= 0) 'LBM (m)',
    if (!lightshipMt.isFinite || lightshipMt <= 0) 'Lightship (MT)',
    if (!forwardMarkDistanceM.isFinite) 'Forward draft-mark distance (m)',
    if (!midMarkDistanceM.isFinite) 'Mid draft-mark distance (m)',
    if (!aftMarkDistanceM.isFinite) 'Aft draft-mark distance (m)',
  ];

  bool get hasValidParticulars => missingCalculationFields.isEmpty;

  final String id;
  final String name;
  final String imo;
  final Alignment alignment;
  final bool showPlaceholder;
  final String flag;
  final String length;
  final String breadth;
  final String maxDraft;
  final String lightship;
  final double lbpM;
  final double lbmM;
  final double lightshipMt;
  final double forwardMarkDistanceM;
  final double midMarkDistanceM;
  final double aftMarkDistanceM;
}
