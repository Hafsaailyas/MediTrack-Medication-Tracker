// screens/EditMedicineScreen.dart - FIXED VERSION
import 'package:flutter/material.dart';
import '../Models/Medicine.dart';
import '../Service/StorageService.dart';
import 'package:intl/intl.dart';

class EditMedicineScreen extends StatefulWidget {
  final Medicine medicine;

  const EditMedicineScreen({Key? key, required this.medicine}) : super(key: key);

  @override
  State<EditMedicineScreen> createState() => _EditMedicineScreenState();
}

class _EditMedicineScreenState extends State<EditMedicineScreen> {
  late String medicineName;
  late String medicineType;
  late String quantityMode;

  // Tablet/Capsule states
  late int tabletsPerStrip;
  late int stripsPerPacket;
  late String totalTablets;
  late String totalStrips;
  late String totalPackets;
  late int lowStockTablets;
  late int lowStockStrips;
  late int lowStockPackets;
  late String lowStockType;

  // Syrup/Drops/Cream states
  late String bottleCount;
  late String levelStatus;
  late int lowStockBottles;
  late String lowStockLevel;

  // Dosage/Schedule states
  late bool enableSchedule;
  late String doseAmount;
  late String dosesPerDay;
  late List<String> doseTimes;
  final List<TimeOfDay> _selectedTimes = [];

  final List<Map<String, dynamic>> medicineTypes = [
    {'id': 'tablet', 'emoji': '💊', 'label': 'Tablet / Capsule'},
    {'id': 'syrup', 'emoji': '🧴', 'label': 'Syrup'},
    {'id': 'drops', 'emoji': '💧', 'label': 'Drops'},
    {'id': 'cream', 'emoji': '🧴', 'label': 'Cream / Ointment'},
  ];

  @override
  void initState() {
    super.initState();
    _initializeFromMedicine();
  }

  void _initializeFromMedicine() {
    final medicine = widget.medicine;

    medicineName = medicine.name;
    medicineType = medicine.type;
    quantityMode = medicine.quantityMode;

    // Initialize packaging defaults
    tabletsPerStrip = 10;
    stripsPerPacket = 5;
    totalTablets = '';
    totalStrips = '';
    totalPackets = '';
    lowStockTablets = 5;
    lowStockStrips = 1;
    lowStockPackets = 1;
    lowStockType = 'packets';

    // Initialize liquid defaults
    bottleCount = '';
    levelStatus = 'full';
    lowStockBottles = 1;
    lowStockLevel = 'almost-empty';

    // Extract dose amount from dosage string (e.g., "2 tablet(s)")
    final dosageMatch = RegExp(r'(\d+)').firstMatch(medicine.dosage);
    doseAmount = dosageMatch != null ? dosageMatch.group(1)! : '1';

    // Set dose times
    doseTimes = List.from(medicine.doseTimes);
    _selectedTimes.clear();
    for (var timeStr in medicine.doseTimes) {
      final parts = timeStr.split(':');
      if (parts.length == 2) {
        _selectedTimes.add(TimeOfDay(
          hour: int.parse(parts[0]),
          minute: int.parse(parts[1]),
        ));
      }
    }

    enableSchedule = medicine.enableSchedule;

    // Initialize dosesPerDay from medicine
    dosesPerDay = medicine.dosesPerDay.isNotEmpty ? medicine.dosesPerDay : doseTimes.length.toString();

    // Initialize based on medicine type and quantity mode
    if (medicineType == 'tablet') {
      tabletsPerStrip = medicine.unitsPerPackage;
      stripsPerPacket = medicine.stripsPerPacket;

      // Set low stock values based on medicine data
      if (medicine.lowStockType == 'tablets') {
        lowStockTablets = medicine.lowStockAlert;
      } else if (medicine.lowStockType == 'strips') {
        lowStockStrips = medicine.lowStockAlert;
      } else if (medicine.lowStockType == 'packets') {
        lowStockPackets = medicine.lowStockAlert;
      }
      lowStockType = medicine.lowStockType;

      if (quantityMode == 'tablets') {
        totalTablets = medicine.looseUnits.toString();
        totalStrips = '';
        totalPackets = '';
      } else if (quantityMode == 'strips') {
        totalTablets = '';
        totalStrips = medicine.looseStrips.toString();
        totalPackets = '';
      } else if (quantityMode == 'packets') {
        totalTablets = '';
        totalStrips = '';
        totalPackets = medicine.packagesInStock.toString();
      }
    } else if (['syrup', 'drops', 'cream'].contains(medicineType)) {
      bottleCount = medicine.bottleCount?.toString() ?? '';
      levelStatus = medicine.levelStatus ?? 'full';
      lowStockBottles = medicine.lowStockAlert;
      lowStockLevel = medicine.lowStockLevel ?? 'almost-empty';
    }
  }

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

    // Calculate packaging values
    int packagesInStock = 0;
    int looseStrips = 0;
    int looseUnits = 0;
    int? bottleCount;
    String? levelStatus;
    int stockQuantity = 0;
    int lowStockAlert = 0;
    String lowStockType = 'tablets';
    String lowStockLevel = 'almost-empty';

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
        stockQuantity = 1;
        lowStockAlert = 0;
        lowStockType = 'level';
        lowStockLevel = this.lowStockLevel;
      }
    }

    final updatedMedicine = Medicine(
      id: widget.medicine.id,
      name: medicineName,
      type: medicineType,
      dosage: '$doseAmount ${getDoseUnit()}',
      strength: widget.medicine.strength,

      // Packaging info
      unitsPerPackage: tabletsPerStrip,
      stripsPerPacket: stripsPerPacket,
      packagesInStock: packagesInStock,
      looseStrips: looseStrips,
      looseUnits: looseUnits,
      quantityMode: quantityMode,
      bottleCount: bottleCount,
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
      isActive: widget.medicine.isActive,
      createdAt: widget.medicine.createdAt,
      expiryDate: widget.medicine.expiryDate,
      batchNumber: widget.medicine.batchNumber,
      allowExtraDoses: widget.medicine.allowExtraDoses,
      maxDailyDose: int.tryParse(doseAmount) ?? 1,
      weeklySchedule: widget.medicine.weeklySchedule,
    );

    try {
      final medicines = await StorageService.getMedicines();
      final index = medicines.indexWhere((m) => m.id == widget.medicine.id);
      if (index != -1) {
        medicines[index] = updatedMedicine;
        await StorageService.saveMedicines(medicines);

        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Medicine updated successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      _showErrorDialog('Error updating medicine: $e');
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

  Future<void> _confirmDelete() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Medicine'),
        content: const Text('Are you sure you want to delete this medicine? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (result == true) {
      await _deleteMedicine();
    }
  }

  Future<void> _deleteMedicine() async {
    try {
      final medicines = await StorageService.getMedicines();
      medicines.removeWhere((m) => m.id == widget.medicine.id);
      await StorageService.saveMedicines(medicines);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Medicine deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      _showErrorDialog('Error deleting medicine: $e');
    }
  }

  void addDoseTime() {
    setState(() {
      doseTimes.add('09:00');
      _selectedTimes.add(const TimeOfDay(hour: 9, minute: 0));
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
          const Padding(
            padding: EdgeInsets.only(bottom: 12.0),
            child: Text(
              'Quantity in:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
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
          const SizedBox(height: 20),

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
                    label: 'How many tablets?',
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
          const SizedBox(height: 20),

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
                  }),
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
                  }),
                ],
              ),
            ),
        ],
      );
    }

    return const SizedBox.shrink();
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
      title: Text(label),
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      dense: true,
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
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: TextEditingController(text: value)..selection = TextSelection.fromPosition(TextPosition(offset: value.length)),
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
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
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
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextField(
                controller: TextEditingController(text: value)..selection = TextSelection.fromPosition(TextPosition(offset: value.length)),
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
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: Text(
                unit,
                style: const TextStyle(color: Colors.grey),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Radio<String>(
            value: value,
            groupValue: groupValue,
            onChanged: onRadioChanged,
          ),
          SizedBox(
            width: 60,
            child: TextField(
              controller: TextEditingController(text: numberValue)..selection = TextSelection.fromPosition(TextPosition(offset: numberValue.length)),
              onChanged: onNumberChanged,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  int _getGridCrossAxisCount(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600) return 4;
    if (screenWidth > 400) return 2;
    return 2;
  }

  double _getChildAspectRatio(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600) return 1.5;
    return 1.2;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isLargeScreen = screenWidth > 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Medicine'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: _confirmDelete,
            tooltip: 'Delete Medicine',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isSmallScreen ? 12 : 16,
            vertical: isSmallScreen ? 8 : 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Medicine Name
              Container(
                padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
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
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Medicine Name',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: TextEditingController(text: medicineName)..selection = TextSelection.fromPosition(TextPosition(offset: medicineName.length)),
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
                          vertical: isSmallScreen ? 12 : 14,
                        ),
                      ),
                      style: TextStyle(fontSize: isSmallScreen ? 16 : 18),
                    ),
                  ],
                ),
              ),
              SizedBox(height: isSmallScreen ? 16 : 20),

              // Medicine Type
              Container(
                padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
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
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Medicine Type',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: _getGridCrossAxisCount(context),
                        crossAxisSpacing: isSmallScreen ? 8 : 12,
                        mainAxisSpacing: isSmallScreen ? 8 : 12,
                        childAspectRatio: _getChildAspectRatio(context),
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
                              color: isSelected ? Colors.blue.shade50 : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected ? Colors.blue : Colors.grey.shade200,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  type['emoji']!,
                                  style: TextStyle(fontSize: isLargeScreen ? 36 : 32),
                                ),
                                const SizedBox(height: 8),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: Text(
                                    type['label']!,
                                    style: TextStyle(
                                      fontSize: isSmallScreen ? 12 : 14,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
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
              SizedBox(height: isSmallScreen ? 16 : 20),

              // Quantity & Low Stock
              if (medicineType.isNotEmpty)
                Container(
                  padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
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
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('📦 ', style: TextStyle(fontSize: 20)),
                          Flexible(
                            child: Text(
                              'Quantity & Low-Stock Setup',
                              style: TextStyle(
                                fontSize: isSmallScreen ? 18 : 20,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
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
                  margin: EdgeInsets.only(top: isSmallScreen ? 16 : 20),
                  padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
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
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('⏰ ', style: TextStyle(fontSize: 20)),
                                Flexible(
                                  child: Text(
                                    'Daily Dosage Schedule',
                                    style: TextStyle(
                                      fontSize: isSmallScreen ? 18 : 20,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: enableSchedule,
                            onChanged: (value) => setState(() => enableSchedule = value),
                            activeColor: Colors.blue,
                          ),
                        ],
                      ),
                      if (enableSchedule) ...[
                        SizedBox(height: isSmallScreen ? 16 : 20),
                        // Dose Amount
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Set Daily Dose:',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                SizedBox(
                                  width: isSmallScreen ? 70 : 80,
                                  child: TextField(
                                    controller: TextEditingController(text: doseAmount)..selection = TextSelection.fromPosition(TextPosition(offset: doseAmount.length)),
                                    onChanged: (value) => setState(() => doseAmount = value),
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(color: Colors.grey),
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Flexible(
                                  child: Text(
                                    '${getDoseUnit()} per intake',
                                    style: const TextStyle(color: Colors.grey),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: isSmallScreen ? 16 : 20),
                        // Doses Per Day
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Doses per Day:',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                SizedBox(
                                  width: isSmallScreen ? 70 : 80,
                                  child: TextField(
                                    controller: TextEditingController(text: dosesPerDay)..selection = TextSelection.fromPosition(TextPosition(offset: dosesPerDay.length)),
                                    onChanged: (value) => setState(() => dosesPerDay = value),
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(color: Colors.grey),
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Flexible(
                                  child: Text(
                                    'times per day',
                                    style: const TextStyle(color: Colors.grey),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: isSmallScreen ? 16 : 20),
                        // Preferred Times
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Preferred Times:',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...List.generate(
                              doseTimes.length,
                                  (index) => Padding(
                                padding: EdgeInsets.only(bottom: isSmallScreen ? 8 : 12),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () => selectTime(context, index),
                                        style: OutlinedButton.styleFrom(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: isSmallScreen ? 12 : 16,
                                            vertical: isSmallScreen ? 10 : 12,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          side: const BorderSide(color: Colors.grey),
                                        ),
                                        child: Text(
                                          doseTimes[index],
                                          style: TextStyle(
                                            fontSize: isSmallScreen ? 14 : 16,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (doseTimes.length > 1)
                                      IconButton(
                                        onPressed: () => removeDoseTime(index),
                                        icon: Icon(
                                          Icons.close,
                                          color: Colors.red,
                                          size: isSmallScreen ? 20 : 24,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            if (doseTimes.length < 10)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: OutlinedButton.icon(
                                  onPressed: addDoseTime,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.blue,
                                    side: const BorderSide(color: Colors.blue),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    minimumSize: Size(
                                      isSmallScreen ? double.infinity : 0,
                                      isSmallScreen ? 40 : 48,
                                    ),
                                  ),
                                  icon: Icon(Icons.add, size: isSmallScreen ? 18 : 20),
                                  label: const Text('Add Time'),
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: isSmallScreen ? 16 : 20),
                        // Quick Info
                        Container(
                          padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: RichText(
                            text: TextSpan(
                              style: TextStyle(
                                fontSize: isSmallScreen ? 13 : 14,
                                color: const Color(0xFF1565C0),
                              ),
                              children: [
                                const TextSpan(text: '💡 You\'ll take '),
                                TextSpan(
                                  text: '$doseAmount ${getDoseUnit()}',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const TextSpan(text: ' at '),
                                TextSpan(
                                  text: '${doseTimes.length} time(s)',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const TextSpan(text: ' daily'),
                                if (doseTimes.isNotEmpty)
                                  TextSpan(text: ' (${doseTimes.join(', ')})'),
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
                              fontSize: isSmallScreen ? 13 : 14,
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
                    top: isSmallScreen ? 16 : 20,
                    bottom: isSmallScreen ? 20 : 40,
                  ),
                  child: ElevatedButton(
                    onPressed: handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: isSmallScreen ? 24 : 32,
                        vertical: isSmallScreen ? 16 : 20,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 8,
                      shadowColor: Colors.blue.withOpacity(0.3),
                      minimumSize: const Size(double.infinity, 0),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.save, size: isSmallScreen ? 20 : 24),
                        SizedBox(width: isSmallScreen ? 8 : 12),
                        Text(
                          'Update Medicine',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 16 : 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}