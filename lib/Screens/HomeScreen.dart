import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math';
import '../Models/DoseLog.dart';
import '../Models/Medicine.dart';
import '../Service/StorageService.dart';
import 'AddMedicineScreen.dart';
import 'AdjustStockScreen.dart';
import 'EditMedicineScreen.dart';
import 'TakeDoseScreen.dart';

class PremiumHealthcareHomeScreen extends StatefulWidget {
  const PremiumHealthcareHomeScreen({Key? key}) : super(key: key);

  @override
  State<PremiumHealthcareHomeScreen> createState() => _PremiumHealthcareHomeScreenState();
}

class _PremiumHealthcareHomeScreenState extends State<PremiumHealthcareHomeScreen> with TickerProviderStateMixin {
  List<Medicine> _medicines = [];
  List<DoseLog> _doseLogs = [];
  int _selectedIndex = 0;
  late AnimationController _scaleController;
  late AnimationController _slideController;
  late AnimationController _fadeController;
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0;
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();

  // Responsive design variables
  late double screenWidth;
  late double screenHeight;
  late bool isTablet;
  late bool isSmallPhone;
  late double scaleFactor;

  // Colors from the Figma theme
  final Color _primaryColor = Color(0xFF4A90E2); // Healthcare blue
  final Color _secondaryColor = Color(0xFF7ED321); // Success green
  final Color _accentColor = Color(0xFF9013FE); // Purple accent
  final Color _warningColor = Color(0xFFF5A623); // Warning orange
  final Color _backgroundColor = Color(0xFFF8F9FF); // Light background
  final Color _cardColor = Colors.white;
  final Color _textPrimary = Color(0xFF1E1E1E);
  final Color _textSecondary = Color(0xFF64748B);

  @override
  void initState() {
    super.initState();

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scrollController.addListener(() {
      setState(() {
        _scrollOffset = _scrollController.offset.clamp(0.0, 100.0);
      });
    });

    _loadData();

    Future.delayed(Duration(milliseconds: 300), () {
      _scaleController.forward();
      _slideController.forward();
    });
  }

  void _updateScreenMetrics(BuildContext context) {
    screenWidth = MediaQuery.of(context).size.width;
    screenHeight = MediaQuery.of(context).size.height;
    isTablet = screenWidth > 600;
    isSmallPhone = screenWidth < 350;
    scaleFactor = isTablet ? 1.2 : (isSmallPhone ? 0.85 : 1.0);
  }

  // Responsive sizing methods
  double responsiveSize(double size) => size * scaleFactor;
  double responsiveHorizontal(double size) => size * (isTablet ? 1.3 : 1.0);
  double responsiveVertical(double size) => size * (isTablet ? 1.2 : 1.0);
  EdgeInsets responsivePadding(double horizontal, double vertical) =>
      EdgeInsets.symmetric(
        horizontal: responsiveHorizontal(horizontal),
        vertical: responsiveVertical(vertical),
      );

  Future<void> _loadData() async {
    await Future.delayed(const Duration(milliseconds: 500));
    final medicines = await StorageService.getMedicines();
    final logs = await StorageService.getDoseLogs();

    setState(() {
      _medicines = medicines;
      _doseLogs = logs;
    });
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _slideController.dispose();
    _fadeController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _updateScreenMetrics(context);

    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Premium Healthcare App Bar
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: _showSearch
                  ? responsiveVertical(140)
                  : responsiveVertical(160) - (_scrollOffset * 0.3),
              padding: EdgeInsets.only(
                left: responsiveHorizontal(24),
                right: responsiveHorizontal(24),
                top: responsiveVertical(16) + max(0, responsiveVertical(12) - (_scrollOffset * 0.1)),
                bottom: responsiveVertical(8),
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    _primaryColor.withOpacity(0.95),
                    Color(0xFF5D9CEC).withOpacity(0.95),
                  ],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(responsiveHorizontal(30)),
                  bottomRight: Radius.circular(responsiveHorizontal(30)),
                ),
                boxShadow: [
                  BoxShadow(
                    color: _primaryColor.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  )
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Profile and Greeting
                      Expanded(
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: Offset(-1, 0),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: _slideController,
                            curve: Curves.easeOut,
                          )),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Good Morning 👋',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: responsiveSize(14),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: responsiveVertical(4)),
                              Text(
                                'Health Tracker',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: responsiveSize(24) - (_scrollOffset * 0.03),
                                  fontWeight: FontWeight.w700,
                                  height: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Action Buttons
                      Row(
                        children: [
                          ScaleTransition(
                            scale: Tween(begin: 0.0, end: 1.0).animate(
                              CurvedAnimation(
                                parent: _scaleController,
                                curve: Curves.elasticOut,
                              ),
                            ),
                            child: IconButton(
                              onPressed: () {
                                setState(() {
                                  _showSearch = !_showSearch;
                                });
                                if (!_showSearch) {
                                  _fadeController.reverse();
                                } else {
                                  _fadeController.forward();
                                }
                              },
                              icon: Icon(
                                _showSearch ? Icons.close_rounded : Icons.search_rounded,
                                color: Colors.white,
                                size: responsiveSize(24),
                              ),
                            ),
                          ),
                          SizedBox(width: responsiveHorizontal(8)),
                          _buildNotificationButton(),
                        ],
                      ),
                    ],
                  ),

                  // Search Bar (Animated)
                  AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    height: _showSearch ? responsiveVertical(56) : 0,
                    margin: EdgeInsets.only(top: _showSearch ? responsiveVertical(16) : 0),
                    child: _showSearch
                        ? FadeTransition(
                      opacity: _fadeController,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(responsiveHorizontal(16)),
                          border: Border.all(color: Colors.white.withOpacity(0.3)),
                        ),
                        child: TextField(
                          controller: _searchController,
                          style: TextStyle(color: Colors.white, fontSize: responsiveSize(14)),
                          decoration: InputDecoration(
                            hintText: 'Search medicines...',
                            hintStyle: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: responsiveSize(14)),
                            prefixIcon: Icon(Icons.search_rounded, color: Colors.white.withOpacity(0.7), size: responsiveSize(20)),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: responsiveHorizontal(16),
                                vertical: responsiveVertical(14)
                            ),
                          ),
                          onChanged: (value) {
                            // Implement search functionality
                          },
                        ),
                      ),
                    )
                        : SizedBox.shrink(),
                  ),
                ],
              ),
            ),

            // Main Content
            Expanded(
              child: _selectedIndex == 0
                  ? _buildHomeTab()
                  : _selectedIndex == 1
                  ? _buildStockTab()
                  : _buildHistoryTab(),
            ),
          ],
        ),
      ),

      // Premium Bottom Navigation
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 30,
              offset: const Offset(0, -5),
              spreadRadius: 2,
            ),
          ],
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(responsiveHorizontal(30)),
            topRight: Radius.circular(responsiveHorizontal(30)),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: responsiveHorizontal(24),
              vertical: responsiveVertical(12)
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.home_rounded, 'Home'),
              _buildNavItem(1, Icons.medical_services_rounded, 'Stock'),
              _buildNavItem(2, Icons.history_rounded, 'History'),
              _buildNavItem(3, Icons.person_rounded, 'Profile'),
            ],
          ),
        ),
      ),

      // Floating Action Button with Premium Animation
      floatingActionButton: _selectedIndex == 0
          ? ScaleTransition(
        scale: Tween(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: _scaleController,
            curve: Curves.elasticOut,
          ),
        ),
        child: FloatingActionButton(
          onPressed: () => _navigateToAddMedicine(),
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(responsiveHorizontal(20)),
          ),
          child: Container(
            width: responsiveSize(56),
            height: responsiveSize(56),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_primaryColor, Color(0xFF5D9CEC)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(responsiveHorizontal(20)),
              boxShadow: [
                BoxShadow(
                  color: _primaryColor.withOpacity(0.3),
                  blurRadius: 15,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Icon(Icons.add_rounded, size: responsiveSize(28)),
          ),
        ),
      )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildNotificationButton() {
    final lowStockCount = _medicines.where((m) => m.packagesInStock <= m.lowStockAlert).length;

    return ScaleTransition(
      scale: Tween(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _scaleController,
          curve: Interval(0.5, 1.0, curve: Curves.elasticOut),
        ),
      ),
      child: Stack(
        children: [
          Container(
            width: responsiveSize(44),
            height: responsiveSize(44),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(responsiveHorizontal(14)),
              border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
            ),
            child: IconButton(
              onPressed: () => _showNotifications(),
              icon: Icon(
                Icons.notifications_outlined,
                color: Colors.white,
                size: responsiveSize(22),
              ),
            ),
          ),
          if (lowStockCount > 0)
            Positioned(
              top: responsiveVertical(8),
              right: responsiveHorizontal(8),
              child: Container(
                width: responsiveSize(10),
                height: responsiveSize(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: _primaryColor, width: 2),
                ),
                child: Center(
                  child: Text(
                    lowStockCount.toString(),
                    style: TextStyle(
                      color: _primaryColor,
                      fontSize: responsiveSize(8),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    bool isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index;
          _scaleController.reset();
          _scaleController.forward();
        });
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        padding: EdgeInsets.symmetric(
            horizontal: responsiveHorizontal(16),
            vertical: responsiveVertical(8)
        ),
        decoration: BoxDecoration(
          gradient: isSelected ? LinearGradient(
            colors: [_primaryColor.withOpacity(0.1), _primaryColor.withOpacity(0.05)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ) : null,
          borderRadius: BorderRadius.circular(responsiveHorizontal(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? _primaryColor : _textSecondary.withOpacity(0.6),
              size: responsiveSize(22),
            ),
            SizedBox(height: responsiveVertical(4)),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? _primaryColor : _textSecondary.withOpacity(0.6),
                fontSize: responsiveSize(11),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeTab() {
    final lowStockMeds = _medicines.where((m) => m.packagesInStock <= m.lowStockAlert).toList();
    final today = DateTime.now();
    final todayLogs = _doseLogs.where((log) =>
    log.dateTime.year == today.year &&
        log.dateTime.month == today.month &&
        log.dateTime.day == today.day).toList();

    return RefreshIndicator(
      onRefresh: _loadData,
      backgroundColor: Colors.white,
      color: _primaryColor,
      child: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          // Quick Stats Cards
          SliverToBoxAdapter(
            child: Padding(
              padding: responsivePadding(24, 24).copyWith(bottom: responsiveVertical(16)),
              child: _buildQuickStats(todayLogs.length),
            ),
          ),

          // Upcoming Doses
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(
                left: responsiveHorizontal(24),
                right: responsiveHorizontal(24),
                bottom: responsiveVertical(16),
              ),
              child: _buildUpcomingDoses(),
            ),
          ),

          // Medicines Header
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(
                left: responsiveHorizontal(24),
                right: responsiveHorizontal(24),
                top: responsiveVertical(8),
                bottom: responsiveVertical(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Your Medicines',
                    style: TextStyle(
                      fontSize: responsiveSize(20),
                      fontWeight: FontWeight.w700,
                      color: _textPrimary,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: responsiveHorizontal(12),
                        vertical: responsiveVertical(6)
                    ),
                    decoration: BoxDecoration(
                      color: _primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(responsiveHorizontal(12)),
                    ),
                    child: Text(
                      '${_medicines.length} items',
                      style: TextStyle(
                        color: _primaryColor,
                        fontSize: responsiveSize(12),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Low Stock Alert
          if (lowStockMeds.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(
                  left: responsiveHorizontal(24),
                  right: responsiveHorizontal(24),
                  bottom: responsiveVertical(16),
                ),
                child: _buildLowStockAlert(lowStockMeds),
              ),
            ),

          // Medicines Grid
          if (_medicines.isEmpty)
            SliverFillRemaining(
              child: _buildEmptyState(),
            )
          else
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: responsiveHorizontal(isTablet ? 32 : 20)),
              sliver: SliverGrid(
                // gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                //   crossAxisCount: isTablet ? 3 : 2,
                //   mainAxisSpacing: responsiveVertical(16),
                //   crossAxisSpacing: responsiveHorizontal(16),
                //   // Increased aspect ratio to give more vertical space
                //   childAspectRatio: isTablet ? 0.65 : (isSmallPhone ? 0.55 : 0.60),
                // ),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isTablet ? 3 : 2,
                  mainAxisSpacing: responsiveVertical(16),
                  crossAxisSpacing: responsiveHorizontal(16),
                  // Reduced aspect ratio to give more vertical space (lower = taller cards)
                  childAspectRatio: isTablet ? 0.60 : (isSmallPhone ? 0.47 : 0.51),
                ),
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final medicine = _medicines[index];
                    return _buildMedicineCard(medicine, index);
                  },
                  childCount: _medicines.length,
                ),
              ),
            ),
          SliverToBoxAdapter(child: SizedBox(height: responsiveVertical(100))),
        ],
      ),
    );
  }

  Widget _buildQuickStats(int takenToday) {
    final totalScheduled = _medicines.fold(0, (sum, medicine) {
      final dayName = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][DateTime.now().weekday - 1];
      return sum + (medicine.weeklySchedule?[dayName] ?? medicine.reminderTimes.length);
    });

    final lowStockCount = _medicines.where((m) => m.packagesInStock <= m.lowStockAlert).length;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Taken Today',
            '$takenToday/$totalScheduled',
            Icons.check_circle_rounded,
            _secondaryColor,
            Icons.medical_services_rounded,
          ),
        ),
        SizedBox(width: responsiveHorizontal(12)),
        Expanded(
          child: _buildStatCard(
            'Low Stock',
            lowStockCount.toString(),
            Icons.warning_amber_rounded,
            _warningColor,
            Icons.inventory_2_rounded,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, IconData bgIcon) {
    return Container(
      padding: EdgeInsets.all(responsiveHorizontal(16)),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(responsiveHorizontal(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -responsiveHorizontal(10),
            bottom: -responsiveVertical(10),
            child: Icon(
              bgIcon,
              size: responsiveSize(60),
              color: color.withOpacity(0.1),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: responsiveSize(40),
                height: responsiveSize(40),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(responsiveHorizontal(12)),
                ),
                child: Icon(icon, color: color, size: responsiveSize(20)),
              ),
              SizedBox(height: responsiveVertical(12)),
              Text(
                value,
                style: TextStyle(
                  fontSize: responsiveSize(22),
                  fontWeight: FontWeight.w700,
                  color: _textPrimary,
                ),
              ),
              SizedBox(height: responsiveVertical(4)),
              Text(
                title,
                style: TextStyle(
                  fontSize: responsiveSize(13),
                  color: _textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingDoses() {
    final now = DateTime.now();
    final upcomingMedicines = _medicines.where((medicine) {
      final times = medicine.reminderTimes;
      if (times.isEmpty) return false;

      for (var time in times) {
        final timeParts = time.split(':');
        final hour = int.parse(timeParts[0]);
        final minute = int.parse(timeParts[1]);

        final reminderTime = DateTime(now.year, now.month, now.day, hour, minute);
        if (reminderTime.isAfter(now) && reminderTime.isBefore(now.add(Duration(hours: 2)))) {
          return true;
        }
      }
      return false;
    }).toList();

    if (upcomingMedicines.isEmpty) return SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Upcoming in 2 hours',
          style: TextStyle(
            fontSize: responsiveSize(18),
            fontWeight: FontWeight.w600,
            color: _textPrimary,
          ),
        ),
        SizedBox(height: responsiveVertical(12)),
        Container(
          height: responsiveVertical(120),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: upcomingMedicines.length,
            itemBuilder: (context, index) {
              final medicine = upcomingMedicines[index];
              return _buildUpcomingDoseCard(medicine, index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildUpcomingDoseCard(Medicine medicine, int index) {
    return GestureDetector(
      onTap: () => _navigateToTakeDose(medicine),
      child: Animate(
        effects: [
          SlideEffect(
            delay: Duration(milliseconds: index * 100),
            duration: Duration(milliseconds: 500),
            curve: Curves.easeOut,
            begin: Offset(1, 0),
            end: Offset.zero,
          ),
          FadeEffect(
            delay: Duration(milliseconds: index * 100),
            duration: Duration(milliseconds: 500),
          ),
        ],
        child: Container(
          width: isTablet ? 250 : 200,
          margin: EdgeInsets.only(right: responsiveHorizontal(12)),
          padding: EdgeInsets.all(responsiveHorizontal(16)),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _primaryColor.withOpacity(0.1),
                _primaryColor.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(responsiveHorizontal(20)),
            border: Border.all(color: _primaryColor.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: responsiveSize(40),
                    height: responsiveSize(40),
                    decoration: BoxDecoration(
                      color: _primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(responsiveHorizontal(12)),
                    ),
                    child: Icon(
                      _getMedicineIcon(medicine.type),
                      color: _primaryColor,
                      size: responsiveSize(20),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Next Dose',
                    style: TextStyle(
                      fontSize: responsiveSize(11),
                      color: _primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              SizedBox(height: responsiveVertical(12)),
              Text(
                medicine.name,
                style: TextStyle(
                  fontSize: responsiveSize(16),
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: responsiveVertical(4)),
              Text(
                medicine.dosage,
                style: TextStyle(
                  fontSize: responsiveSize(12),
                  color: _textSecondary,
                ),
              ),
              SizedBox(height: responsiveVertical(8)),
              Row(
                children: [
                  Icon(Icons.access_time_rounded, size: responsiveSize(14), color: _primaryColor),
                  SizedBox(width: responsiveHorizontal(4)),
                  Text(
                    medicine.reminderTimes.isNotEmpty ? medicine.reminderTimes.first : 'No time',
                    style: TextStyle(
                      fontSize: responsiveSize(12),
                      color: _primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLowStockAlert(List<Medicine> meds) {
    return GestureDetector(
      onTap: () => setState(() { _selectedIndex = 1; }),
      child: Animate(
        effects: [
          SlideEffect(
            duration: Duration(milliseconds: 500),
            curve: Curves.easeOut,
            begin: Offset(0, 1),
            end: Offset.zero,
          ),
          FadeEffect(duration: Duration(milliseconds: 500)),
        ],
        child: Container(
          padding: EdgeInsets.all(responsiveHorizontal(16)),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFFBEB),
                Color(0xFFFEF3C7),
              ],
            ),
            borderRadius: BorderRadius.circular(responsiveHorizontal(20)),
            boxShadow: [
              BoxShadow(
                color: _warningColor.withOpacity(0.1),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: responsiveSize(48),
                height: responsiveSize(48),
                decoration: BoxDecoration(
                  color: _warningColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(responsiveHorizontal(14)),
                ),
                child: Icon(
                  Icons.warning_amber_rounded,
                  color: _warningColor,
                  size: responsiveSize(24),
                ),
              ),
              SizedBox(width: responsiveHorizontal(16)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Low Stock Alert',
                      style: TextStyle(
                        fontSize: responsiveSize(16),
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF92400E),
                      ),
                    ),
                    SizedBox(height: responsiveVertical(4)),
                    Text(
                      '${meds.length} medicine${meds.length == 1 ? '' : 's'} need restocking',
                      style: TextStyle(
                        fontSize: responsiveSize(13),
                        color: Color(0xFF92400E).withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFFD97706),
                size: responsiveSize(24),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMedicineCard(Medicine medicine, int index) {
    final medicineLogs = _doseLogs.where((log) => log.medicineId == medicine.id).toList();
    final doseProgress = medicine.getTodayDoseProgress(medicineLogs);
    final nextDose = medicine.getNextDoseTime();
    final daysLeft = medicine.calculateDaysLeft(medicineLogs);
    final medicineColor = _getMedicineColor(medicine.type);

    return Container(
      margin: EdgeInsets.only(bottom: responsiveVertical(8)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(responsiveHorizontal(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(responsiveHorizontal(16)),
        child: Padding(
          padding: EdgeInsets.all(responsiveHorizontal(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header Row with Medicine Name and Type
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      medicine.name,
                      style: TextStyle(
                        fontSize: responsiveSize(15),
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: responsiveHorizontal(4)),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: responsiveHorizontal(6),
                      vertical: responsiveVertical(2),
                    ),
                    decoration: BoxDecoration(
                      color: medicineColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(responsiveHorizontal(6)),
                    ),
                    child: Text(
                      medicine.type.toUpperCase(),
                      style: TextStyle(
                        fontSize: responsiveSize(8),
                        color: medicineColor,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert,
                      color: Colors.grey,
                      size: responsiveSize(16),
                    ),
                    onSelected: (value) {
                      if (value == 'edit') {
                        _navigateToEditMedicine(medicine);
                      } else if (value == 'delete') {
                        _confirmDeleteMedicine(medicine);
                      }
                    },
                    itemBuilder: (BuildContext context) {
                      return [
                        PopupMenuItem<String>(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit, size: responsiveSize(16), color: Colors.blue),
                              SizedBox(width: responsiveHorizontal(8)),
                              Text('Edit', style: TextStyle(fontSize: responsiveSize(13))),
                            ],
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete, size: responsiveSize(16), color: Colors.red),
                              SizedBox(width: responsiveHorizontal(8)),
                              Text('Delete', style: TextStyle(fontSize: responsiveSize(13))),
                            ],
                          ),
                        ),
                      ];
                    },
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),

              SizedBox(height: responsiveVertical(4)),

              // Dosage Information
              Text(
                medicine.dosage,
                style: TextStyle(
                  fontSize: responsiveSize(11),
                  color: Colors.grey[700],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              SizedBox(height: responsiveVertical(6)),

              // Stock and Days Left
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Stock: ${medicine.packagesInStock}',
                      style: TextStyle(
                        fontSize: responsiveSize(10),
                        color: Colors.grey[700],
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: responsiveHorizontal(6),
                      vertical: responsiveVertical(2),
                    ),
                    decoration: BoxDecoration(
                      color: daysLeft < 7 ? Colors.orange.shade50 : Colors.green.shade50,
                      borderRadius: BorderRadius.circular(responsiveHorizontal(6)),
                    ),
                    child: Text(
                      '$daysLeft days',
                      style: TextStyle(
                        fontSize: responsiveSize(9),
                        color: daysLeft < 7 ? Colors.orange : Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: responsiveVertical(6)),

              // Dose Progress Today
              Text(
                'Today:',
                style: TextStyle(
                  fontSize: responsiveSize(10),
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: responsiveVertical(3)),
              Container(
                height: responsiveVertical(20),
                child: doseProgress.isNotEmpty
                    ? ListView.builder(
                  scrollDirection: Axis.horizontal,
                  shrinkWrap: true,
                  itemCount: doseProgress.length,
                  itemBuilder: (context, idx) {
                    return Padding(
                      padding: EdgeInsets.only(right: responsiveHorizontal(4)),
                      child: Text(
                        doseProgress[idx],
                        style: TextStyle(fontSize: responsiveSize(14)),
                      ),
                    );
                  },
                )
                    : Text(
                  'No doses',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: responsiveSize(10),
                  ),
                ),
              ),

              SizedBox(height: responsiveVertical(4)),

              // Next Dose Time
              Row(
                children: [
                  Icon(Icons.access_time, size: responsiveSize(11), color: medicineColor),
                  SizedBox(width: responsiveHorizontal(4)),
                  Flexible(
                    child: Text(
                      nextDose,
                      style: TextStyle(
                        fontSize: responsiveSize(10),
                        fontWeight: FontWeight.w500,
                        color: medicineColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),

              SizedBox(height: responsiveVertical(8)),

              // Action Buttons - Responsive layout
              isTablet
                  ? Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _navigateToTakeDose(medicine),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: medicineColor,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: responsiveVertical(10)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(responsiveHorizontal(10)),
                        ),
                      ),
                      child: Text(
                        'Take Dose',
                        style: TextStyle(fontSize: responsiveSize(11)),
                      ),
                    ),
                  ),
                  SizedBox(width: responsiveHorizontal(6)),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _navigateToAdjustStock(medicine),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: medicineColor,
                        side: BorderSide(color: medicineColor),
                        padding: EdgeInsets.symmetric(vertical: responsiveVertical(10)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(responsiveHorizontal(10)),
                        ),
                      ),
                      child: Text(
                        'Stock',
                        style: TextStyle(fontSize: responsiveSize(11)),
                      ),
                    ),
                  ),
                ],
              )
                  : Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _navigateToTakeDose(medicine),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: medicineColor,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: responsiveVertical(8)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(responsiveHorizontal(10)),
                        ),
                      ),
                      child: Text(
                        'Take Dose',
                        style: TextStyle(fontSize: responsiveSize(11)),
                      ),
                    ),
                  ),
                  SizedBox(height: responsiveVertical(5)),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => _navigateToAdjustStock(medicine),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: medicineColor,
                        side: BorderSide(color: medicineColor),
                        padding: EdgeInsets.symmetric(vertical: responsiveVertical(8)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(responsiveHorizontal(10)),
                        ),
                      ),
                      child: Text(
                        'Adjust Stock',
                        style: TextStyle(fontSize: responsiveSize(11)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  Future<void> _navigateToEditMedicine(Medicine medicine) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditMedicineScreen(medicine: medicine),
      ),
    );

    if (result == true) {
      await _loadData();
    }
  }

  Future<void> _confirmDeleteMedicine(Medicine medicine) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Medicine', style: TextStyle(fontSize: responsiveSize(18))),
        content: Text('Are you sure you want to delete "${medicine.name}"? This action cannot be undone.',
            style: TextStyle(fontSize: responsiveSize(14))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: TextStyle(fontSize: responsiveSize(14))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete', style: TextStyle(color: Colors.red, fontSize: responsiveSize(14))),
          ),
        ],
      ),
    );

    if (result == true) {
      await _deleteMedicine(medicine);
    }
  }

  Future<void> _deleteMedicine(Medicine medicine) async {
    try {
      final medicines = await StorageService.getMedicines();
      medicines.removeWhere((m) => m.id == medicine.id);
      await StorageService.saveMedicines(medicines);

      final logs = await StorageService.getDoseLogs();
      logs.removeWhere((log) => log.medicineId == medicine.id);
      await StorageService.saveDoseLogs(logs);

      await _loadData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"${medicine.name}" deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting medicine: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _navigateToAdjustStock(Medicine medicine) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdjustStockScreen(medicine: medicine),
      ),
    );

    if (result == true) {
      await _loadData();
    }
  }

  Widget _buildMedicineStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: responsiveSize(12), color: _textSecondary),
            SizedBox(width: responsiveHorizontal(4)),
            Text(
              value,
              style: TextStyle(
                fontSize: responsiveSize(13),
                fontWeight: FontWeight.w700,
                color: _textPrimary,
              ),
            ),
          ],
        ),
        SizedBox(height: responsiveVertical(4)),
        Text(
          label,
          style: TextStyle(
            fontSize: responsiveSize(10),
            color: _textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(responsiveHorizontal(48)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Animate(
              effects: [
                ScaleEffect(
                  duration: Duration(milliseconds: 800),
                  curve: Curves.elasticOut,
                ),
              ],
              child: Container(
                width: responsiveSize(140),
                height: responsiveSize(140),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _primaryColor.withOpacity(0.1),
                      _primaryColor.withOpacity(0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.medication_liquid_rounded,
                  size: responsiveSize(64),
                  color: _primaryColor.withOpacity(0.5),
                ),
              ),
            ),
            SizedBox(height: responsiveVertical(32)),

            Animate(
              effects: [
                FadeEffect(duration: Duration(milliseconds: 500)),
                SlideEffect(
                  duration: Duration(milliseconds: 500),
                  begin: Offset(0, 0.5),
                  end: Offset.zero,
                ),
              ],
              child: Text(
                'No Medicines Added',
                style: TextStyle(
                  fontSize: responsiveSize(24),
                  fontWeight: FontWeight.w700,
                  color: _textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            SizedBox(height: responsiveVertical(12)),

            Animate(
              effects: [
                FadeEffect(
                  delay: Duration(milliseconds: 200),
                  duration: Duration(milliseconds: 500),
                ),
              ],
              child: Text(
                'Start tracking your medication journey\nby adding your first medicine',
                style: TextStyle(
                  fontSize: responsiveSize(14),
                  color: _textSecondary,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            SizedBox(height: responsiveVertical(32)),

            Animate(
              effects: [
                ScaleEffect(
                  delay: Duration(milliseconds: 400),
                  duration: Duration(milliseconds: 500),
                  curve: Curves.elasticOut,
                ),
              ],
              child: ElevatedButton(
                onPressed: _navigateToAddMedicine,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                      horizontal: responsiveHorizontal(32),
                      vertical: responsiveVertical(16)
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(responsiveHorizontal(16)),
                  ),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_rounded, size: responsiveSize(20)),
                    SizedBox(width: responsiveHorizontal(8)),
                    Text(
                      'Add First Medicine',
                      style: TextStyle(
                        fontSize: responsiveSize(15),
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
    );
  }

  Widget _buildStockTab() {
    final lowStockMeds = _medicines.where((m) => m.packagesInStock <= m.lowStockAlert).toList();

    return RefreshIndicator(
      onRefresh: _loadData,
      backgroundColor: Colors.white,
      color: _primaryColor,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: responsivePadding(24, 24).copyWith(bottom: responsiveVertical(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Medicine Stock',
                    style: TextStyle(
                      fontSize: responsiveSize(24),
                      fontWeight: FontWeight.w700,
                      color: _textPrimary,
                    ),
                  ),
                  SizedBox(height: responsiveVertical(4)),
                  Text(
                    'Track your medicine inventory',
                    style: TextStyle(
                      fontSize: responsiveSize(14),
                      color: _textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (lowStockMeds.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(
                  left: responsiveHorizontal(24),
                  right: responsiveHorizontal(24),
                  bottom: responsiveVertical(16),
                ),
                child: _buildStockSummary(lowStockMeds.length),
              ),
            ),

          if (_medicines.isEmpty)
            SliverFillRemaining(
              child: _buildEmptyState(),
            )
          else
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: responsiveHorizontal(24)),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final medicine = _medicines[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: responsiveVertical(16)),
                      child: _buildStockCard(medicine, index),
                    );
                  },
                  childCount: _medicines.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStockSummary(int lowStockCount) {
    return Container(
      padding: EdgeInsets.all(responsiveHorizontal(20)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _primaryColor.withOpacity(0.1),
            _accentColor.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(responsiveHorizontal(24)),
      ),
      child: Row(
        children: [
          Container(
            width: responsiveSize(56),
            height: responsiveSize(56),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(responsiveHorizontal(16)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Icons.inventory_2_rounded,
              color: _primaryColor,
              size: responsiveSize(28),
            ),
          ),
          SizedBox(width: responsiveHorizontal(16)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_medicines.length} Medicines',
                  style: TextStyle(
                    fontSize: responsiveSize(18),
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                  ),
                ),
                SizedBox(height: responsiveVertical(4)),
                Text(
                  '$lowStockCount need restocking',
                  style: TextStyle(
                    fontSize: responsiveSize(14),
                    color: _textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(
                horizontal: responsiveHorizontal(16),
                vertical: responsiveVertical(8)
            ),
            decoration: BoxDecoration(
              color: _primaryColor,
              borderRadius: BorderRadius.circular(responsiveHorizontal(12)),
            ),
            child: Text(
              'Manage',
              style: TextStyle(
                color: Colors.white,
                fontSize: responsiveSize(13),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockCard(Medicine medicine, int index) {
    final percentage = medicine.packagesInStock > 0
        ? (medicine.packagesInStock / (medicine.lowStockAlert * 3)).clamp(0.0, 1.0)
        : 0.0;
    final isLowStock = medicine.packagesInStock <= medicine.lowStockAlert;
    final color = _getMedicineColor(medicine.type);

    return Animate(
      effects: [
        SlideEffect(
          delay: Duration(milliseconds: index * 100),
          duration: Duration(milliseconds: 500),
          curve: Curves.easeOut,
          begin: Offset(0, 1),
          end: Offset.zero,
        ),
        FadeEffect(
          delay: Duration(milliseconds: index * 100),
          duration: Duration(milliseconds: 500),
        ),
      ],
      child: Container(
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(responsiveHorizontal(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(responsiveHorizontal(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: responsiveSize(56),
                    height: responsiveSize(56),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          color.withOpacity(0.2),
                          color.withOpacity(0.1),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(responsiveHorizontal(16)),
                    ),
                    child: Icon(
                      _getMedicineIcon(medicine.type),
                      color: color,
                      size: responsiveSize(28),
                    ),
                  ),
                  SizedBox(width: responsiveHorizontal(16)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          medicine.name,
                          style: TextStyle(
                            fontSize: responsiveSize(16),
                            fontWeight: FontWeight.w600,
                            color: _textPrimary,
                          ),
                        ),
                        SizedBox(height: responsiveVertical(4)),
                        Text(
                          medicine.type,
                          style: TextStyle(
                            fontSize: responsiveSize(13),
                            color: _textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: responsiveHorizontal(12),
                        vertical: responsiveVertical(6)
                    ),
                    decoration: BoxDecoration(
                      color: isLowStock ? _warningColor.withOpacity(0.1) : _secondaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(responsiveHorizontal(12)),
                      border: Border.all(
                        color: isLowStock ? _warningColor.withOpacity(0.2) : _secondaryColor.withOpacity(0.2),
                      ),
                    ),
                    child: Text(
                      '${medicine.totalStock} units',
                      style: TextStyle(
                        fontSize: responsiveSize(13),
                        fontWeight: FontWeight.w600,
                        color: isLowStock ? _warningColor : _secondaryColor,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: responsiveVertical(20)),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Stock Level',
                        style: TextStyle(
                          fontSize: responsiveSize(13),
                          color: _textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${medicine.packagesInStock} packages',
                        style: TextStyle(
                          fontSize: responsiveSize(13),
                          color: _textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: responsiveVertical(8)),
                  Stack(
                    children: [
                      Container(
                        height: responsiveVertical(8),
                        decoration: BoxDecoration(
                          color: _backgroundColor,
                          borderRadius: BorderRadius.circular(responsiveHorizontal(4)),
                        ),
                      ),
                      Animate(
                        effects: [
                          ScaleEffect(
                            duration: Duration(milliseconds: 1000),
                            curve: Curves.easeOut,
                            begin: Offset(0, 1),
                            end: Offset(1, 1),
                          ),
                        ],
                        child: Container(
                          height: responsiveVertical(8),
                          width: (screenWidth - responsiveHorizontal(88)) * percentage,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isLowStock
                                  ? [Color(0xFFFCA5A5), Color(0xFFEF4444)]
                                  : [Color(0xFF34D399), Color(0xFF059669)],
                            ),
                            borderRadius: BorderRadius.circular(responsiveHorizontal(4)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: responsiveVertical(12)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.inventory_2_rounded, size: responsiveSize(14), color: _textSecondary),
                          SizedBox(width: responsiveHorizontal(4)),
                          Text(
                            'Packages: ${medicine.packagesInStock}',
                            style: TextStyle(
                              fontSize: responsiveSize(12),
                              color: _textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Icon(Icons.medical_services_rounded, size: responsiveSize(14), color: _textSecondary),
                          SizedBox(width: responsiveHorizontal(4)),
                          Text(
                            'Loose: ${medicine.looseUnits}',
                            style: TextStyle(
                              fontSize: responsiveSize(12),
                              color: _textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryTab() {
    final today = DateTime.now();
    final todayLogs = _doseLogs.where((log) {
      return log.dateTime.year == today.year &&
          log.dateTime.month == today.month &&
          log.dateTime.day == today.day;
    }).toList();

    final yesterday = DateTime.now().subtract(Duration(days: 1));
    final yesterdayLogs = _doseLogs.where((log) {
      return log.dateTime.year == yesterday.year &&
          log.dateTime.month == yesterday.month &&
          log.dateTime.day == yesterday.day;
    }).toList();

    return RefreshIndicator(
      onRefresh: _loadData,
      backgroundColor: Colors.white,
      color: _primaryColor,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: responsivePadding(24, 24).copyWith(bottom: responsiveVertical(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dose History',
                    style: TextStyle(
                      fontSize: responsiveSize(24),
                      fontWeight: FontWeight.w700,
                      color: _textPrimary,
                    ),
                  ),
                  SizedBox(height: responsiveVertical(4)),
                  Text(
                    'Track your medication adherence',
                    style: TextStyle(
                      fontSize: responsiveSize(14),
                      color: _textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (todayLogs.isEmpty && yesterdayLogs.isEmpty)
            SliverFillRemaining(
              child: _buildEmptyHistoryState(),
            )
          else ...[
            if (todayLogs.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: responsiveHorizontal(24),
                    right: responsiveHorizontal(24),
                    top: responsiveVertical(8),
                    bottom: responsiveVertical(12),
                  ),
                  child: Text(
                    'Today',
                    style: TextStyle(
                      fontSize: responsiveSize(18),
                      fontWeight: FontWeight.w600,
                      color: _textPrimary,
                    ),
                  ),
                ),
              ),

            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: responsiveHorizontal(24)),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final log = todayLogs[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: responsiveVertical(12)),
                      child: _buildHistoryCard(log, index, true),
                    );
                  },
                  childCount: todayLogs.length,
                ),
              ),
            ),

            if (yesterdayLogs.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: responsiveHorizontal(24),
                    right: responsiveHorizontal(24),
                    top: responsiveVertical(24),
                    bottom: responsiveVertical(12),
                  ),
                  child: Text(
                    'Yesterday',
                    style: TextStyle(
                      fontSize: responsiveSize(18),
                      fontWeight: FontWeight.w600,
                      color: _textPrimary,
                    ),
                  ),
                ),
              ),

            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: responsiveHorizontal(24)),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final log = yesterdayLogs[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: responsiveVertical(12)),
                      child: _buildHistoryCard(log, index, false),
                    );
                  },
                  childCount: yesterdayLogs.length,
                ),
              ),
            ),
          ],

          SliverToBoxAdapter(child: SizedBox(height: responsiveVertical(80))),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(DoseLog log, int index, bool isToday) {
    final medicine = _medicines.firstWhere(
          (m) => m.id == log.medicineId,
      orElse: () => Medicine(
        id: 'unknown',
        name: 'Unknown Medicine',
        type: 'Tablet',
        dosage: '',
        stockQuantity: 0,
        lowStockAlert: 0,
        reminderTimes: [],
        createdAt: DateTime.now(),
      ),
    );

    return Animate(
      effects: [
        SlideEffect(
          delay: Duration(milliseconds: index * 100),
          duration: Duration(milliseconds: 500),
          curve: Curves.easeOut,
          begin: Offset(0, 1),
          end: Offset.zero,
        ),
        FadeEffect(
          delay: Duration(milliseconds: index * 100),
          duration: Duration(milliseconds: 500),
        ),
      ],
      child: Container(
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(responsiveHorizontal(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(responsiveHorizontal(16)),
          child: Row(
            children: [
              Container(
                width: responsiveSize(56),
                height: responsiveSize(56),
                decoration: BoxDecoration(
                  color: log.status == 'TAKEN'
                      ? _secondaryColor.withOpacity(0.1)
                      : Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(responsiveHorizontal(16)),
                ),
                child: Icon(
                  log.status == 'TAKEN'
                      ? Icons.check_circle_rounded
                      : Icons.cancel_rounded,
                  color: log.status == 'TAKEN'
                      ? _secondaryColor
                      : Color(0xFFDC2626),
                  size: responsiveSize(28),
                ),
              ),
              SizedBox(width: responsiveHorizontal(16)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      medicine.name,
                      style: TextStyle(
                        fontSize: responsiveSize(16),
                        fontWeight: FontWeight.w600,
                        color: _textPrimary,
                      ),
                    ),
                    SizedBox(height: responsiveVertical(4)),
                    Row(
                      children: [
                        Icon(Icons.access_time_rounded, size: responsiveSize(12), color: _textSecondary),
                        SizedBox(width: responsiveHorizontal(4)),
                        Text(
                          '${log.dateTime.hour.toString().padLeft(2, '0')}:${log.dateTime.minute.toString().padLeft(2, '0')}',
                          style: TextStyle(
                            fontSize: responsiveSize(12),
                            color: _textSecondary,
                          ),
                        ),
                        SizedBox(width: responsiveHorizontal(8)),
                        Icon(Icons.medical_services_rounded, size: responsiveSize(12), color: _textSecondary),
                        SizedBox(width: responsiveHorizontal(4)),
                        Text(
                          'Qty: ${log.quantityTaken}',
                          style: TextStyle(
                            fontSize: responsiveSize(12),
                            color: _textSecondary,
                          ),
                        ),
                      ],
                    ),
                    if (log.note != null && log.note!.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: responsiveVertical(4)),
                        child: Text(
                          log.note!,
                          style: TextStyle(
                            fontSize: responsiveSize(12),
                            color: _textSecondary,
                            fontStyle: FontStyle.italic,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                    horizontal: responsiveHorizontal(12),
                    vertical: responsiveVertical(6)
                ),
                decoration: BoxDecoration(
                  color: log.status == 'TAKEN'
                      ? _secondaryColor.withOpacity(0.1)
                      : Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(responsiveHorizontal(12)),
                  border: Border.all(
                    color: log.status == 'TAKEN'
                        ? _secondaryColor.withOpacity(0.2)
                        : Color(0xFFFCA5A5).withOpacity(0.2),
                  ),
                ),
                child: Text(
                  log.status,
                  style: TextStyle(
                    fontSize: responsiveSize(12),
                    fontWeight: FontWeight.w600,
                    color: log.status == 'TAKEN'
                        ? _secondaryColor
                        : Color(0xFFDC2626),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyHistoryState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(responsiveHorizontal(48)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: responsiveSize(140),
              height: responsiveSize(140),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _primaryColor.withOpacity(0.1),
                    _primaryColor.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.history_rounded,
                size: responsiveSize(64),
                color: _primaryColor.withOpacity(0.5),
              ),
            ),
            SizedBox(height: responsiveVertical(32)),
            Text(
              'No History Yet',
              style: TextStyle(
                fontSize: responsiveSize(24),
                fontWeight: FontWeight.w700,
                color: _textPrimary,
              ),
            ),
            SizedBox(height: responsiveVertical(12)),
            Text(
              'Take your first dose to see\nhistory appear here',
              style: TextStyle(
                fontSize: responsiveSize(14),
                color: _textSecondary,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: responsiveVertical(32)),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _selectedIndex = 0;
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                    horizontal: responsiveHorizontal(32),
                    vertical: responsiveVertical(16)
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(responsiveHorizontal(16)),
                ),
                elevation: 0,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.medical_services_rounded, size: responsiveSize(20)),
                  SizedBox(width: responsiveHorizontal(8)),
                  Text(
                    'Take First Dose',
                    style: TextStyle(
                      fontSize: responsiveSize(15),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showNotifications() {
    final lowStockMeds = _medicines.where((m) => m.packagesInStock <= m.lowStockAlert).toList();
    final expiredMeds = _medicines.where((m) => m.expiryDate != null && m.expiryDate!.isBefore(DateTime.now().add(const Duration(days: 30)))).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Animate(
        effects: [
          SlideEffect(
            duration: Duration(milliseconds: 400),
            curve: Curves.easeOut,
            begin: Offset(0, 1),
            end: Offset.zero,
          ),
          FadeEffect(duration: Duration(milliseconds: 400)),
        ],
        child: Container(
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(responsiveHorizontal(32))),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 40,
                offset: Offset(0, -10),
              ),
            ],
          ),
          child: Column(
            children: [
              SizedBox(height: responsiveVertical(12)),
              Container(
                width: responsiveHorizontal(40),
                height: responsiveVertical(4),
                decoration: BoxDecoration(
                  color: _backgroundColor,
                  borderRadius: BorderRadius.circular(responsiveHorizontal(2)),
                ),
              ),
              SizedBox(height: responsiveVertical(16)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: responsiveHorizontal(24)),
                child: Row(
                  children: [
                    Text(
                      'Notifications',
                      style: TextStyle(
                        fontSize: responsiveSize(22),
                        fontWeight: FontWeight.w700,
                        color: _textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: responsiveSize(36),
                      height: responsiveSize(36),
                      decoration: BoxDecoration(
                        color: _backgroundColor,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.close_rounded, size: responsiveSize(20), color: _textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: responsiveVertical(24)),
              Expanded(
                child: _buildNotificationsList(lowStockMeds, expiredMeds),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationsList(List<Medicine> lowStockMeds, List<Medicine> expiredMeds) {
    if (lowStockMeds.isEmpty && expiredMeds.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_off_rounded,
              size: responsiveSize(80),
              color: _textSecondary.withOpacity(0.3),
            ),
            SizedBox(height: responsiveVertical(24)),
            Text(
              'No notifications',
              style: TextStyle(
                fontSize: responsiveSize(18),
                fontWeight: FontWeight.w600,
                color: _textSecondary,
              ),
            ),
            SizedBox(height: responsiveVertical(8)),
            Text(
              'You\'re all caught up!',
              style: TextStyle(
                fontSize: responsiveSize(14),
                color: _textSecondary.withOpacity(0.7),
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: EdgeInsets.symmetric(
          vertical: responsiveVertical(8),
          horizontal: responsiveHorizontal(24)
      ),
      children: [
        if (lowStockMeds.isNotEmpty) ...[
          Padding(
            padding: EdgeInsets.only(bottom: responsiveVertical(16)),
            child: Text(
              'Low Stock',
              style: TextStyle(
                fontSize: responsiveSize(16),
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
          ),
          ...lowStockMeds.map((medicine) => _buildNotificationItem(
            Icons.inventory_2_outlined,
            'Low stock alert',
            '${medicine.name} needs restocking',
            _warningColor,
            medicine,
          )),
          SizedBox(height: responsiveVertical(24)),
        ],
        if (expiredMeds.isNotEmpty) ...[
          Padding(
            padding: EdgeInsets.only(bottom: responsiveVertical(16)),
            child: Text(
              'Expiring Soon',
              style: TextStyle(
                fontSize: responsiveSize(16),
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
          ),
          ...expiredMeds.map((medicine) => _buildNotificationItem(
            Icons.calendar_today_outlined,
            'Expiring soon',
            '${medicine.name} expires on ${medicine.expiryDate!.day}/${medicine.expiryDate!.month}/${medicine.expiryDate!.year}',
            Color(0xFFEF4444),
            medicine,
          )),
        ],
      ],
    );
  }

  Widget _buildNotificationItem(IconData icon, String title, String subtitle, Color color, Medicine medicine) {
    return Animate(
      effects: [
        FadeEffect(duration: Duration(milliseconds: 500)),
        SlideEffect(
          duration: Duration(milliseconds: 500),
          begin: Offset(0, 0.5),
          end: Offset.zero,
        ),
      ],
      child: GestureDetector(
        onTap: () {
          Navigator.pop(context);
          _showMedicineDetails(medicine);
        },
        child: Container(
          margin: EdgeInsets.only(bottom: responsiveVertical(12)),
          padding: EdgeInsets.all(responsiveHorizontal(16)),
          decoration: BoxDecoration(
            color: color.withOpacity(0.05),
            borderRadius: BorderRadius.circular(responsiveHorizontal(20)),
            border: Border.all(color: color.withOpacity(0.1)),
          ),
          child: Row(
            children: [
              Container(
                width: responsiveSize(44),
                height: responsiveSize(44),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(responsiveHorizontal(14)),
                ),
                child: Icon(icon, color: color, size: responsiveSize(22)),
              ),
              SizedBox(width: responsiveHorizontal(16)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: responsiveSize(15),
                        fontWeight: FontWeight.w600,
                        color: _textPrimary,
                      ),
                    ),
                    SizedBox(height: responsiveVertical(4)),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: responsiveSize(13),
                        color: _textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: _textSecondary, size: responsiveSize(20)),
            ],
          ),
        ),
      ),
    );
  }

  void _showMedicineDetails(Medicine medicine) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MedicineDetailsModal(
        medicine: medicine,
        onUpdate: _loadData,
      ),
    );
  }

  Future<void> _navigateToAddMedicine() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddMedicineScreen()),
    );

    if (result == true) {
      await _loadData();
    }
  }

  Future<void> _navigateToTakeDose(Medicine medicine) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TakeDoseScreen(medicine: medicine)),
    );

    if (result == true) {
      await _loadData();
    }
  }

  Color _getMedicineColor(String type) {
    switch (type.toLowerCase()) {
      case 'tablet':
        return const Color(0xFF4A90E2);
      case 'syrup':
        return const Color(0xFF9013FE);
      case 'drops':
        return const Color(0xFF00BFA6);
      case 'cream':
        return const Color(0xFFF5A623);
      case 'capsule':
        return const Color(0xFF7ED321);
      default:
        return const Color(0xFF4A90E2);
    }
  }

  IconData _getMedicineIcon(String type) {
    switch (type.toLowerCase()) {
      case 'tablet':
        return Icons.medication_rounded;
      case 'syrup':
        return Icons.local_drink_rounded;
      case 'injection':
        return Icons.vaccines_rounded;
      case 'capsule':
        return Icons.medication_liquid_rounded;
      case 'ointment':
        return Icons.rounded_corner;
      default:
        return Icons.medication_rounded;
    }
  }
}

class MedicineDetailsModal extends StatelessWidget {
  final Medicine medicine;
  final VoidCallback onUpdate;

  const MedicineDetailsModal({Key? key, required this.medicine, required this.onUpdate}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;
    final scaleFactor = isTablet ? 1.2 : 1.0;

    double responsiveSize(double size) => size * scaleFactor;
    double responsiveHorizontal(double size) => size * (isTablet ? 1.3 : 1.0);

    final color = _getMedicineColor(medicine.type);
    final dayName = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][DateTime.now().weekday - 1];
    final scheduledToday = medicine.weeklySchedule?[dayName] ?? medicine.doseTimes.length;

    return Container(
      height: screenHeight * 0.85,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(responsiveHorizontal(32))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 40,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(
                top: responsiveHorizontal(12),
                left: responsiveHorizontal(16),
                right: responsiveHorizontal(16)
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: responsiveHorizontal(4),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(responsiveHorizontal(2)),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close, size: responsiveSize(24)),
                ),
              ],
            ),
          ),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: responsiveHorizontal(24)),
            child: Row(
              children: [
                Container(
                  width: responsiveSize(64),
                  height: responsiveSize(64),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        color.withOpacity(0.2),
                        color.withOpacity(0.1),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(responsiveHorizontal(20)),
                  ),
                  child: Icon(
                    _getMedicineIcon(medicine.type),
                    color: color,
                    size: responsiveSize(32),
                  ),
                ),
                SizedBox(width: responsiveHorizontal(16)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        medicine.name,
                        style: TextStyle(
                          fontSize: responsiveSize(22),
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E1E1E),
                        ),
                      ),
                      Text(
                        medicine.type,
                        style: TextStyle(
                          fontSize: responsiveSize(14),
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: responsiveHorizontal(24)),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: responsiveHorizontal(24)),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TakeDoseScreen(medicine: medicine),
                        ),
                      ).then((_) => onUpdate());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: responsiveHorizontal(16)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(responsiveHorizontal(16)),
                      ),
                      elevation: 0,
                    ),
                    icon: Icon(Icons.medical_services_rounded, size: responsiveSize(20)),
                    label: Text(
                      'Take Dose',
                      style: TextStyle(
                        fontSize: responsiveSize(15),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: responsiveHorizontal(12)),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditMedicineScreen(medicine: medicine),
                        ),
                      ).then((_) => onUpdate());
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: color,
                      side: BorderSide(color: color),
                      padding: EdgeInsets.symmetric(vertical: responsiveHorizontal(16)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(responsiveHorizontal(16)),
                      ),
                    ),
                    icon: Icon(Icons.edit_rounded, size: responsiveSize(20)),
                    label: Text(
                      'Edit',
                      style: TextStyle(
                        fontSize: responsiveSize(15),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: responsiveHorizontal(24)),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: responsiveHorizontal(24)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailSection(
                    context: context,  // Pass context from build method

                    title: 'Medicine Details',
                    children: [
                      _buildDetailRow('Dosage', medicine.dosage, context),
                      if (medicine.strength.isNotEmpty) _buildDetailRow('Strength', medicine.strength, context),
                      _buildDetailRow('Stock', medicine.stockDisplay, context),
                      _buildDetailRow("Today's Doses", '$scheduledToday dose${scheduledToday == 1 ? '' : 's'}', context),
                      _buildDetailRow('Quantity Mode', medicine.quantityMode, context),
                      if (medicine.expiryDate != null) _buildDetailRow(
                        'Expiry Date',
                        '${medicine.expiryDate!.day}/${medicine.expiryDate!.month}/${medicine.expiryDate!.year}', context,
                      ),
                    ],
                  ),

                  SizedBox(height: responsiveHorizontal(24)),

                  _buildDetailSection(
                    context: context,  // Pass context from build method

                    title: 'Schedule Times',
                    children: [
                      if (medicine.doseTimes.isNotEmpty)
                        Wrap(
                          spacing: responsiveHorizontal(8),
                          runSpacing: responsiveHorizontal(8),
                          children: medicine.doseTimes.map((time) => Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: responsiveHorizontal(12),
                                vertical: responsiveHorizontal(8)
                            ),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(responsiveHorizontal(12)),
                              border: Border.all(color: color.withOpacity(0.2)),
                            ),
                            child: Text(
                              time,
                              style: TextStyle(
                                fontSize: responsiveSize(13),
                                fontWeight: FontWeight.w600,
                                color: color,
                              ),
                            ),
                          )).toList(),
                        )
                      else
                        Text(
                          'No schedule set',
                          style: TextStyle(color: Colors.grey, fontSize: responsiveSize(14)),
                        ),
                    ],
                  ),

                  SizedBox(height: responsiveHorizontal(40)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailSection({required BuildContext context, required String title, required List<Widget> children}) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final scaleFactor = isTablet ? 1.2 : 1.0;

    double responsiveSize(double size) => size * scaleFactor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: responsiveSize(18),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1E1E1E),
          ),
        ),
        SizedBox(height: responsiveSize(16)),
        ...children,
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final scaleFactor = isTablet ? 1.2 : 1.0;

    double responsiveSize(double size) => size * scaleFactor;

    return Padding(
      padding: EdgeInsets.only(bottom: responsiveSize(12)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: responsiveSize(14),
              color: const Color(0xFF64748B),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: responsiveSize(14),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1E1E1E),
            ),
          ),
        ],
      ),
    );
  }

  Color _getMedicineColor(String type) {
    switch (type.toLowerCase()) {
      case 'tablet':
        return const Color(0xFF6366F1);
      case 'syrup':
        return const Color(0xFF8B5CF6);
      case 'drops':
        return const Color(0xFF10B981);
      case 'cream':
        return const Color(0xFFF5A623);
      default:
        return const Color(0xFF6366F1);
    }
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