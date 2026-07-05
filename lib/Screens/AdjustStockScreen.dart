// screens/AdjustStockScreen.dart
import 'package:flutter/material.dart';
import '../Models/Medicine.dart';
import '../Service/StorageService.dart';

class AdjustStockScreen extends StatefulWidget {
  final Medicine medicine;

  const AdjustStockScreen({Key? key, required this.medicine}) : super(key: key);

  @override
  State<AdjustStockScreen> createState() => _AdjustStockScreenState();
}

class _AdjustStockScreenState extends State<AdjustStockScreen> {
  late Medicine _medicine;

  // For tablets
  int _packets = 0;
  int _strips = 0;
  int _tablets = 0;

  // For bottles/levels
  int _bottles = 0;
  String? _selectedLevel;

  @override
  void initState() {
    super.initState();
    _medicine = widget.medicine;
    _initializeValues();
  }

  void _initializeValues() {
    if (_medicine.type == 'tablet') {
      _packets = _medicine.packagesInStock;
      _strips = _medicine.looseStrips;
      _tablets = _medicine.looseUnits;
    } else if (['syrup', 'drops', 'cream'].contains(_medicine.type)) {
      if (_medicine.quantityMode == 'bottles') {
        _bottles = _medicine.bottleCount ?? 0;
      } else if (_medicine.quantityMode == 'levels') {
        _selectedLevel = _medicine.levelStatus;
      }
    }
  }

  Future<void> _saveAdjustment() async {
    final updatedMedicine = _medicine.copyWith(
      packagesInStock: _packets,
      looseStrips: _strips,
      looseUnits: _tablets,
      bottleCount: _bottles > 0 ? _bottles : null,
      levelStatus: _selectedLevel,
    );

    final medicines = await StorageService.getMedicines();
    final index = medicines.indexWhere((m) => m.id == _medicine.id);
    if (index != -1) {
      medicines[index] = updatedMedicine;
      await StorageService.saveMedicines(medicines);
    }

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  // Responsive layout helper
  bool get _isLargeScreen {
    final screenWidth = MediaQuery.of(context).size.width;
    return screenWidth > 600; // Tablet and larger screens
  }

  bool get _isVeryLargeScreen {
    final screenWidth = MediaQuery.of(context).size.width;
    return screenWidth > 900; // Desktop and very large tablets
  }

  double get _horizontalPadding {
    if (_isVeryLargeScreen) return 48;
    if (_isLargeScreen) return 32;
    return 16;
  }

  double get _verticalPadding {
    if (_isVeryLargeScreen) return 32;
    if (_isLargeScreen) return 24;
    return 16;
  }

  Widget _buildTabletAdjustment() {
    final totalTablets = _packets * _medicine.stripsPerPacket * _medicine.unitsPerPackage +
        _strips * _medicine.unitsPerPackage +
        _tablets;

    if (_isLargeScreen) {
      // Tablet/Desktop layout
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Adjust Stock',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),

          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Counters Section
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Packets
                      _buildCounterRow(
                        label: 'Packets (Boxes)',
                        value: _packets,
                        onIncrement: () => setState(() => _packets++),
                        onDecrement: () => setState(() => _packets = _packets > 0 ? _packets - 1 : 0),
                        helpText: '1 packet = ${_medicine.stripsPerPacket} strips = ${_medicine.stripsPerPacket * _medicine.unitsPerPackage} tablets',
                        isLargeScreen: _isLargeScreen,
                      ),

                      const SizedBox(height: 20),

                      // Strips
                      _buildCounterRow(
                        label: 'Loose Strips',
                        value: _strips,
                        onIncrement: () => setState(() => _strips++),
                        onDecrement: () => setState(() => _strips = _strips > 0 ? _strips - 1 : 0),
                        helpText: '1 strip = ${_medicine.unitsPerPackage} tablets',
                        isLargeScreen: _isLargeScreen,
                      ),

                      const SizedBox(height: 20),

                      // Tablets
                      _buildCounterRow(
                        label: 'Loose Tablets',
                        value: _tablets,
                        onIncrement: () => setState(() => _tablets++),
                        onDecrement: () => setState(() => _tablets = _tablets > 0 ? _tablets - 1 : 0),
                        helpText: 'Individual tablets',
                        isLargeScreen: _isLargeScreen,
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 32),

                // Summary Section
                Container(
                  width: _isVeryLargeScreen ? 300 : 250,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.blue.shade100, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Stock Summary',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildSummaryRow('Packets:', '$_packets'),
                      _buildSummaryRow('Loose Strips:', '$_strips'),
                      _buildSummaryRow('Loose Tablets:', '$_tablets'),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 16),
                      Text(
                        'Total Tablets:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      Text(
                        '$totalTablets',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    } else {
      // Mobile layout
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Adjust Stock',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Packets
          _buildCounterRow(
            label: 'Packets (Boxes)',
            value: _packets,
            onIncrement: () => setState(() => _packets++),
            onDecrement: () => setState(() => _packets = _packets > 0 ? _packets - 1 : 0),
            helpText: '1 packet = ${_medicine.stripsPerPacket} strips = ${_medicine.stripsPerPacket * _medicine.unitsPerPackage} tablets',
            isLargeScreen: _isLargeScreen,
          ),

          const SizedBox(height: 16),

          // Strips
          _buildCounterRow(
            label: 'Loose Strips',
            value: _strips,
            onIncrement: () => setState(() => _strips++),
            onDecrement: () => setState(() => _strips = _strips > 0 ? _strips - 1 : 0),
            helpText: '1 strip = ${_medicine.unitsPerPackage} tablets',
            isLargeScreen: _isLargeScreen,
          ),

          const SizedBox(height: 16),

          // Tablets
          _buildCounterRow(
            label: 'Loose Tablets',
            value: _tablets,
            onIncrement: () => setState(() => _tablets++),
            onDecrement: () => setState(() => _tablets = _tablets > 0 ? _tablets - 1 : 0),
            helpText: 'Individual tablets',
            isLargeScreen: _isLargeScreen,
          ),

          const SizedBox(height: 24),

          // Summary
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Stock Summary',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text('Packets: $_packets'),
                Text('Loose Strips: $_strips'),
                Text('Loose Tablets: $_tablets'),
                const SizedBox(height: 12),
                Text(
                  'Total: $totalTablets tablets',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      );
    }
  }

  Widget _buildBottleAdjustment() {
    final label = _medicine.type == 'cream' ? 'Tubes' : 'Bottles';
    final singularLabel = _medicine.type == 'cream' ? 'tube' : 'bottle';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Adjust Stock',
          style: TextStyle(
            fontSize: _isLargeScreen ? 20 : 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: _isLargeScreen ? 24 : 16),

        if (_isLargeScreen) ...[
          Center(
            child: Container(
              constraints: BoxConstraints(maxWidth: 400),
              child: _buildCounterRow(
                label: label,
                value: _bottles,
                onIncrement: () => setState(() => _bottles++),
                onDecrement: () => setState(() => _bottles = _bottles > 0 ? _bottles - 1 : 0),
                isLargeScreen: _isLargeScreen,
              ),
            ),
          ),
        ] else ...[
          _buildCounterRow(
            label: label,
            value: _bottles,
            onIncrement: () => setState(() => _bottles++),
            onDecrement: () => setState(() => _bottles = _bottles > 0 ? _bottles - 1 : 0),
            isLargeScreen: _isLargeScreen,
          ),
        ],

        SizedBox(height: _isLargeScreen ? 24 : 16),

        Container(
          width: double.infinity,
          padding: EdgeInsets.all(_isLargeScreen ? 24 : 16),
          decoration: BoxDecoration(
            color: Colors.purple.shade50,
            borderRadius: BorderRadius.circular(_isLargeScreen ? 16 : 12),
          ),
          child: Center(
            child: Text(
              'Total: $_bottles $singularLabel${_bottles != 1 ? 's' : ''}',
              style: TextStyle(
                fontSize: _isLargeScreen ? 20 : 16,
                fontWeight: FontWeight.bold,
                color: Colors.purple.shade800,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLevelAdjustment() {
    final levels = [
      {'value': 'full', 'label': 'Full', 'emoji': '🟢'},
      {'value': 'half', 'label': 'Half', 'emoji': '🟡'},
      {'value': 'less-than-half', 'label': 'Less than half', 'emoji': '🟠'},
      {'value': 'almost-empty', 'label': 'Almost empty', 'emoji': '🔴'},
    ];

    final columnCount = _isVeryLargeScreen ? 2 : 1;
    final itemCount = (levels.length / columnCount).ceil();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Set Current Level',
          style: TextStyle(
            fontSize: _isLargeScreen ? 20 : 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: _isLargeScreen ? 24 : 16),

        if (columnCount > 1)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columnCount,
              crossAxisSpacing: 16,
              mainAxisSpacing: 8,
              childAspectRatio: 3,
            ),
            itemCount: levels.length,
            itemBuilder: (context, index) {
              final level = levels[index];
              return _buildLevelOption(level!);
            },
          )
        else
          ...levels.map((level) {
            return _buildLevelOption(level!);
          }).toList(),
      ],
    );
  }

  Widget _buildLevelOption(Map<String, String> level) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: _selectedLevel == level['value']
              ? Theme.of(context).colorScheme.primary
              : Colors.transparent,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: () => setState(() => _selectedLevel = level['value']),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(_isLargeScreen ? 20 : 16),
          child: Row(
            children: [
              Text(
                level['emoji']!,
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  level['label']!,
                  style: TextStyle(
                    fontSize: _isLargeScreen ? 16 : 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (_selectedLevel == level['value'])
                Icon(
                  Icons.check_circle,
                  color: Theme.of(context).colorScheme.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCounterRow({
    required String label,
    required int value,
    required VoidCallback onIncrement,
    required VoidCallback onDecrement,
    String? helpText,
    required bool isLargeScreen,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: isLargeScreen
              ? const EdgeInsets.symmetric(horizontal: 20, vertical: 16)
              : EdgeInsets.zero,
          decoration: isLargeScreen
              ? BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          )
              : null,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: isLargeScreen ? 16 : 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (helpText != null && isLargeScreen)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          helpText,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              IconButton(
                onPressed: onDecrement,
                icon: Icon(
                  Icons.remove_circle,
                  color: Colors.red,
                  size: isLargeScreen ? 36 : 30,
                ),
              ),
              Container(
                width: isLargeScreen ? 80 : 60,
                padding: EdgeInsets.symmetric(vertical: isLargeScreen ? 12 : 8),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white,
                ),
                child: Text(
                  value.toString(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: isLargeScreen ? 20 : 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: onIncrement,
                icon: Icon(
                  Icons.add_circle,
                  color: Colors.green,
                  size: isLargeScreen ? 36 : 30,
                ),
              ),
            ],
          ),
        ),
        if (helpText != null && !isLargeScreen)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(
              helpText,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade700,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getMedicineIcon(String type) {
    switch (type.toLowerCase()) {
      case 'tablet':
        return Icons.medication_rounded;
      case 'syrup':
        return Icons.local_drink_rounded;
      case 'drops':
        return Icons.water_drop_rounded;
      case 'cream':
        return Icons.clear_rounded;
      default:
        return Icons.medication_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Adjust Stock'),
        elevation: 1,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth;
            final isWideLayout = maxWidth > 800;

            return Container(
              padding: EdgeInsets.symmetric(
                horizontal: _horizontalPadding,
                vertical: _verticalPadding,
              ),
              constraints: BoxConstraints(
                maxWidth: isWideLayout ? 1200 : double.infinity,
              ),
              child: _isLargeScreen && isWideLayout
                  ? _buildWideLayout()
                  : _buildNormalLayout(),
            );
          },
        ),
      ),
    );
  }

  Widget _buildWideLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Column - Medicine Info
        Container(
          width: 350,
          padding: const EdgeInsets.all(24),
          margin: const EdgeInsets.only(right: 32),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  _getMedicineIcon(_medicine.type),
                  size: 40,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                _medicine.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _medicine.dosage,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              Text(
                'Current Stock:',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _medicine.stockDisplay,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),
        ),

        // Right Column - Adjustment UI
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Adjustment Content
              Expanded(
                child: SingleChildScrollView(
                  child: _medicine.type == 'tablet'
                      ? _buildTabletAdjustment()
                      : _medicine.quantityMode == 'bottles'
                      ? _buildBottleAdjustment()
                      : _buildLevelAdjustment(),
                ),
              ),

              const SizedBox(height: 24),

              // Save Button
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  border: Border(top: BorderSide(color: Colors.grey.shade200)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: _saveAdjustment,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(double.infinity, 60),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          padding: EdgeInsets.zero,
                        ),
                        child: const Text(
                          'Save Adjustment',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    if (_isVeryLargeScreen) ...[
                      const SizedBox(width: 16),
                      OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(120, 60),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNormalLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Medicine Info
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(_isLargeScreen ? 24 : 16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(_isLargeScreen ? 16 : 12),
          ),
          child: Row(
            children: [
              Container(
                width: _isLargeScreen ? 64 : 56,
                height: _isLargeScreen ? 64 : 56,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(_isLargeScreen ? 14 : 12),
                ),
                child: Icon(
                  _getMedicineIcon(_medicine.type),
                  size: _isLargeScreen ? 36 : 32,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              SizedBox(width: _isLargeScreen ? 20 : 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _medicine.name,
                      style: TextStyle(
                        fontSize: _isLargeScreen ? 20 : 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _medicine.dosage,
                      style: TextStyle(
                        fontSize: _isLargeScreen ? 14 : 13,
                      ),
                    ),
                    SizedBox(height: _isLargeScreen ? 8 : 4),
                    Text(
                      'Current: ${_medicine.stockDisplay}',
                      style: TextStyle(
                        fontSize: _isLargeScreen ? 14 : 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: _isLargeScreen ? 32 : 24),

        // Adjustment UI
        Expanded(
          child: SingleChildScrollView(
            child: _medicine.type == 'tablet'
                ? _buildTabletAdjustment()
                : _medicine.quantityMode == 'bottles'
                ? _buildBottleAdjustment()
                : _buildLevelAdjustment(),
          ),
        ),

        SizedBox(height: _isLargeScreen ? 24 : 16),

        // Save Button
        FilledButton(
          onPressed: _saveAdjustment,
          style: FilledButton.styleFrom(
            minimumSize: Size(double.infinity, _isLargeScreen ? 60 : 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(_isLargeScreen ? 18 : 16),
            ),
          ),
          child: Text(
            'Save Adjustment',
            style: TextStyle(
              fontSize: _isLargeScreen ? 17 : 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}