import 'package:flutter/material.dart';
import 'package:tasksnap_app/screens/add_task_screen.dart';
import 'package:tasksnap_app/screens/profile_screen.dart';
import 'home_screen.dart';
import 'calendar_screen.dart';

class NavigationScreen extends StatefulWidget {
  final String userId;
  const NavigationScreen({super.key, required this.userId});

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  int _currentIndex = 0;

  static const Color kDarkBrown = Color(0xFF4E413B);
  static const Color kBeigeBackground = Color(0xFFFEF9EC);
  static const Color kCoffeeButton = Color(0xFFC48D60);

  late List<Widget> _pages;

  final List<String> _pageTitles = [
    'Mis Tareas',
    'Calendario',
    'Mi Perfil',
  ];

  @override
  void initState() {
    super.initState();
    _pages = [
      HomeScreen(userId: widget.userId),
      CalendarScreen(userId: widget.userId),
      ProfileScreen(userId: widget.userId),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 50, bottom: 20),
            color: kBeigeBackground,
            child: Text(
              _pageTitles[_currentIndex],
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: kDarkBrown,
              ),
            ),
          ),
          Expanded(child: _pages[_currentIndex]),
        ],
      ),

      floatingActionButton: _currentIndex != 2
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddTaskScreen(userId: widget.userId),
                  ),
                );
              },
              backgroundColor: kCoffeeButton,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,

      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFFFDFBF5),
        selectedItemColor: Colors.brown[600],
        unselectedItemColor: Colors.grey,
        elevation: 0,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.list_alt_rounded), label: 'Tareas'),
          BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_rounded), label: 'Calendario'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'Perfil'),
        ],
      ),
    );
  }
}
