import 'package:flutter/material.dart';
import 'package:invictus/app/pages/dietas_page.dart';
import 'package:invictus/app/pages/treinos_page.dart';
import 'package:invictus/app/pages/home_page.dart';
import 'package:invictus/app/pages/mais_page.dart';
import 'package:invictus/app/pages/chatbot_page.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/views/loading_screen.dart';
import 'package:invictus/presentation/widgets/navigation/custom_bottom_app_bar.dart';
import 'package:provider/provider.dart';
import 'package:invictus/app/pages/registrar_alimento_page.dart';
import 'package:invictus/app/pages/adicionar_exercicio_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  bool _isLoadingData = true;
  int _selectedIndex = 0;
  static List<Widget> _widgetOptions = <Widget>[
    HomePage(),
    TreinosPage(),
    DietasPage(),
    MaisPage(),
  ];

  static const List<IconData> _icons = <IconData>[
    Icons.home,
    Icons.fitness_center,
    Icons.restaurant,
    Icons.more_horiz,
  ];

  static const List<String> _tooltips = <String>[
    "Home",
    "Treinos",
    "Dietas",
    "Mais opções",
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchUserData();
    });
  }

  Future<void> _fetchUserData() async {
    final userViewModel = Provider.of<UserViewModel>(context, listen: false);
    await userViewModel.loadUserData();
    if (mounted) {
      setState(() {
        _isLoadingData = false;
      });
    }
  }

  void _onItemTapped(int index) {
    if (index == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => MaisPage()),
      );
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  Widget _navItem(int index, IconData icon, Color color, Color notSelected) {
    final isSelected = _selectedIndex == index;
    return IconButton(
      iconSize: 24,
      padding: EdgeInsets.zero,
      tooltip: _tooltips[index],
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
    final buttonColor = Theme.of(context).colorScheme.surfaceDim;

    if (_isLoadingData) {
      return const LoadingScreen();
    }
    return Consumer<UserViewModel>(
      builder: (context, userViewModel, child) {
        return Scaffold(
          body: Stack(
            children: [
              Center(child: _widgetOptions.elementAt(_selectedIndex)),
              // Chatbot button at top right of bottom bar
              Positioned(
                right: 30,
                bottom: 75,
                child: Container(
                  decoration: BoxDecoration(
                    color: buttonColor,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    padding: const EdgeInsets.all(12),
                    constraints: const BoxConstraints(),
                    icon: Icon(Icons.chat, color: textColor, size: 30),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ChatbotPage(),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
          extendBody: true,
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          floatingActionButton: FloatingActionButton(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadiusGeometry.circular(90),
            ),
            backgroundColor: buttonColor,
            child: Icon(Icons.add, color: textColor),
            onPressed: () {
              showDialog(
                context: context,
                barrierDismissible: true, // Fecha ao tocar fora
                builder: (BuildContext context) {
                  final colorScheme = Theme.of(context).colorScheme;
                  return Dialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    backgroundColor: colorScheme.surface,
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Escolha uma opção',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.restaurant, size: 24),
                            label: const Text('Registrar alimentos'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorScheme.surface,
                              foregroundColor: colorScheme.onSurface,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(context); // Fecha o popup
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const RegistrarAlimentoPage(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.fitness_center, size: 24),
                            label: const Text('Adicionar Exercício'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorScheme.surface,
                              foregroundColor: colorScheme.onSurface,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(context); // Fecha o popup
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AdicionarExercicioPage(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
          bottomNavigationBar: Container(
            height: 48,
            margin: EdgeInsets.only(left: 15, right: 15, bottom: 15),
            child: ClipRRect(
              borderRadius: BorderRadiusGeometry.circular(20),
              child: CustomBottomAppBar(
                height: 48,
                positionInHorizontal: (0.0 - 15),
                padding: EdgeInsets.zero,
                color: navBarColor,
                shape: const CircularNotchedRectangle(),
                notchMargin: 10.0,
                clipBehavior: Clip.antiAlias,
                surfaceTintColor: Colors.transparent,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _navItem(0, _icons[0], primaryColor, notSelected),
                    _navItem(1, _icons[1], primaryColor, notSelected),
                    const SizedBox(width: 48),
                    _navItem(2, _icons[2], primaryColor, notSelected),
                    _navItem(3, _icons[3], primaryColor, notSelected),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
