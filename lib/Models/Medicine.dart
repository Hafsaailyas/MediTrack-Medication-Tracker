// models/Medicine.dart
import 'dart:convert';

import 'DoseLog.dart';

class Medicine {
  final String id;
  String name;
  String type; // 'tablet', 'syrup', 'drops', 'cream'
  String dosage;
  String strength;

  // New packaging structure
  int unitsPerPackage; // tablets per strip
  int stripsPerPacket; // strips per packet/box
  int packagesInStock; // number of packets/boxes
  int looseStrips; // loose strips outside packets
  int looseUnits; // loose tablets outside strips

  // Quantity mode tracking
  String quantityMode; // 'tablets', 'strips', 'packets', 'bottles', 'levels'

  // Bottle/Cream specific
  int? bottleCount;
  String? levelStatus; // 'full', 'half', 'less-than-half', 'almost-empty'

  // Low stock alerts
  int lowStockAlert;
  String lowStockType; // 'tablets', 'strips', 'packets', 'bottles', 'level'
  String? lowStockLevel; // for level-based tracking

  // Schedule
  bool enableSchedule;
  String doseAmount;
  String dosesPerDay;
  List<String> doseTimes;

  // Original fields
  int stockQuantity; // total in basic units (tablets, ml, etc)
  List<String> reminderTimes;
  bool isActive;
  DateTime createdAt;
  DateTime? expiryDate;
  String? batchNumber;
  bool allowExtraDoses;
  int maxDailyDose;
  Map<String, int>? weeklySchedule;

  Medicine({
    required this.id,
    required this.name,
    required this.type,
    required this.dosage,
    this.strength = '',

    // Packaging defaults
    this.unitsPerPackage = 10, // tablets per strip
    this.stripsPerPacket = 5,  // strips per packet
    this.packagesInStock = 0,
    this.looseStrips = 0,
    this.looseUnits = 0,

    this.quantityMode = 'tablets',
    this.bottleCount,
    this.levelStatus,

    this.lowStockAlert = 5,
    this.lowStockType = 'tablets',
    this.lowStockLevel,

    this.enableSchedule = false,
    this.doseAmount = '1',
    this.dosesPerDay = '3',
    this.doseTimes = const ['08:00', '14:00', '20:00'],

    // Original fields
    required this.stockQuantity,
    this.reminderTimes = const [],
    this.isActive = true,
    required this.createdAt,
    this.expiryDate,
    this.batchNumber,
    this.allowExtraDoses = false,
    this.maxDailyDose = 1,
    this.weeklySchedule,
  });

  // Calculate total in basic units
  int get totalStock {
    if (type == 'tablet') {
      if (quantityMode == 'tablets') {
        return stockQuantity;
      } else if (quantityMode == 'strips') {
        return packagesInStock * stripsPerPacket * unitsPerPackage +
            looseStrips * unitsPerPackage +
            looseUnits;
      } else if (quantityMode == 'packets') {
        return packagesInStock * stripsPerPacket * unitsPerPackage;
      }
    } else if (['syrup', 'drops', 'cream'].contains(type)) {
      if (quantityMode == 'bottles') {
        return bottleCount ?? 0;
      }
    }
    return stockQuantity;
  }

  // Get display text for stock
  String get stockDisplay {
    if (type == 'tablet') {
      if (quantityMode == 'tablets') {
        return '$stockQuantity tablet${stockQuantity != 1 ? 's' : ''}';
      } else if (quantityMode == 'strips') {
        final totalStrips = packagesInStock * stripsPerPacket + looseStrips;
        return '$totalStrips strip${totalStrips != 1 ? 's' : ''} ($totalStock tablets)';
      } else if (quantityMode == 'packets') {
        return '$packagesInStock packet${packagesInStock != 1 ? 's' : ''} ($totalStock tablets)';
      }
    } else if (['syrup', 'drops', 'cream'].contains(type)) {
      if (quantityMode == 'bottles') {
        final bottles = bottleCount ?? 0;
        final label = type == 'cream' ? 'tube' : 'bottle';
        return '$bottles $label${bottles != 1 ? 's' : ''}';
      } else if (quantityMode == 'levels') {
        return levelStatus?.replaceAll('-', ' ') ?? 'Unknown level';
      }
    }
    return '$stockQuantity units';
  }

  // Calculate days left based on dosage and logs
  int calculateDaysLeft(List<DoseLog> logs) {
    if (packagesInStock <= 0 && looseUnits <= 0) return 0;

    int totalUnits = totalStock;
    if (totalUnits <= 0) return 0;

    // Calculate daily consumption
    int dailyConsumption = 0;
    final dayName = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][DateTime.now().weekday - 1];

    if (weeklySchedule != null && weeklySchedule!.containsKey(dayName)) {
      dailyConsumption = weeklySchedule![dayName] ?? doseTimes.length;
    } else {
      dailyConsumption = doseTimes.length;
    }

    if (dailyConsumption <= 0) return 999; // No consumption, stock lasts indefinitely

    // Use .toDouble() to ensure double division
    double daysLeft = totalUnits.toDouble() / dailyConsumption.toDouble();

    return daysLeft.ceil(); // Return as int (rounded up)
  }

  // Get dose progress for today
  List<String> getTodayDoseProgress(List<DoseLog> logs) {
    final today = DateTime.now();
    final progress = <String>[];

    if (!enableSchedule || doseTimes.isEmpty) return progress;

    // For each scheduled dose time today
    for (int i = 0; i < doseTimes.length; i++) {
      final time = doseTimes[i];
      final timeParts = time.split(':');
      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);

      final doseDateTime = DateTime(today.year, today.month, today.day, hour, minute);

      // Check if dose was taken (within 1 hour window)
      final wasTaken = logs.any((log) {
        return log.medicineId == id &&
            log.dateTime.year == today.year &&
            log.dateTime.month == today.month &&
            log.dateTime.day == today.day &&
            log.status == 'TAKEN' &&
            (log.dateTime.hour > hour - 1 && log.dateTime.hour < hour + 1);
      });

      // Check if dose is upcoming or missed
      if (wasTaken) {
        progress.add('✅');
      } else if (doseDateTime.isBefore(today)) {
        progress.add('❌'); // Missed
      } else {
        progress.add('⏰'); // Upcoming
      }
    }

    return progress;
  }

  // Get next dose time
  String getNextDoseTime() {
    if (doseTimes.isEmpty) return 'No schedule';

    final now = DateTime.now();

    // Find next dose time today
    for (final time in doseTimes) {
      final parts = time.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      final doseTime = DateTime(now.year, now.month, now.day, hour, minute);

      if (doseTime.isAfter(now)) {
        return time;
      }
    }

    // If all doses passed today, return first dose tomorrow
    return doseTimes.first;
  }

  // Convert to/from JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'dosage': dosage,
      'strength': strength,
      'unitsPerPackage': unitsPerPackage,
      'stripsPerPacket': stripsPerPacket,
      'packagesInStock': packagesInStock,
      'looseStrips': looseStrips,
      'looseUnits': looseUnits,
      'quantityMode': quantityMode,
      'bottleCount': bottleCount,
      'levelStatus': levelStatus,
      'lowStockAlert': lowStockAlert,
      'lowStockType': lowStockType,
      'lowStockLevel': lowStockLevel,
      'enableSchedule': enableSchedule,
      'doseAmount': doseAmount,
      'dosesPerDay': dosesPerDay,
      'doseTimes': doseTimes,
      'stockQuantity': stockQuantity,
      'reminderTimes': reminderTimes,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'expiryDate': expiryDate?.toIso8601String(),
      'batchNumber': batchNumber,
      'allowExtraDoses': allowExtraDoses,
      'maxDailyDose': maxDailyDose,
      'weeklySchedule': weeklySchedule,
    };
  }

  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      dosage: json['dosage'] ?? '',
      strength: json['strength'] ?? '',
      unitsPerPackage: json['unitsPerPackage'] ?? 10,
      stripsPerPacket: json['stripsPerPacket'] ?? 5,
      packagesInStock: json['packagesInStock'] ?? 0,
      looseStrips: json['looseStrips'] ?? 0,
      looseUnits: json['looseUnits'] ?? 0,
      quantityMode: json['quantityMode'] ?? 'tablets',
      bottleCount: json['bottleCount'],
      levelStatus: json['levelStatus'],
      lowStockAlert: json['lowStockAlert'] ?? 5,
      lowStockType: json['lowStockType'] ?? 'tablets',
      lowStockLevel: json['lowStockLevel'],
      enableSchedule: json['enableSchedule'] ?? false,
      doseAmount: json['doseAmount'] ?? '1',
      dosesPerDay: json['dosesPerDay'] ?? '3',
      doseTimes: List<String>.from(json['doseTimes'] ?? ['08:00', '14:00', '20:00']),
      stockQuantity: json['stockQuantity'] ?? 0,
      reminderTimes: List<String>.from(json['reminderTimes'] ?? []),
      isActive: json['isActive'] ?? true,
      createdAt: DateTime.parse(json['createdAt']),
      expiryDate: json['expiryDate'] != null ? DateTime.parse(json['expiryDate']) : null,
      batchNumber: json['batchNumber'],
      allowExtraDoses: json['allowExtraDoses'] ?? false,
      maxDailyDose: json['maxDailyDose'] ?? 1,
      weeklySchedule: json['weeklySchedule'] != null
          ? Map<String, int>.from(json['weeklySchedule'])
          : {
        'Monday': 1, 'Tuesday': 1, 'Wednesday': 1,
        'Thursday': 1, 'Friday': 1, 'Saturday': 1, 'Sunday': 1,
      },
    );
  }

  Medicine copyWith({
    String? id,
    String? name,
    String? type,
    String? dosage,
    String? strength,
    int? unitsPerPackage,
    int? stripsPerPacket,
    int? packagesInStock,
    int? looseStrips,
    int? looseUnits,
    String? quantityMode,
    int? bottleCount,
    String? levelStatus,
    int? lowStockAlert,
    String? lowStockType,
    String? lowStockLevel,
    bool? enableSchedule,
    String? doseAmount,
    String? dosesPerDay,
    List<String>? doseTimes,
    int? stockQuantity,
    List<String>? reminderTimes,
    bool? isActive,
    DateTime? createdAt,
    DateTime? expiryDate,
    String? batchNumber,
    bool? allowExtraDoses,
    int? maxDailyDose,
    Map<String, int>? weeklySchedule,
  }) {
    return Medicine(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      dosage: dosage ?? this.dosage,
      strength: strength ?? this.strength,
      unitsPerPackage: unitsPerPackage ?? this.unitsPerPackage,
      stripsPerPacket: stripsPerPacket ?? this.stripsPerPacket,
      packagesInStock: packagesInStock ?? this.packagesInStock,
      looseStrips: looseStrips ?? this.looseStrips,
      looseUnits: looseUnits ?? this.looseUnits,
      quantityMode: quantityMode ?? this.quantityMode,
      bottleCount: bottleCount ?? this.bottleCount,
      levelStatus: levelStatus ?? this.levelStatus,
      lowStockAlert: lowStockAlert ?? this.lowStockAlert,
      lowStockType: lowStockType ?? this.lowStockType,
      lowStockLevel: lowStockLevel ?? this.lowStockLevel,
      enableSchedule: enableSchedule ?? this.enableSchedule,
      doseAmount: doseAmount ?? this.doseAmount,
      dosesPerDay: dosesPerDay ?? this.dosesPerDay,
      doseTimes: doseTimes ?? this.doseTimes,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      reminderTimes: reminderTimes ?? this.reminderTimes,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      expiryDate: expiryDate ?? this.expiryDate,
      batchNumber: batchNumber ?? this.batchNumber,
      allowExtraDoses: allowExtraDoses ?? this.allowExtraDoses,
      maxDailyDose: maxDailyDose ?? this.maxDailyDose,
      weeklySchedule: weeklySchedule ?? this.weeklySchedule,
    );
  }
}