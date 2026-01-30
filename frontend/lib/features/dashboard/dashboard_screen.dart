import 'package:flutter/material.dart';

import '../opportunities/opportunities_screen.dart';
import '../tasks/task_management_screen.dart';
import '../notifications/notifications_screen.dart';
import '../impact/impact_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  String get userId =>
      ModalRoute.of(context)?.settings.arguments as String? ?? 'demo_user';

  List<Widget> get _screens => [
    OpportunitiesScreen(userId: userId),
    TaskManagementScreen(userId: userId),
    NotificationsScreen(userId: userId),
    ImpactScreen(userId: userId),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
      late String userId;
      late List<Widget> _screens;

      @override
      void didChangeDependencies() {
        super.didChangeDependencies();
        userId = ModalRoute.of(context)?.settings.arguments as String? ?? 'demo_user';
        _screens = [
          OpportunitiesScreen(userId: userId),
          TaskManagementScreen(userId: userId),
          NotificationsScreen(userId: userId),
          ImpactScreen(userId: userId),
        ];
      }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Opportunities',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Tasks'),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notifications',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.emoji_events),
            label: 'Impact',
          ),
        ],
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
