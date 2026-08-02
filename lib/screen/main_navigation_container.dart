import 'package:flutter/material.dart';

import 'merchant_finder.dart';
import 'route_planner.dart';
import 'history_screen.dart';
import 'data_configuration_screen.dart';

// 🚀 Added single safe import
import '../l10n/app_localizations.dart';

class MainNavigationContainer extends StatefulWidget {
  const MainNavigationContainer({super.key});

  @override
  State<MainNavigationContainer> createState() =>
      _MainNavigationContainerState();
}

class _MainNavigationContainerState extends State<MainNavigationContainer> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const MerchantFinderScreen(),
    const RoutePlannerScreen(),
    const HistoryScreen(),
    const DataConfigurationScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // 🚀 Initialize localization
    final l10n = AppLocalizations.of(context)!;
    const Color myBlue = Color(0xFF003366);

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        selectedItemColor: myBlue,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        // 🚀 Removed 'const' from this array since l10n is dynamic
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.search),
            label: l10n.navFinder,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.explore),
            label: l10n.navRoute,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.history),
            label: l10n.navHistory,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.tune),
            label: l10n.navData,
          ),
        ],
      ),
    );
  }
}
