import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'core/constants.dart';
import 'data/database_helper.dart';
import 'features/auth/auth_provider.dart';
import 'features/auth/login_screen.dart';
import 'features/dashboard/dashboard_provider.dart';
import 'features/employees/employee_provider.dart';
import 'features/home/home_shell.dart';
import 'features/settings/settings_provider.dart';

/// Root widget: Providers + Theme + முதல் screen தேர்வு.
class AttendanceApp extends StatelessWidget {
  const AttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MultiProvider: கீழுள்ள எல்லா screen-உம் context.read / context.watch மூலம் இவற்றை அணுகலாம்
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => EmployeeProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system, // phone-ன் Light/Dark அமைப்பைப் பின்பற்றும்
        home: const _Bootstrap(),
      ),
    );
  }
}

/// DB தயாராகும் வரை splash; பிறகு Login அல்லது Home.
class _Bootstrap extends StatefulWidget {
  const _Bootstrap();

  @override
  State<_Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<_Bootstrap> {
  // initState-ல் ஒரே ஒரு முறை உருவாக்குகிறோம் (build-ல் வைத்தால் ஒவ்வொரு rebuild-லும் மீண்டும் ஓடும்)
  late final Future<void> _init = DatabaseHelper.instance.database;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _init,
      builder: (context, snap) {
        if (snap.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Database error:\n${snap.error}', textAlign: TextAlign.center),
              ),
            ),
          );
        }
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Preparing database...'),
                ],
              ),
            ),
          );
        }
        // Consumer: AuthProvider மாறும்போது இந்தப் பகுதி மட்டும் மீண்டும் வரையப்படும்
        return Consumer<AuthProvider>(
          builder: (context, auth, child) => auth.isLoggedIn ? const HomeShell() : const LoginScreen(),
        );
      },
    );
  }
}
