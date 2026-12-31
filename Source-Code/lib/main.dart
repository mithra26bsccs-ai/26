import 'package:flutter/material.dart';
import 'screens/explore_screen.dart';
import 'screens/groups_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/travel_buddies_screen.dart';
import 'screens/trips_screen.dart';
import 'state/trip_store.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RoadTripPalsApp());
}

class RoadTripPalsApp extends StatefulWidget {
  const RoadTripPalsApp({super.key});

  @override
  State<RoadTripPalsApp> createState() => _RoadTripPalsAppState();
}

class _RoadTripPalsAppState extends State<RoadTripPalsApp> {
  final TripStore _store = TripStore();
  int _tabIndex = 0;
  bool _showSplash = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _store.load();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Road Trip Pals',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: ThemeMode.system,
      home: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          if (_showSplash || !_store.isLoaded) {
            return SplashScreen(
              onFinished: () {
                if (mounted) setState(() => _showSplash = false);
              },
            );
          }
          if (!_isLoggedIn) {
            return LoginScreen(
              onLoginSuccess: () {
                if (mounted) setState(() => _isLoggedIn = true);
              },
            );
          }
          return Scaffold(
            body: IndexedStack(
              index: _tabIndex,
              children: [
                HomeScreen(
                  store: _store,
                  onOpenTrips: () => setState(() => _tabIndex = 1),
                ),
                TripsScreen(store: _store),
                ExploreScreen(
                  store: _store,
                  onTripCloned: () => setState(() => _tabIndex = 1),
                ),
                const TravelBuddiesScreen(),
                const GroupsScreen(),
                const ProfileScreen(),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _tabIndex,
              onDestinationSelected: (i) => setState(() => _tabIndex = i),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.directions_car_outlined),
                  selectedIcon: Icon(Icons.directions_car_rounded),
                  label: 'My Trips',
                ),
                NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore_rounded),
                  label: 'Explore',
                ),
                NavigationDestination(
                  icon: Icon(Icons.group_outlined),
                  selectedIcon: Icon(Icons.group_rounded),
                  label: 'Buddies',
                ),
                NavigationDestination(
                  icon: Icon(Icons.groups_outlined),
                  selectedIcon: Icon(Icons.groups_rounded),
                  label: 'Groups',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'Profile',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
