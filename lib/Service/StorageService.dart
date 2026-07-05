// Service/StorageService.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../Models/DoseLog.dart';
import '../Models/Medicine.dart';

class StorageService {
  static const String _medicinesKey = 'medicines';
  static const String _doseLogsKey = 'doseLogs';

  static Future<List<Medicine>> getMedicines() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_medicinesKey);
    if (data == null) return [];

    try {
      final List<dynamic> jsonList = jsonDecode(data);
      return jsonList.map((json) {
        final Map<String, dynamic> medicineJson = Map<String, dynamic>.from(json);

        // Handle backward compatibility with new fields
        if (!medicineJson.containsKey('unitsPerPackage')) {
          medicineJson['unitsPerPackage'] = 10;
        }
        if (!medicineJson.containsKey('stripsPerPacket')) {
          medicineJson['stripsPerPacket'] = 5;
        }
        if (!medicineJson.containsKey('packagesInStock')) {
          medicineJson['packagesInStock'] = 0;
        }
        if (!medicineJson.containsKey('looseStrips')) {
          medicineJson['looseStrips'] = 0;
        }
        if (!medicineJson.containsKey('looseUnits')) {
          medicineJson['looseUnits'] = 0;
        }
        if (!medicineJson.containsKey('quantityMode')) {
          medicineJson['quantityMode'] = 'tablets';
        }
        if (!medicineJson.containsKey('strength')) {
          medicineJson['strength'] = '';
        }
        if (!medicineJson.containsKey('allowExtraDoses')) {
          medicineJson['allowExtraDoses'] = false;
        }
        if (!medicineJson.containsKey('maxDailyDose')) {
          medicineJson['maxDailyDose'] = 1;
        }
        if (!medicineJson.containsKey('enableSchedule')) {
          medicineJson['enableSchedule'] = false;
        }
        if (!medicineJson.containsKey('doseAmount')) {
          medicineJson['doseAmount'] = '1';
        }
        if (!medicineJson.containsKey('dosesPerDay')) {
          medicineJson['dosesPerDay'] = '3';
        }
        if (!medicineJson.containsKey('doseTimes')) {
          medicineJson['doseTimes'] = ['08:00', '14:00', '20:00'];
        }
        if (!medicineJson.containsKey('lowStockType')) {
          medicineJson['lowStockType'] = 'tablets';
        }

        return Medicine.fromJson(medicineJson);
      }).toList();
    } catch (e) {
      print('Error loading medicines: $e');
      return [];
    }
  }

  static Future<void> saveMedicines(List<Medicine> medicines) async {
    final prefs = await SharedPreferences.getInstance();
    final String data = jsonEncode(medicines.map((m) => m.toJson()).toList());
    await prefs.setString(_medicinesKey, data);
  }

  static Future<List<DoseLog>> getDoseLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_doseLogsKey);
    if (data == null) return [];

    try {
      final List<dynamic> jsonList = jsonDecode(data);
      return jsonList.map((json) => DoseLog.fromJson(json)).toList();
    } catch (e) {
      print('Error loading dose logs: $e');
      return [];
    }
  }

  static Future<void> saveDoseLogs(List<DoseLog> logs) async {
    final prefs = await SharedPreferences.getInstance();
    final String data = jsonEncode(logs.map((l) => l.toJson()).toList());
    await prefs.setString(_doseLogsKey, data);
  }
}