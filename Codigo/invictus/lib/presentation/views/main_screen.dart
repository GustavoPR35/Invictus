import 'package:flutter/material.dart';
import 'package:invictus/app/pages/dietas_page.dart';
import 'package:invictus/app/pages/fichas_page.dart';
import 'package:invictus/app/pages/home_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  static const List<Widget> _widgetOptions = <Widget>[
    HomePage(),
    FichasPage(),
    DietasPage(),
  ];

  static const List<IconData> _icons = <IconData>[
    Icons.home,
    Icons.assignment,
    Icons.restaurant,
    Icons.more_horiz,
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _navItem(int index, IconData icon, Color color, Color notSelected) {
    final isSelected = _selectedIndex == index;
    return IconButton(
      icon: Icon(icon),
      color: (isSelected && index < 3) ? color : notSelected,
      onPressed: () => _onItemTapped(index),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final navBarColor = Theme.of(context).navigationBarTheme.backgroundColor;
    final textColor = Theme.of(context).colorScheme.surface;
    final notSelected = Theme.of(context).unselectedWidgetColor;
    return Scaffold(
      body: Center(child: _widgetOptions.elementAt(_selectedIndex)),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(90),
        ),
        backgroundColor: primaryColor,
        child: Icon(Icons.add, color: textColor),
        onPressed: () {},
      ),
      bottomNavigationBar: BottomAppBar(
        color: navBarColor,
        shape: const CircularNotchedRectangle(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _navItem(0, _icons[0], primaryColor, notSelected),
            _navItem(1, _icons[1], primaryColor, notSelected),
            _navItem(2, _icons[2], primaryColor, notSelected),
            _navItem(3, _icons[3], primaryColor, notSelected),
          ],
        ),
      ),
    );
  }
}
