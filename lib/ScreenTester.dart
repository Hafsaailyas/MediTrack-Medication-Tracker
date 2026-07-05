import 'package:flutter/material.dart';
import 'Screens/EditMedicineScreen.dart';
import '../Models/Medicine.dart';

void main() {
  runApp(ScreenTester());
}

class ScreenTester extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: EditMedicineScreen(
        medicine: Medicine(
          id: '1',
          name: 'Paracetamol',
          type: 'Tablet',
          dosage: '2 times a day',
          strength: '500mg',
          stockQuantity: 20,
          unitsPerPackage: 10,
          packagesInStock: 2,
          looseUnits: 0,
          lowStockAlert: 5, // required
          reminderTimes: ['08:00', '20:00'], // required
          createdAt: DateTime.now(), // required
        ),
      ),
    );
  }
}
