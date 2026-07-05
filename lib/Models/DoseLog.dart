// models/DoseLog.dart
import 'dart:convert';

class DoseLog {
  final String id;
  final String medicineId;
  final DateTime dateTime;
  final String status; // 'TAKEN', 'MISSED', 'SKIPPED'
  final int quantityTaken;
  final String? note;
  final String? reason;
  final bool isExtraDose;
  final double? remainingStockAfter; // optional for tracking

  DoseLog({
    required this.id,
    required this.medicineId,
    required this.dateTime,
    required this.status,
    required this.quantityTaken,
    this.note,
    this.reason,
    this.isExtraDose = false,
    this.remainingStockAfter,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'medicineId': medicineId,
      'dateTime': dateTime.toIso8601String(),
      'status': status,
      'quantityTaken': quantityTaken,
      'note': note,
      'reason': reason,
      'isExtraDose': isExtraDose,
      'remainingStockAfter': remainingStockAfter,
    };
  }

  factory DoseLog.fromJson(Map<String, dynamic> json) {
    return DoseLog(
      id: json['id'],
      medicineId: json['medicineId'],
      dateTime: DateTime.parse(json['dateTime']),
      status: json['status'],
      quantityTaken: json['quantityTaken'],
      note: json['note'],
      reason: json['reason'],
      isExtraDose: json['isExtraDose'] ?? false,
      remainingStockAfter: json['remainingStockAfter']?.toDouble(),
    );
  }

  DoseLog copyWith({
    String? id,
    String? medicineId,
    DateTime? dateTime,
    String? status,
    int? quantityTaken,
    String? note,
    String? reason,
    bool? isExtraDose,
    double? remainingStockAfter,
  }) {
    return DoseLog(
      id: id ?? this.id,
      medicineId: medicineId ?? this.medicineId,
      dateTime: dateTime ?? this.dateTime,
      status: status ?? this.status,
      quantityTaken: quantityTaken ?? this.quantityTaken,
      note: note ?? this.note,
      reason: reason ?? this.reason,
      isExtraDose: isExtraDose ?? this.isExtraDose,
      remainingStockAfter: remainingStockAfter ?? this.remainingStockAfter,
    );
  }
}