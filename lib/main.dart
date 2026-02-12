import 'package:flutter/material.dart';
import 'package:royal_bikes/screens/admin_dashboard_screen.dart';
import 'package:royal_bikes/screens/rental_screen.dart';
import 'package:royal_bikes/services/rental_controller.dart';

void main() {
  runApp(const RoyalBikesApp());
}

class RoyalBikesApp extends StatefulWidget {
  const RoyalBikesApp({super.key});

  @override
  State<RoyalBikesApp> createState() => _RoyalBikesAppState();
}

class _RoyalBikesAppState extends State<RoyalBikesApp> {
  final RentalController _controller = RentalController();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ROYAL BIKES',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('ROYAL BIKES'),
        ),
        body: ValueListenableBuilder<int>(
          valueListenable: _controller.tabIndex,
          builder: (context, tab, _) {
            return IndexedStack(
              index: tab,
              children: [
                RentalScreen(controller: _controller),
                AdminDashboardScreen(controller: _controller),
              ],
            );
          },
        ),
        bottomNavigationBar: ValueListenableBuilder<int>(
          valueListenable: _controller.tabIndex,
          builder: (context, tab, _) {
            return NavigationBar(
              selectedIndex: tab,
              onDestinationSelected: (index) => _controller.tabIndex.value = index,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.pedal_bike),
                  label: 'Rent',
                ),
                NavigationDestination(
                  icon: Icon(Icons.admin_panel_settings),
                  label: 'Admin',
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
