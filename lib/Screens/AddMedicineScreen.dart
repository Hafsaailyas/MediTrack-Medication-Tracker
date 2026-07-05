import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../Models/Medicine.dart';
import '../Service/StorageService.dart';

class AddMedicineScreen extends StatefulWidget {
  const AddMedicineScreen({super.key});

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  String medicineName = '';
  String medicineType = '';
  String quantityMode = '';

  // Tablet/Capsule states
  int tabletsPerStrip = 10;
  int stripsPerPacket = 5;
  String totalTablets = '';
  String totalStrips = '';
  String totalPackets = '';
  int lowStockTablets = 5;
  int lowStockStrips = 1;
  int lowStockPackets = 1;
  String lowStockType = 'packets';

  // Syrup/Drops/Cream states
  String bottleCount = '';
  String levelStatus = 'full';
  int lowStockBottles = 1;
  String lowStockLevel = 'almost-empty';

  // Dosage/Schedule states
  bool enableSchedule = false;
  String doseAmount = '1';
  String dosesPerDay = '3';
  List<String> doseTimes = ['08:00', '14:00', '20:00'];
  final List<TimeOfDay> _selectedTimes = [
    TimeOfDay(hour: 8, minute: 0),
    TimeOfDay(hour: 14, minute: 0),
    TimeOfDay(hour: 20, minute: 0),
  ];

  final List<Map<String, dynamic>> medicineTypes = [
    {'id': 'tablet', 'emoji': '💊', 'label': 'Tablet / Capsule'},
    {'id': 'syrup', 'emoji': '🧴', 'label': 'Syrup'},
    {'id': 'drops', 'emoji': '💧', 'label': 'Drops'},
    {'id': 'cream', 'emoji': '🧴', 'label': 'Cream / Ointment'},
  ];

  int calculateTotal() {
    if (medicineType == 'tablet') {
      if (quantityMode == 'tablets') {
        return int.tryParse(totalTablets) ?? 0;
      }
      if (quantityMode == 'strips') {
        return (int.tryParse(totalStrips) ?? 0) * tabletsPerStrip;
      }
      if (quantityMode == 'packets') {
        return (int.tryParse(totalPackets) ?? 0) * stripsPerPacket * tabletsPerStrip;
      }
    }
    return 0;
  }

  Future<void> handleSave() async {
    if (medicineName.isEmpty) {
      _showErrorDialog('Please enter medicine name');
      return;
    }

    if (medicineType.isEmpty) {
      _showErrorDialog('Please select medicine type');
      return;
    }

    if (quantityMode.isEmpty) {
      _showErrorDialog('Please select quantity mode');
      return;
    }

    // Calculate packaging values based on quantity mode
    int packagesInStock = 0;
    int looseStrips = 0;
    int looseUnits = 0;
    int bottleCount = 0;
    String? levelStatus;
    int stockQuantity = 0;
    int lowStockAlert = 0;
    String lowStockType = 'tablets';

    if (medicineType == 'tablet') {
      if (quantityMode == 'tablets') {
        looseUnits = int.tryParse(totalTablets) ?? 0;
        stockQuantity = looseUnits;
        lowStockAlert = lowStockTablets;
        lowStockType = 'tablets';
      } else if (quantityMode == 'strips') {
        looseStrips = int.tryParse(totalStrips) ?? 0;
        looseUnits = 0;
        stockQuantity = looseStrips * tabletsPerStrip;
        lowStockAlert = lowStockStrips;
        lowStockType = 'strips';
      } else if (quantityMode == 'packets') {
        packagesInStock = int.tryParse(totalPackets) ?? 0;
        looseStrips = 0;
        looseUnits = 0;
        stockQuantity = packagesInStock * stripsPerPacket * tabletsPerStrip;
        lowStockAlert = lowStockPackets;
        lowStockType = this.lowStockType;
      }
    } else if (['syrup', 'drops', 'cream'].contains(medicineType)) {
      if (quantityMode == 'bottles') {
        bottleCount = int.tryParse(this.bottleCount) ?? 0;
        stockQuantity = bottleCount;
        lowStockAlert = lowStockBottles;
        lowStockType = 'bottles';
      } else if (quantityMode == 'levels') {
        levelStatus = this.levelStatus;
        stockQuantity = 1; // Default for level-based
        lowStockAlert = 0;
        lowStockType = 'level';
      }
    }

    final medicine = Medicine(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: medicineName,
      type: medicineType,
      dosage: '$doseAmount ${getDoseUnit()}',
      strength: '',

      // Packaging info
      unitsPerPackage: tabletsPerStrip,
      stripsPerPacket: stripsPerPacket,
      packagesInStock: packagesInStock,
      looseStrips: looseStrips,
      looseUnits: looseUnits,
      quantityMode: quantityMode,
      bottleCount: bottleCount > 0 ? bottleCount : null,
      levelStatus: levelStatus,

      // Low stock
      lowStockAlert: lowStockAlert,
      lowStockType: lowStockType,
      lowStockLevel: lowStockLevel,

      // Schedule
      enableSchedule: enableSchedule,
      doseAmount: doseAmount,
      dosesPerDay: dosesPerDay,
      doseTimes: enableSchedule ? doseTimes : [],

      // Original fields
      stockQuantity: stockQuantity,
      reminderTimes: enableSchedule ? doseTimes : [],
      isActive: true,
      createdAt: DateTime.now(),
    );

    try {
      final medicines = await StorageService.getMedicines();
      medicines.add(medicine);
      await StorageService.saveMedicines(medicines);

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      _showErrorDialog('Error saving medicine: $e');
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void addDoseTime() {
    setState(() {
      doseTimes.add('09:00');
      _selectedTimes.add(TimeOfDay(hour: 9, minute: 0));
    });
  }

  void removeDoseTime(int index) {
    setState(() {
      doseTimes.removeAt(index);
      _selectedTimes.removeAt(index);
    });
  }

  Future<void> selectTime(BuildContext context, int index) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTimes[index],
    );

    if (picked != null) {
      setState(() {
        _selectedTimes[index] = picked;
        doseTimes[index] = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      });
    }
  }

  String getDoseUnit() {
    if (medicineType == 'tablet') return 'tablet(s)';
    if (medicineType == 'syrup') return 'ml';
    if (medicineType == 'drops') return 'drop(s)';
    if (medicineType == 'cream') return 'application(s)';
    return 'dose(s)';
  }

  Widget buildQuantityInput() {
    if (medicineType == 'tablet') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quantity Mode Selection
          const Padding(
            padding: EdgeInsets.only(bottom: 12.0),
            child: Text(
              'Add quantity in:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Column(
            children: [
              _buildRadioTile(
                value: 'tablets',
                label: 'Tablets',
                groupValue: quantityMode,
                onChanged: (value) => setState(() => quantityMode = value!),
              ),
              _buildRadioTile(
                value: 'strips',
                label: 'Strips',
                groupValue: quantityMode,
                onChanged: (value) => setState(() => quantityMode = value!),
              ),
              _buildRadioTile(
                value: 'packets',
                label: 'Packets (Box)',
                groupValue: quantityMode,
                onChanged: (value) => setState(() => quantityMode = value!),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Tablets Mode
          if (quantityMode == 'tablets')
            Container(
              padding: const EdgeInsets.only(left: 16),
              decoration: const BoxDecoration(
                border: Border(left: BorderSide(color: Colors.blue, width: 4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildNumberInput(
                    label: 'How many tablets do you have?',
                    value: totalTablets,
                    onChanged: (value) => setState(() => totalTablets = value),
                    placeholder: '12',
                  ),
                  const SizedBox(height: 16),
                  _buildNumberInput(
                    label: 'Alert me when below:',
                    value: lowStockTablets.toString(),
                    onChanged: (value) => setState(() => lowStockTablets = int.tryParse(value) ?? 5),
                    placeholder: '5',
                  ),
                ],
              ),
            ),

          // Strips Mode
          if (quantityMode == 'strips')
            Container(
              padding: const EdgeInsets.only(left: 16),
              decoration: const BoxDecoration(
                border: Border(left: BorderSide(color: Colors.blue, width: 4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabeledNumberInput(
                    label: '1 strip contains:',
                    value: tabletsPerStrip.toString(),
                    onChanged: (value) => setState(() => tabletsPerStrip = int.tryParse(value) ?? 10),
                    placeholder: '10',
                    unit: 'tablets',
                  ),
                  const SizedBox(height: 16),
                  _buildLabeledNumberInput(
                    label: 'How many strips?',
                    value: totalStrips,
                    onChanged: (value) => setState(() => totalStrips = value),
                    placeholder: '3',
                    unit: 'strips',
                  ),
                  const SizedBox(height: 16),
                  _buildLabeledNumberInput(
                    label: 'Alert me when below:',
                    value: lowStockStrips.toString(),
                    onChanged: (value) => setState(() => lowStockStrips = int.tryParse(value) ?? 1),
                    placeholder: '1',
                    unit: 'strip',
                  ),
                  if (totalStrips.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Total: ${calculateTotal()} tablets',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                ],
              ),
            ),

          // Packets Mode
          if (quantityMode == 'packets')
            Container(
              padding: const EdgeInsets.only(left: 16),
              decoration: const BoxDecoration(
                border: Border(left: BorderSide(color: Colors.blue, width: 4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '1 packet contains:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildLabeledNumberInput(
                    label: '',
                    value: stripsPerPacket.toString(),
                    onChanged: (value) => setState(() => stripsPerPacket = int.tryParse(value) ?? 5),
                    placeholder: '5',
                    unit: 'strips',
                  ),
                  const SizedBox(height: 8),
                  _buildLabeledNumberInput(
                    label: '',
                    value: tabletsPerStrip.toString(),
                    onChanged: (value) => setState(() => tabletsPerStrip = int.tryParse(value) ?? 10),
                    placeholder: '10',
                    unit: 'tablets per strip',
                  ),
                  const SizedBox(height: 16),
                  _buildLabeledNumberInput(
                    label: 'How many packets?',
                    value: totalPackets,
                    onChanged: (value) => setState(() => totalPackets = value),
                    placeholder: '1',
                    unit: 'packet',
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Alert me when:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildRadioTileWithNumber(
                    value: 'packets',
                    label: 'packet left',
                    numberValue: lowStockPackets.toString(),
                    onNumberChanged: (value) => setState(() => lowStockPackets = int.tryParse(value) ?? 1),
                    groupValue: lowStockType,
                    onRadioChanged: (value) => setState(() => lowStockType = value!),
                  ),
                  _buildRadioTileWithNumber(
                    value: 'strips',
                    label: 'strip left',
                    numberValue: lowStockStrips.toString(),
                    onNumberChanged: (value) => setState(() => lowStockStrips = int.tryParse(value) ?? 1),
                    groupValue: lowStockType,
                    onRadioChanged: (value) => setState(() => lowStockType = value!),
                  ),
                  if (totalPackets.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Total: ${calculateTotal()} tablets',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      );
    }

    // Syrup, Drops, Cream/Ointment
    if (['syrup', 'drops', 'cream'].contains(medicineType)) {
      final containerLabel = medicineType == 'cream' ? 'Tubes' : 'Bottles';
      final containerLabelSingular = medicineType == 'cream' ? 'tube' : 'bottle';

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quantity Mode Selection
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Text(
              'Track ${medicineType} by:',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Column(
            children: [
              _buildRadioTile(
                value: 'bottles',
                label: containerLabel,
                groupValue: quantityMode,
                onChanged: (value) => setState(() => quantityMode = value!),
              ),
              _buildRadioTile(
                value: 'levels',
                label: 'Levels',
                groupValue: quantityMode,
                onChanged: (value) => setState(() => quantityMode = value!),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Bottle-Based
          if (quantityMode == 'bottles')
            Container(
              padding: const EdgeInsets.only(left: 16),
              decoration: const BoxDecoration(
                border: Border(left: BorderSide(color: Colors.purple, width: 4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabeledNumberInput(
                    label: 'How many ${containerLabel.toLowerCase()}?',
                    value: bottleCount,
                    onChanged: (value) => setState(() => bottleCount = value),
                    placeholder: '2',
                    unit: containerLabel.toLowerCase(),
                  ),
                  const SizedBox(height: 16),
                  _buildLabeledNumberInput(
                    label: 'Alert me when:',
                    value: lowStockBottles.toString(),
                    onChanged: (value) => setState(() => lowStockBottles = int.tryParse(value) ?? 1),
                    placeholder: '1',
                    unit: '$containerLabelSingular left',
                  ),
                ],
              ),
            ),

          // Level-Based
          if (quantityMode == 'levels')
            Container(
              padding: const EdgeInsets.only(left: 16),
              decoration: const BoxDecoration(
                border: Border(left: BorderSide(color: Colors.purple, width: 4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'How much is left?',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...['full', 'half', 'less-than-half', 'almost-empty'].map((level) {
                    final labels = {
                      'full': {'label': 'Full', 'emoji': '🟢'},
                      'half': {'label': 'Half', 'emoji': '🟡'},
                      'less-than-half': {'label': 'Less than half', 'emoji': '🟠'},
                      'almost-empty': {'label': 'Almost empty', 'emoji': '🔴'},
                    };
                    return _buildRadioTile(
                      value: level,
                      label: '${labels[level]!['emoji']} ${labels[level]!['label']}',
                      groupValue: levelStatus,
                      onChanged: (value) => setState(() => levelStatus = value!),
                    );
                  }).toList(),
                  const SizedBox(height: 16),
                  const Text(
                    'Alert me when:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...['half', 'less-than-half', 'almost-empty'].map((level) {
                    final labels = {
                      'half': {'label': 'Half', 'emoji': '🟡'},
                      'less-than-half': {'label': 'Less than half', 'emoji': '🟠'},
                      'almost-empty': {'label': 'Almost empty', 'emoji': '🔴'},
                    };
                    return _buildRadioTile(
                      value: level,
                      label: '${labels[level]!['emoji']} ${labels[level]!['label']}',
                      groupValue: lowStockLevel,
                      onChanged: (value) => setState(() => lowStockLevel = value!),
                    );
                  }).toList(),
                ],
              ),
            ),
        ],
      );
    }

    return const SizedBox();
  }

  Widget _buildRadioTile({
    required String value,
    required String label,
    required String groupValue,
    required ValueChanged<String?> onChanged,
  }) {
    return RadioListTile<String>(
      value: value,
      groupValue: groupValue,
      onChanged: onChanged,
      title: Text(
        label,
        style: TextStyle(
          fontSize: _getResponsiveFontSize(14),
        ),
      ),
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
    );
  }

  Widget _buildNumberInput({
    required String label,
    required String value,
    required ValueChanged<String> onChanged,
    required String placeholder,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: _getResponsiveFontSize(14),
            fontWeight: FontWeight.w500,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: TextEditingController(text: value),
          onChanged: onChanged,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: placeholder,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.blue, width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: _getResponsiveValue(12, 14, 16),
            ),
          ),
          style: TextStyle(fontSize: _getResponsiveFontSize(16)),
        ),
      ],
    );
  }

  Widget _buildLabeledNumberInput({
    required String label,
    required String value,
    required ValueChanged<String> onChanged,
    required String placeholder,
    required String unit,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Text(
              label,
              style: TextStyle(
                fontSize: _getResponsiveFontSize(14),
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: TextEditingController(text: value),
                onChanged: onChanged,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: placeholder,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.blue, width: 2),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: _getResponsiveValue(12, 14, 16),
                  ),
                ),
                style: TextStyle(fontSize: _getResponsiveFontSize(16)),
              ),
            ),
            SizedBox(width: _getResponsiveValue(8, 12, 16)),
            Flexible(
              child: Text(
                unit,
                style: TextStyle(
                  fontSize: _getResponsiveFontSize(14),
                  color: Colors.grey,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRadioTileWithNumber({
    required String value,
    required String label,
    required String numberValue,
    required ValueChanged<String> onNumberChanged,
    required String groupValue,
    required ValueChanged<String?> onRadioChanged,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmallScreen = constraints.maxWidth < 400;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Radio<String>(
                  value: value,
                  groupValue: groupValue,
                  onChanged: onRadioChanged,
                ),
                SizedBox(
                  width: isSmallScreen ? 50 : 60,
                  child: TextField(
                    controller: TextEditingController(text: numberValue),
                    onChanged: onNumberChanged,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: Colors.grey),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: isSmallScreen ? 6 : 8,
                      ),
                    ),
                    style: TextStyle(fontSize: _getResponsiveFontSize(14)),
                  ),
                ),
                SizedBox(width: isSmallScreen ? 6 : 8),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: _getResponsiveFontSize(14),
                      color: Colors.grey,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (isSmallScreen) const SizedBox(height: 8),
          ],
        );
      },
    );
  }

  // Responsive helper methods
  double _getResponsiveFontSize(double baseSize) {
    final screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 350) {
      return baseSize * 0.85; // Very small screens
    } else if (screenWidth < 400) {
      return baseSize * 0.9; // Small screens
    } else if (screenWidth < 600) {
      return baseSize; // Medium screens (default)
    } else if (screenWidth < 900) {
      return baseSize * 1.1; // Tablets
    } else {
      return baseSize * 1.2; // Large tablets/desktop
    }
  }

  double _getResponsiveValue(double small, double medium, double large) {
    final screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 400) {
      return small; // Small screens
    } else if (screenWidth < 600) {
      return medium; // Medium screens
    } else {
      return large; // Large screens
    }
  }

  int _getGridCrossAxisCount() {
    final screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 350) {
      return 2; // Keep 2 columns even on very small screens
    } else if (screenWidth < 600) {
      return 2; // Mobile: 2 columns
    } else if (screenWidth < 900) {
      return 4; // Tablet: 4 columns
    } else {
      return 4; // Desktop: 4 columns
    }
  }

  double _getGridChildAspectRatio() {
    final screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 350) {
      return 1.4; // Taller on small screens
    } else if (screenWidth < 400) {
      return 1.3;
    } else if (screenWidth < 600) {
      return 1.2; // Mobile default
    } else {
      return 1.1; // Wider on larger screens
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenWidth < 400;
    final isTablet = screenWidth >= 600;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Add Medicine',
          style: TextStyle(fontSize: _getResponsiveFontSize(18)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(
            isSmallScreen ? 12.0 : isTablet ? 24.0 : 16.0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Medicine Name
              Container(
                padding: EdgeInsets.all(isSmallScreen ? 16.0 : 20.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Medicine Name',
                      style: TextStyle(
                        fontSize: _getResponsiveFontSize(14),
                        fontWeight: FontWeight.w500,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: TextEditingController(text: medicineName),
                      onChanged: (value) => setState(() => medicineName = value),
                      decoration: InputDecoration(
                        hintText: 'e.g., Panadol',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Colors.blue, width: 2),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: isSmallScreen ? 12.0 : 14.0,
                        ),
                      ),
                      style: TextStyle(fontSize: _getResponsiveFontSize(18)),
                    ),
                  ],
                ),
              ),
              SizedBox(height: isSmallScreen ? 16.0 : 20.0),

              // Medicine Type
              Container(
                padding: EdgeInsets.all(isSmallScreen ? 16.0 : 20.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Medicine Type',
                      style: TextStyle(
                        fontSize: _getResponsiveFontSize(18),
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: _getGridCrossAxisCount(),
                        crossAxisSpacing: isSmallScreen ? 8.0 : 12.0,
                        mainAxisSpacing: isSmallScreen ? 8.0 : 12.0,
                        childAspectRatio: _getGridChildAspectRatio(),
                      ),
                      itemCount: medicineTypes.length,
                      itemBuilder: (context, index) {
                        final type = medicineTypes[index];
                        final isSelected = medicineType == type['id'];
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              medicineType = type['id'];
                              quantityMode = '';
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.blue.shade50
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.blue
                                    : Colors.grey.shade200,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  type['emoji']!,
                                  style: TextStyle(
                                    fontSize: isSmallScreen ? 24.0 : 32.0,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  type['label']!,
                                  style: TextStyle(
                                    fontSize: _getResponsiveFontSize(12),
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: isSmallScreen ? 16.0 : 20.0),

              // Quantity & Low Stock
              if (medicineType.isNotEmpty)
                Container(
                  padding: EdgeInsets.all(isSmallScreen ? 16.0 : 20.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '📦 ',
                            style: TextStyle(fontSize: _getResponsiveFontSize(18)),
                          ),
                          Expanded(
                            child: Text(
                              'Quantity & Low-Stock Setup',
                              style: TextStyle(
                                fontSize: _getResponsiveFontSize(18),
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      buildQuantityInput(),
                    ],
                  ),
                ),

              // Daily Dosage Section
              if (medicineType.isNotEmpty && quantityMode.isNotEmpty)
                Container(
                  margin: EdgeInsets.only(
                    top: isSmallScreen ? 16.0 : 20.0,
                  ),
                  padding: EdgeInsets.all(isSmallScreen ? 16.0 : 20.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Row(
                              children: [
                                Text(
                                  '⏰ ',
                                  style: TextStyle(
                                    fontSize: _getResponsiveFontSize(18),
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    'Daily Dosage Schedule',
                                    style: TextStyle(
                                      fontSize: _getResponsiveFontSize(18),
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: enableSchedule,
                            onChanged: (value) =>
                                setState(() => enableSchedule = value),
                            activeColor: Colors.blue,
                          ),
                        ],
                      ),
                      if (enableSchedule) ...[
                        SizedBox(height: isSmallScreen ? 16.0 : 20.0),
                        // Dose Amount
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Set Daily Dose:',
                              style: TextStyle(
                                fontSize: _getResponsiveFontSize(14),
                                fontWeight: FontWeight.w500,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                SizedBox(
                                  width: isSmallScreen ? 70.0 : 80.0,
                                  child: TextField(
                                    controller:
                                    TextEditingController(text: doseAmount),
                                    onChanged: (value) =>
                                        setState(() => doseAmount = value),
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide:
                                        const BorderSide(color: Colors.grey),
                                      ),
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: isSmallScreen ? 10.0 : 12.0,
                                      ),
                                    ),
                                    textAlign: TextAlign.center,
                                    style:
                                    TextStyle(fontSize: _getResponsiveFontSize(14)),
                                  ),
                                ),
                                SizedBox(width: isSmallScreen ? 8.0 : 12.0),
                                Flexible(
                                  child: Text(
                                    '${getDoseUnit()} per intake',
                                    style: TextStyle(
                                      fontSize: _getResponsiveFontSize(14),
                                      color: Colors.grey,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: isSmallScreen ? 16.0 : 20.0),
                        // Doses Per Day
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Doses per Day:',
                              style: TextStyle(
                                fontSize: _getResponsiveFontSize(14),
                                fontWeight: FontWeight.w500,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: isSmallScreen ? 70.0 : 80.0,
                              child: TextField(
                                controller:
                                TextEditingController(text: dosesPerDay),
                                onChanged: (value) =>
                                    setState(() => dosesPerDay = value),
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide:
                                    const BorderSide(color: Colors.grey),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: isSmallScreen ? 10.0 : 12.0,
                                  ),
                                ),
                                textAlign: TextAlign.center,
                                style:
                                TextStyle(fontSize: _getResponsiveFontSize(14)),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: isSmallScreen ? 16.0 : 20.0),
                        // Preferred Times
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Preferred Times:',
                              style: TextStyle(
                                fontSize: _getResponsiveFontSize(14),
                                fontWeight: FontWeight.w500,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Column(
                              children: List.generate(
                                doseTimes.length,
                                    (index) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12.0),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () =>
                                              selectTime(context, index),
                                          style: OutlinedButton.styleFrom(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 16,
                                              vertical: isSmallScreen ? 10.0 : 12.0,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                              BorderRadius.circular(12),
                                            ),
                                            side: const BorderSide(
                                              color: Colors.grey,
                                            ),
                                          ),
                                          child: Text(
                                            doseTimes[index],
                                            style: TextStyle(
                                              fontSize: _getResponsiveFontSize(16),
                                              color: Colors.black,
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (doseTimes.length > 1)
                                        IconButton(
                                          onPressed: () =>
                                              removeDoseTime(index),
                                          icon: Icon(
                                            Icons.close,
                                            size: isSmallScreen ? 20.0 : 24.0,
                                            color: Colors.red,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            if (doseTimes.length < 10)
                              OutlinedButton.icon(
                                onPressed: addDoseTime,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.blue,
                                  side: const BorderSide(color: Colors.blue),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: Icon(
                                  Icons.add,
                                  size: isSmallScreen ? 18.0 : 20.0,
                                ),
                                label: Text(
                                  'Add Time',
                                  style: TextStyle(
                                    fontSize: _getResponsiveFontSize(14),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: isSmallScreen ? 16.0 : 20.0),
                        // Quick Info
                        Container(
                          padding: EdgeInsets.all(isSmallScreen ? 12.0 : 16.0),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: RichText(
                            text: TextSpan(
                              style: TextStyle(
                                fontSize: _getResponsiveFontSize(14),
                                color: const Color(0xFF1565C0),
                              ),
                              children: [
                                const TextSpan(text: '💡 You\'ll take '),
                                TextSpan(
                                  text: '$doseAmount ${getDoseUnit()}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const TextSpan(text: ' at '),
                                TextSpan(
                                  text: '${doseTimes.length} time(s)',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const TextSpan(text: ' daily'),
                                if (doseTimes.isNotEmpty)
                                  TextSpan(
                                    text: ' (${doseTimes.join(', ')})',
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ] else
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            'Enable reminders to set up your daily dosage schedule',
                            style: TextStyle(
                              fontSize: _getResponsiveFontSize(14),
                              color: Colors.grey,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

              // Save Button
              if (medicineType.isNotEmpty && quantityMode.isNotEmpty)
                Container(
                  margin: EdgeInsets.only(
                    top: isSmallScreen ? 16.0 : 20.0,
                    bottom: isSmallScreen ? 20.0 : 40.0,
                  ),
                  child: ElevatedButton(
                    onPressed: handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: isSmallScreen ? 24.0 : 32.0,
                        vertical: isSmallScreen ? 16.0 : 20.0,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 8,
                      shadowColor: Colors.blue.withOpacity(0.3),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.save,
                          size: isSmallScreen ? 20.0 : 24.0,
                        ),
                        SizedBox(width: isSmallScreen ? 8.0 : 12.0),
                        Text(
                          'Save Medicine',
                          style: TextStyle(
                            fontSize: _getResponsiveFontSize(18),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              SizedBox(height: isSmallScreen ? 20.0 : 40.0), // Added extra padding at bottom
            ],
          ),
        ),
      ),
    );
  }
}