// screens/TakeDoseScreen.dart
import 'package:flutter/material.dart';
import '../Models/DoseLog.dart';
import '../Models/Medicine.dart';
import '../Service/StorageService.dart';

class TakeDoseScreen extends StatefulWidget {
  final Medicine medicine;

  const TakeDoseScreen({Key? key, required this.medicine}) : super(key: key);

  @override
  State<TakeDoseScreen> createState() => _TakeDoseScreenState();
}

class _TakeDoseScreenState extends State<TakeDoseScreen> {
  int _quantity = 1;
  String _status = 'TAKEN';
  final TextEditingController _noteController = TextEditingController();
  String? _selectedReason;

  final List<String> _reasons = [
    'As prescribed',
    'Extra dose needed',
    'Missed earlier dose',
    'PRN (as needed)',
    'Doctor advised',
    'Other'
  ];

  Future<void> _logDose() async {
    if (widget.medicine.totalStock <= 0 && _status == 'TAKEN') {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Insufficient Stock'),
          content: const Text('Cannot take dose. Medicine stock is empty.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    // Calculate remaining stock after this dose
    int remainingPackets = widget.medicine.packagesInStock;
    int remainingStrips = widget.medicine.looseStrips;
    int remainingTablets = widget.medicine.looseUnits;
    double? remainingStockAfter;

    if (_status == 'TAKEN') {
      int tabletsToConsume = _quantity;

      // First consume loose tablets
      if (remainingTablets >= tabletsToConsume) {
        remainingTablets -= tabletsToConsume;
        tabletsToConsume = 0;
      } else {
        tabletsToConsume -= remainingTablets;
        remainingTablets = 0;
      }

      // Then consume strips (convert to tablets)
      while (tabletsToConsume > 0 && remainingStrips > 0) {
        remainingStrips--;
        remainingTablets = widget.medicine.unitsPerPackage - tabletsToConsume;
        if (remainingTablets < 0) {
          tabletsToConsume = -remainingTablets; // Still need more
          remainingTablets = 0;
        } else {
          tabletsToConsume = 0;
        }
      }

      // Finally consume packets (convert to strips)
      while (tabletsToConsume > 0 && remainingPackets > 0) {
        remainingPackets--;
        remainingStrips = widget.medicine.stripsPerPacket;

        // Convert strips to tablets
        while (tabletsToConsume > 0 && remainingStrips > 0) {
          remainingStrips--;
          remainingTablets = widget.medicine.unitsPerPackage - tabletsToConsume;
          if (remainingTablets < 0) {
            tabletsToConsume = -remainingTablets;
            remainingTablets = 0;
          } else {
            tabletsToConsume = 0;
          }
        }
      }

      // Calculate remaining total stock
      remainingStockAfter = (remainingPackets * widget.medicine.stripsPerPacket * widget.medicine.unitsPerPackage +
          remainingStrips * widget.medicine.unitsPerPackage +
          remainingTablets).toDouble();
    }

    final doseLog = DoseLog(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      medicineId: widget.medicine.id,
      dateTime: DateTime.now(),
      status: _status,
      quantityTaken: _status == 'TAKEN' ? _quantity : 0,
      note: _noteController.text.trim().isNotEmpty ? _noteController.text.trim() : null,
      reason: _selectedReason,
      isExtraDose: _quantity > (int.tryParse(widget.medicine.doseAmount) ?? 1),
      remainingStockAfter: remainingStockAfter,
    );

    try {
      // Save dose log
      final logs = await StorageService.getDoseLogs();
      logs.add(doseLog);
      await StorageService.saveDoseLogs(logs);

      // Update medicine stock if dose was taken
      if (_status == 'TAKEN') {
        final updatedMedicine = widget.medicine.copyWith(
          packagesInStock: remainingPackets,
          looseStrips: remainingStrips,
          looseUnits: remainingTablets,
        );

        final medicines = await StorageService.getMedicines();
        final medicineIndex = medicines.indexWhere((m) => m.id == widget.medicine.id);
        if (medicineIndex != -1) {
          medicines[medicineIndex] = updatedMedicine;
          await StorageService.saveMedicines(medicines);
        }
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Error'),
          content: Text('Failed to log dose: $e'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  int _getMaxAllowed() {
    if (widget.medicine.allowExtraDoses) {
      return widget.medicine.maxDailyDose;
    }
    return int.tryParse(widget.medicine.doseAmount) ?? 1;
  }

  @override
  Widget build(BuildContext context) {
    final maxAllowed = _getMaxAllowed();
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenWidth < 360;
    final isTablet = screenWidth >= 600;
    final isLandscape = screenHeight < screenWidth;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Dose'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isSmallScreen ? 12 : 16,
              vertical: 16,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Medicine Info Card
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: isSmallScreen ? 48 : 56,
                          height: isSmallScreen ? 48 : 56,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            _getMedicineIcon(widget.medicine.type),
                            size: isSmallScreen ? 24 : 32,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        SizedBox(width: isSmallScreen ? 12 : 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.medicine.name,
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 16 : 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.medicine.dosage,
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: isSmallScreen ? 12 : 14,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Current: ${widget.medicine.stockDisplay}',
                                style: TextStyle(
                                  fontSize: isSmallScreen ? 10 : 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: isSmallScreen ? 16 : 24),

                  // Quantity Selector
                  Text(
                    'Quantity Taken',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 14 : 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 8 : 12),

                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      vertical: isSmallScreen ? 12 : 16,
                      horizontal: isTablet && isLandscape ? screenWidth * 0.2 : 0,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton.filledTonal(
                          onPressed: _quantity > 1
                              ? () {
                            setState(() {
                              _quantity--;
                            });
                          }
                              : null,
                          icon: const Icon(Icons.remove),
                          iconSize: isSmallScreen ? 20 : 24,
                        ),
                        SizedBox(width: isSmallScreen ? 16 : 24),
                        Text(
                          '$_quantity',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 28 : 36,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: isSmallScreen ? 16 : 24),
                        IconButton.filledTonal(
                          onPressed: _quantity < maxAllowed
                              ? () {
                            setState(() {
                              _quantity++;
                            });
                          }
                              : null,
                          icon: const Icon(Icons.add),
                          iconSize: isSmallScreen ? 20 : 24,
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: EdgeInsets.only(top: isSmallScreen ? 4 : 8),
                    child: Text(
                      'Max allowed: $maxAllowed per dose',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 10 : 12,
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  SizedBox(height: isSmallScreen ? 16 : 24),

                  // Status Selector
                  Text(
                    'Status',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 14 : 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 8 : 12),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildStatusChip('TAKEN', Icons.check_circle),
                      _buildStatusChip('MISSED', Icons.cancel),
                      _buildStatusChip('SKIPPED', Icons.pause_circle),
                    ],
                  ),

                  SizedBox(height: isSmallScreen ? 16 : 24),

                  // Reason (optional)
                  Text(
                    'Reason (Optional)',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 14 : 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 8 : 12),

                  DropdownButtonFormField<String>(
                    value: _selectedReason,
                    decoration: InputDecoration(
                      hintText: 'Select a reason',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: isSmallScreen ? 12 : 16,
                        vertical: isSmallScreen ? 12 : 16,
                      ),
                    ),
                    items: _reasons.map((reason) {
                      return DropdownMenuItem(
                        value: reason,
                        child: Text(
                          reason,
                          style: TextStyle(
                            fontSize: isSmallScreen ? 12 : null,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedReason = value;
                      });
                    },
                    isExpanded: true,
                  ),

                  SizedBox(height: isSmallScreen ? 16 : 20),

                  // Note
                  TextFormField(
                    controller: _noteController,
                    maxLines: 3,
                    minLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Note (Optional)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: isSmallScreen ? 12 : 16,
                        vertical: isSmallScreen ? 12 : 16,
                      ),
                    ),
                    style: TextStyle(
                      fontSize: isSmallScreen ? 14 : null,
                    ),
                  ),

                  SizedBox(height: isSmallScreen ? 24 : 32),

                  // Log Button
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _logDose,
                      style: FilledButton.styleFrom(
                        minimumSize: Size(double.infinity, isSmallScreen ? 48 : 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'Log Dose',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 14 : 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  // Add some bottom padding for safe area
                  SizedBox(height: MediaQuery.of(context).viewInsets.bottom > 0 ? 20 : 8),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusChip(String status, IconData icon) {
    final bool isSelected = _status == status;
    final bool isSmallScreen = MediaQuery.of(context).size.width < 360;

    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: isSmallScreen ? 16 : 18,
          ),
          SizedBox(width: isSmallScreen ? 4 : 6),
          Text(
            status,
            style: TextStyle(
              fontSize: isSmallScreen ? 12 : 14,
            ),
          ),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _status = status;
        });
      },
      selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
      backgroundColor: Colors.grey[200],
      labelStyle: TextStyle(
        color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey[700],
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? 12 : 16,
        vertical: isSmallScreen ? 8 : 10,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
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
}