import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../dashboard/dashboard_provider.dart';
import '../dashboard/dashboard_screen.dart';
import '../employees/employees_screen.dart';
import '../settings/settings_provider.dart';
import '../settings/settings_screen.dart';

/// Login-க்குப் பிறகான முதன்மை சட்டகம்: கீழே Navigation Bar + மேலே தேர்ந்தெடுத்த tab.
/// (பழைய app-ன் Navigation Drawer-க்குப் பதிலாக mobile-க்கு ஏற்ற bottom bar.)
/// Phase 2-ல் Attendance, Phase 3-ல் Salary, Phase 4-ல் Reports tabs சேர்ப்போம்.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    // முதல் frame வரைந்த பிறகு data load செய் (initState-ல் நேரடியாக context.read பயன்படுத்தாமல்)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SettingsProvider>().load();
      context.read<DashboardProvider>().load();
    });
  }

  void _select(int i) {
    setState(() => _index = i);
    if (i == 0) context.read<DashboardProvider>().load(); // Dashboard-க்கு வரும்போது புதிய எண்கள்
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack: எல்லா tab-ஐயும் உயிரோடு வைத்து, தேர்ந்ததை மட்டும் காட்டும் (scroll நிலை இழக்காது)
      body: IndexedStack(
        index: _index,
        children: const [DashboardScreen(), EmployeesScreen(), SettingsScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(
              icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'Employees'),
          NavigationDestination(
              icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
