import 'package:flutter/material.dart';
import 'features/auth/auth_screen.dart';
import 'features/profile/profile_setup_screen.dart';
import 'features/dashboard/dashboard_screen.dart';

void main() {
  runApp(const VolunteerLinkApp());
}

class VolunteerLinkApp extends StatelessWidget {
  const VolunteerLinkApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VolunteerLink',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/',
      routes: {
        '/': (context) => const AuthScreen(),
        '/profile-setup': (context) => const ProfileSetupScreen(),
        '/dashboard': (context) => const DashboardScreen(),
      },
    );
  }
}
