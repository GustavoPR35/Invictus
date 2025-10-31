import 'package:flutter/material.dart';
import 'package:invictus/core/models/diet_model.dart';
import 'package:invictus/core/models/selectable_item.dart';
import 'package:invictus/core/models/selection_type.dart';
import 'package:invictus/core/services/firestore_service.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/views/searchselector_screen.dart';
import 'package:invictus/presentation/viewmodels/dietas_viewmodel.dart';
import 'package:invictus/presentation/widgets/week_calendar.dart';
import 'package:invictus/presentation/widgets/food_list.dart';
import 'package:invictus/core/models/food_item.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DietasPage extends StatelessWidget {
  DietasPage({Key? key}) : super(key: key);

  final foodService = FirestoreService();

  // Widget _buildDietSelector(BuildContext context, DietasViewModel viewModel) {
  //   final theme = Theme.of(context);

  //   return PopupMenuButton<DietModel>(
  //     onSelected: (DietModel diet) {
  //       if (diet.id == 'new_diet') {
  //         _showCreateDietDialog(context, viewModel);
  //       } else {
  //         viewModel.selectDiet(diet);
  //       }
  //     },
  //     child: Row(
  //       mainAxisSize: MainAxisSize.min,
  //       children: [
  //         Flexible(
  //           child: Text(
  //             viewModel.selectedDiet.name, // Lê o nome da dieta selecionada
  //             style: theme.textTheme.titleLarge?.copyWith(
  //               fontWeight: FontWeight.bold,
  //               color: theme.colorScheme.onPrimary,
  //             ),
  //             overflow: TextOverflow.ellipsis,
  //           ),
  //         ),
  //         Icon(Icons.arrow_drop_down, color: theme.colorScheme.onPrimary),
  //       ],
  //     ),
  //     itemBuilder: (BuildContext context) {
  //       List<PopupMenuEntry<DietModel>> items = [];

  //       // Constrói os itens da lista lendo o estado do ViewModel
  //       for (var diet in viewModel.userDiets) {
  //         items.add(
  //           PopupMenuItem<DietModel>(
  //             value: diet,
  //             child: Text(
  //               diet.name,
  //               style: TextStyle(
  //                 fontWeight: viewModel.selectedDiet.id == diet.id
  //                     ? FontWeight.bold
  //                     : FontWeight.normal,
  //               ),
  //             ),
  //           ),
  //         );
  //       }

  //       items.add(const PopupMenuDivider());

  //       // Botão de Criar Nova Dieta
  //       items.add(
  //         PopupMenuItem<DietModel>(
  //           value: DietModel(id: 'new_diet', name: 'Criar Nova Dieta'),
  //           child: Row(
  //             children: [
  //               Icon(Icons.add, color: theme.colorScheme.primary),
  //               const SizedBox(width: 8),
  //               Text(
  //                 'Criar Nova Dieta',
  //                 style: TextStyle(color: theme.colorScheme.primary),
  //               ),
  //             ],
  //           ),
  //         ),
  //       );
  //       return items;
  //     },
  //   );
  // }

  // void _showCreateDietDialog(BuildContext context, DietasViewModel viewModel) {
  //   final TextEditingController nameController = TextEditingController();

  //   showDialog(
  //     context: context,
  //     builder: (context) {
  //       return AlertDialog(
  //         title: Text('Criar Nova Dieta'),
  //         content: TextField(
  //           controller: nameController,
  //           autofocus: true,
  //           decoration: InputDecoration(hintText: 'Nome da dieta'),
  //         ),
  //         actions: [
  //           TextButton(
  //             onPressed: () => Navigator.of(context).pop(),
  //             child: Text('Cancelar'),
  //           ),
  //           TextButton(
  //             onPressed: () {
  //               // Chama a ação no ViewModel
  //               viewModel.createNewDiet(nameController.text);
  //               Navigator.of(context).pop();
  //             },
  //             child: Text('Salvar'),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    final userViewModel = Provider.of<UserViewModel>(context, listen: true);
    const consumedCals = 1247;
    const totalCals = 2100;
    const carbs = 156;
    const protein = 87;
    const fats = 45;
    // Sample food data
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text("Dietas"), centerTitle: false),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Week Calendar
            WeekCalendar(
              onDaySelected: (DateTime selectedDate) {
                // Handle day selection
              },
            ),
            // Existing content
            CalorieTracker(
              consumedCals: consumedCals,
              totalCals: totalCals,
              carbs: carbs,
              fats: fats,
              protein: protein,
            ),
            FilledButton(
              onPressed: () {
                //openFoodSelector(context);
              },
              child: Text("Adicionar comida"),
            ),
            SizedBox(height: 16.0),
            // Food List
            FoodList(title: 'Café da Manhã', foods: breakfastFoods),
            SizedBox(height: 16.0),
            FoodList(title: 'Almoço', foods: lunchFoods),
            SizedBox(height: 16.0),
            FoodList(title: 'Lanche', foods: snackFoods),
            SizedBox(height: 16.0),
            FoodList(title: 'Jantar', foods: dinnerFoods),
            SizedBox(height: 128.0),
          ],
        ),
      ),
    );
  }
}

class CalorieTracker extends StatefulWidget {
  const CalorieTracker({
    super.key,
    required this.consumedCals,
    required this.totalCals,
    required this.carbs,
    required this.fats,
    required this.protein,
  });

  final num consumedCals;
  final num totalCals;
  final num carbs;
  final num fats;
  final num protein;

  @override
  State<CalorieTracker> createState() => _CalorieTrackerState();
}

class _CalorieTrackerState extends State<CalorieTracker> {
  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.surface;
    final gradientTop = Theme.of(context).colorScheme.surfaceBright;
    final gradientBottom = Theme.of(context).colorScheme.surfaceDim;
    
    return Container(
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            gradientTop,
            gradientBottom,
          ],
        ),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Column(
        children: [
          // Total Calories
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: [
                  Text(
                    'Calorias Consumidas',
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 20,
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "${widget.consumedCals}",
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 38,
                        ),
                      ),
                      Text(
                        '/',
                        style: TextStyle(color: textColor, fontSize: 20),
                      ),

                      Text(
                        "${widget.totalCals} kcal",
                        style: TextStyle(color: textColor, fontSize: 16),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(width: 8),

              Container(
                padding: EdgeInsets.all(30),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: textColor, width: 2),
                ),
                child: Center(
                  child: Text(
                    '${(widget.consumedCals / widget.totalCals * 100).round()}%',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          // Macronutrient breakdown
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: [
                  Text(
                    "${widget.carbs}g",
                    style: TextStyle(
                      color: textColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'Carboidratos',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  Text(
                    "${widget.protein}g",
                    style: TextStyle(
                      color: textColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'Proteínas',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  Text(
                    "${widget.fats}g",
                    style: TextStyle(
                      color: textColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'Gorduras',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

final List<FoodItem> breakfastFoods = [
  const FoodItem(
    name: 'Café da Manhã',
    quantity: 1,
    quantityType: 'xícara',
    kcalPerUnit: 5,
  ),
  const FoodItem(
    name: 'Pão Integral',
    quantity: 2,
    quantityType: 'fatias',
    kcalPerUnit: 69,
  ),
  const FoodItem(
    name: 'Leite Desnatado',
    quantity: 200,
    quantityType: 'ml',
    kcalPerUnit: 0.35,
  ),
  const FoodItem(
    name: 'Banana',
    quantity: 1,
    quantityType: 'unidade',
    kcalPerUnit: 105,
  ),
];

final List<FoodItem> lunchFoods = [
  const FoodItem(
    name: 'Arroz Integral',
    quantity: 1,
    quantityType: 'porção',
    kcalPerUnit: 130,
  ),
  const FoodItem(
    name: 'Feijão Preto',
    quantity: 1,
    quantityType: 'concha',
    kcalPerUnit: 90,
  ),
  const FoodItem(
    name: 'Frango Grelhado',
    quantity: 150,
    quantityType: 'gramas',
    kcalPerUnit: 165,
  ),
  const FoodItem(
    name: 'Salada de Alface',
    quantity: 1,
    quantityType: 'porção',
    kcalPerUnit: 10,
  ),
  const FoodItem(
    name: 'Tomate',
    quantity: 1,
    quantityType: 'unidade',
    kcalPerUnit: 22,
  ),
];

final List<FoodItem> snackFoods = [
  // const FoodItem(
  //   name: 'Iogurte Natural',
  //   quantity: 1,
  //   quantityType: 'potinho',
  //   kcalPerUnit: 50,
  // ),
  // const FoodItem(
  //   name: 'Granola',
  //   quantity: 30,
  //   quantityType: 'gramas',
  //   kcalPerUnit: 120,
  // ),
  // const FoodItem(
  //   name: 'Maçã',
  //   quantity: 1,
  //   quantityType: 'unidade',
  //   kcalPerUnit: 52,
  // ),
  // const FoodItem(
  //   name: 'Castanha de Caju',
  //   quantity: 20,
  //   quantityType: 'gramas',
  //   kcalPerUnit: 110,
  // ),
];

final List<FoodItem> dinnerFoods = [
  const FoodItem(
    name: 'Sopa de Legumes',
    quantity: 1,
    quantityType: 'tigela',
    kcalPerUnit: 80,
  ),
  const FoodItem(
    name: 'Peixe Assado',
    quantity: 150,
    quantityType: 'gramas',
    kcalPerUnit: 120,
  ),
  const FoodItem(
    name: 'Purê de Batata Doce',
    quantity: 100,
    quantityType: 'gramas',
    kcalPerUnit: 90,
  ),
  const FoodItem(
    name: 'Espinafre Refogado',
    quantity: 1,
    quantityType: 'porção',
    kcalPerUnit: 25,
  ),
];
