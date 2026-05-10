import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/firebase_service.dart';
import '../models/bus_data_models.dart';
import 'results_screen.dart';
import 'favorites_screen.dart';
import 'saved_screen.dart';
import 'profile_screen.dart';

class RouteSearchScreen extends StatefulWidget {
  final String? sourceCityId;
  final String? sourceCityName;

  final bool isInsideMain;

  const RouteSearchScreen({
    super.key,
    this.sourceCityId,
    this.sourceCityName,
    this.isInsideMain = false,
  });

  @override
  State<RouteSearchScreen> createState() => _RouteSearchScreenState();
}

class _RouteSearchScreenState extends State<RouteSearchScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  late final TextEditingController _fromController;
  final TextEditingController _toController = TextEditingController();
  
  String? _selectedFromStopId;
  String? _selectedToStopId;

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectedFromStopId = widget.sourceCityId;
    _fromController = TextEditingController(
      text: widget.sourceCityName ?? 'Current Location',
    );
  }

  void _onNavTap(int index) {
    if (widget.isInsideMain) return;
    if (index == _currentIndex) return;
    
    Widget nextScreen;
    switch (index) {
      case 1:
        nextScreen = const FavoritesScreen();
        break;
      case 2:
        nextScreen = const SavedScreen();
        break;
      case 3:
        nextScreen = const ProfileScreen();
        break;
      default:
        return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => nextScreen),
    );
  }

  void _swapLocations() {
    String tempText = _fromController.text;
    String? tempId = _selectedFromStopId;
    
    setState(() {
      _fromController.text = _toController.text;
      _selectedFromStopId = _selectedToStopId;
      
      _toController.text = tempText;
      _selectedToStopId = tempId;
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.primary,
              onPrimary: Colors.white,
              surface: AppTheme.surfaceDark,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    _buildSearchCard(),
                    const SizedBox(height: 32),
                    _buildRecentSearches(),
                    const SizedBox(height: 32),
                    _buildPromotionalBanner(),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: widget.isInsideMain ? null : _buildBottomNav(),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.directions_bus, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              const Text(
                'YourBus',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
            style: IconButton.styleFrom(
              backgroundColor: Colors.grey.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFromField(),
              const SizedBox(height: 16),
              _buildToField(),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectDate(context),
                      child: _buildInputField(
                        label: 'Date',
                        hint: '${_selectedDate.day} ${_getMonthName(_selectedDate.month)}',
                        icon: Icons.calendar_today,
                        isReadOnly: true,
                        enabled: false,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectTime(context),
                      child: _buildInputField(
                        label: 'Time',
                        hint: _selectedTime.format(context),
                        icon: Icons.schedule,
                        isReadOnly: true,
                        enabled: false,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ResultsScreen(
                        from: _fromController.text,
                        to: _toController.text,
                        sourceStopId: _selectedFromStopId ?? '',
                        destinationStopId: _selectedToStopId ?? '',
                        selectedDate: _selectedDate,
                        selectedTime: _selectedTime,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search),
                    SizedBox(width: 8),
                    Text(
                      'Search Buses',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            right: 12,
            top: 60,
            child: GestureDetector(
              onTap: _swapLocations,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.backgroundDark, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.swap_vert, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  Widget _buildFromField() {
    return _buildAutocompleteField(
      label: 'From',
      controller: _fromController,
      icon: Icons.my_location,
      iconColor: AppTheme.primary,
      hint: 'Current Location',
      onSelected: (stop) {
        setState(() {
          _selectedFromStopId = stop.id;
        });
      },
    );
  }

  Widget _buildToField() {
    return _buildAutocompleteField(
      label: 'To',
      controller: _toController,
      icon: Icons.location_on,
      iconColor: Colors.grey,
      hint: 'Enter destination',
      onSelected: (stop) {
        setState(() {
          _selectedToStopId = stop.id;
        });
      },
    );
  }

  Widget _buildAutocompleteField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    required Function(BusStop) onSelected,
    Color iconColor = Colors.grey,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 6.0),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey[400],
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) => Autocomplete<BusStop>(
            displayStringForOption: (BusStop stop) => stop.fullLocation,
            optionsBuilder: (TextEditingValue textEditingValue) async {
              if (textEditingValue.text == '') {
                return const Iterable<BusStop>.empty();
              }
              return await _firebaseService.searchLocations(textEditingValue.text);
            },
            onSelected: onSelected,
            fieldViewBuilder: (context, fieldController, focusNode, onFieldSubmitted) {
              // Sync external controller with field controller
              if (fieldController.text != controller.text && controller.text.isNotEmpty) {
                fieldController.text = controller.text;
              }
              
              fieldController.addListener(() {
                if (controller.text != fieldController.text) {
                  controller.text = fieldController.text;
                }
              });

              return TextField(
                controller: fieldController,
                focusNode: focusNode,
                decoration: InputDecoration(
                  hintText: hint,
                  prefixIcon: Icon(icon, color: iconColor),
                  filled: true,
                  fillColor: Colors.grey.withOpacity(0.1),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                ),
                style: const TextStyle(fontWeight: FontWeight.w500),
              );
            },
            optionsViewBuilder: (context, onSelected, options) {
              return Align(
                alignment: Alignment.topLeft,
                child: Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(8),
                  color: AppTheme.surfaceDark,
                  child: Container(
                    width: constraints.maxWidth,
                    constraints: const BoxConstraints(maxHeight: 250),
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: options.length,
                      itemBuilder: (BuildContext context, int index) {
                        final BusStop option = options.elementAt(index);
                        return ListTile(
                          title: Text(
                            option.fullLocation,
                            style: const TextStyle(color: Colors.white, fontSize: 13),
                          ),
                          onTap: () => onSelected(option),
                          hoverColor: AppTheme.primary.withOpacity(0.1),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInputField({
    required String label,
    TextEditingController? controller,
    required IconData icon,
    required String hint,
    Color iconColor = Colors.grey,
    bool isReadOnly = false,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 6.0),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey[400],
            ),
          ),
        ),
        TextField(
          controller: controller,
          readOnly: isReadOnly,
          enabled: enabled,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: iconColor),
            filled: true,
            fillColor: Colors.grey.withOpacity(0.1),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
          ),
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
      ],
    );
  }


  Widget _buildRecentSearches() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Searches',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () {},
              child: const Text(
                'Clear all',
                style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildRecentSearchTile('Downtown Terminal → Airport Plaza', '2 adults • Yesterday'),
        const SizedBox(height: 12),
        Opacity(
          opacity: 0.5,
          child: _buildRecentSearchTile('Central Station → Green Valley', '1 adult • 2 days ago'),
        ),
      ],
    );
  }

  Widget _buildRecentSearchTile(String route, String details) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.history, color: Colors.grey),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  route,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                Text(
                  details,
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildPromotionalBanner() {
    return Container(
      height: 128,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        image: const DecorationImage(
          image: NetworkImage('https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?q=80&w=2069&auto=format&fit=crop'),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [AppTheme.primary, Colors.blue[800]!.withOpacity(0.8)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Save 20% on First Trip',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Use code: NEWRIDER',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.primary.withOpacity(0.2))),
      ),
      child: BottomNavigationBar(
        backgroundColor: AppTheme.backgroundDark,
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: Colors.grey[600],
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: _onNavTap,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_outline), label: 'Favorites'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark_outline), label: 'Saved'),
          BottomNavigationBarItem(icon: Icon(Icons.account_circle_outlined), label: 'Profile'),
        ],
      ),
    );
  }
}
