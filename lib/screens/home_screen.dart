import 'package:flutter/material.dart';
import 'community_screen.dart';
import 'dashboard_screen.dart';
import 'receipt_history_screen.dart';
import 'scanner_screen.dart';
import 'ai_chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  int _currentIndex = 0;

  final List<Widget> _screens = [
    const CommunityScreen(),
    const DashboardScreen(),
    const AiChatScreen(),
    const ReceiptHistoryScreen(),
    const ScannerScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.people), label: "Community"),
          BottomNavigationBarItem(
              icon: Icon(Icons.pie_chart), label: "Dashboard"),
          BottomNavigationBarItem(
              icon: Icon(Icons.chat), label: "AI Chat"),
          BottomNavigationBarItem(
              icon: Icon(Icons.receipt), label: "History"),
          BottomNavigationBarItem(
              icon: Icon(Icons.camera_alt), label: "Scan"),
        ],
      ),
    );
  }
}
