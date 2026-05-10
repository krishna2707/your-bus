import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'route_search_screen.dart';
import 'favorites_screen.dart';
import 'saved_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  final String? sourceCityId;
  final String? sourceCityName;
  final int initialIndex;

  const MainScreen({
    super.key,
    this.sourceCityId,
    this.sourceCityName,
    this.initialIndex = 0,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      RouteSearchScreen(
        sourceCityId: widget.sourceCityId,
        sourceCityName: widget.sourceCityName,
        isInsideMain: true,
      ),
      const FavoritesScreen(isInsideMain: true),
      const SavedScreen(isInsideMain: true),
      const ProfileScreen(isInsideMain: true),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.primary.withOpacity(0.2))),
        ),
        child: BottomNavigationBar(
          backgroundColor: AppTheme.backgroundDark,
          selectedItemColor: AppTheme.primary,
          unselectedItemColor: Colors.grey[600],
          type: BottomNavigationBarType.fixed,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.favorite_outline), label: 'Favorites'),
            BottomNavigationBarItem(icon: Icon(Icons.bookmark_outline), label: 'Saved'),
            BottomNavigationBarItem(icon: Icon(Icons.account_circle_outlined), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
