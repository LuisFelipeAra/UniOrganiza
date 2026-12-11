import 'package:flutter/material.dart';
import 'activities_screen.dart';
import 'calendar_screen.dart';
import 'disciplines_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

/// Casca do app com a barra de navegação inferior (5 abas).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  static const _pages = [
    HomeScreen(),
    DisciplinesScreen(),
    ActivitiesScreen(),
    CalendarScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Início'),
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'Disciplinas'),
          NavigationDestination(icon: Icon(Icons.assignment), label: 'Atividades'),
          NavigationDestination(icon: Icon(Icons.calendar_month), label: 'Calendário'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}
