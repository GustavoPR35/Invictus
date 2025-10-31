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
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DietasPage extends StatelessWidget {
  DietasPage({Key? key}) : super(key: key);

  final foodService = FirestoreService();

  void openFoodSelector(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> recentIds = prefs.getStringList('recent_food_ids') ?? [];
    List<SelectableItem> recentItems = [];
    if (recentIds.isNotEmpty) {
      recentItems = await foodService.getFoodsByIds(recentIds);
    }

    if (!context.mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchSelectorPage(
          type: SelectionType.food,
          searchLogic: (query) => foodService.searchFoods(query),
          onItemSelected: (selectedItem) {
            print('Alimento selecionado: ${selectedItem.title}');
          },
          recentItems: recentItems,
        ),
      ),
    );
  }

  void _showDietSelectorSheet(BuildContext context, DietasViewModel viewModel) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return FractionallySizedBox(
          heightFactor: 0.5,
          child: Container(
            padding: const EdgeInsets.only(top: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Center(
                    child: Text(
                      'Selecionar Dieta',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    children: [
                      ...viewModel.userDiets.map((diet) {
                        return ListTile(
                          title: Text(
                            diet.name,
                            style: TextStyle(
                              fontWeight: viewModel.selectedDiet.id == diet.id
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          trailing: viewModel.selectedDiet.id == diet.id
                              ? Icon(Icons.check, color: colorScheme.primary)
                              : null,
                          onTap: () {
                            viewModel.selectDiet(diet);
                            Navigator.of(context).pop();
                          },
                        );
                      }).toList(),
                      const Divider(),
                      ListTile(
                        leading: Icon(Icons.add, color: colorScheme.primary),
                        title: Text(
                          'Criar Nova Dieta',
                          style: TextStyle(color: colorScheme.primary),
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          _showCreateDietDialog(context, viewModel);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showCreateDietDialog(BuildContext context, DietasViewModel viewModel) {
    final TextEditingController nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Criar Nova Dieta'),
          backgroundColor: Theme.of(context).colorScheme.surface,
          content: TextField(
            controller: nameController,
            autofocus: true,
            decoration: InputDecoration(hintText: 'Nome da dieta'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  viewModel.createNewDiet(nameController.text);
                  Navigator.of(context).pop();
                }
              },
              child: Text('Salvar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<DietasViewModel>();
    final userViewModel = Provider.of<UserViewModel>(context, listen: true);
    const totalCals = 2100;
    final consumedCals = viewModel.totalConsumedCalories.round();
    final protein = viewModel.totalConsumedProtein;
    final carbs = viewModel.totalConsumedCarbs;
    final fats = viewModel.totalConsumedFats;
    List<SelectableItem> diets = [];
    final theme = Theme.of(context);
    Widget appBarTitle = GestureDetector(
      onTap: () {
        _showDietSelectorSheet(context, viewModel);
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              viewModel.selectedDiet.name,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Icon(Icons.arrow_drop_down, color: theme.colorScheme.onPrimary),
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(title: appBarTitle, centerTitle: true),
      body: viewModel.isItemsLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Week Calendar
                  WeekCalendar(
                    onDaySelected: (DateTime selectedDate) {
                      // Handle day selection
                    },
                  ),
                  CalorieTracker(
                    consumedCals: consumedCals,
                    totalCals: totalCals,
                    carbs: carbs,
                    fats: fats,
                    protein: protein,
                  ),
                  // FilledButton(
                  //   onPressed: () {
                  //     print(viewModel.selectedDiet);
                  //   },
                  //   child: Text(
                  //     "Adicionar comida",
                  //     style: TextStyle(color: Colors.white),
                  //   ),
                  // ),
                  // FilledButton(
                  //   onPressed: () {
                  //     foodService.createDiet(
                  //       userId: userViewModel.user!.uid,
                  //       creatorId: userViewModel.user!.uid,
                  //       name: "Dieta Exemplo",
                  //     );
                  //     print("Criado dieta");
                  //   },
                  //   child: Text("Adicionar dieta"),
                  // ),
                  // FilledButton(
                  //   onPressed: () async {
                  //     diets =
                  //         await foodService.getUserDiets(
                  //               userViewModel.user!.uid,
                  //             )
                  //             as List<DietModel>;
                  //     print(diets);
                  //   },
                  //   child: Text("Get dietas"),
                  // ),
                  // FilledButton(
                  //   onPressed: () {
                  //     foodService.addMealItemToDiet(dietId: dietId, mealItem: mealItem)
                  //   },
                  //   child: Text("Adicionar refeição")
                  // ),
                  SizedBox(
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            'Refeições de Hoje',
                            style: theme.textTheme.headlineSmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16.0),
                  if (viewModel.isDailyLogMode) ...[
                    FoodList(
                      title: 'Café da Manhã',
                      foods: viewModel.getItemsForCategory('breakfast'),
                      isPlanMode: false,
                      onAddFood: () =>
                          viewModel.openFoodSelector(context, 'breakfast'),
                    ),
                    SizedBox(height: 16.0),
                    FoodList(
                      title: 'Almoço',
                      foods: viewModel.getItemsForCategory('lunch'),
                      isPlanMode: false,
                      onAddFood: () =>
                          viewModel.openFoodSelector(context, 'lunch'),
                    ),
                    SizedBox(height: 16.0),
                    FoodList(
                      title: 'Lanche',
                      foods: viewModel.getItemsForCategory('snack'),
                      isPlanMode: false,
                      onAddFood: () =>
                          viewModel.openFoodSelector(context, 'snack'),
                    ),
                    SizedBox(height: 16.0),
                    FoodList(
                      title: 'Jantar',
                      foods: viewModel.getItemsForCategory('dinner'),
                      isPlanMode: false,
                      onAddFood: () =>
                          viewModel.openFoodSelector(context, 'dinner'),
                    ),
                    SizedBox(height: 128.0),
                  ] else ...[
                    FoodList(
                      title: 'Café da Manhã',
                      foods: viewModel.getPlannedItemsForCategory('breakfast'),
                      isPlanMode: true,
                      onAddFood: () =>
                          viewModel.openFoodSelector(context, 'breakfast'),
                      onItemConsumed: (item) {
                        viewModel.consumePlannedItem(item);
                      },
                    ),
                    SizedBox(height: 16.0),
                    FoodList(
                      title: 'Almoço',
                      foods: viewModel.getPlannedItemsForCategory('lunch'),
                      isPlanMode: true,
                      onAddFood: () =>
                          viewModel.openFoodSelector(context, 'lunch'),
                      onItemConsumed: (item) {
                        viewModel.consumePlannedItem(item);
                      },
                    ),
                    SizedBox(height: 16.0),
                    FoodList(
                      title: 'Lanche',
                      foods: viewModel.getPlannedItemsForCategory('snack'),
                      isPlanMode: true,
                      onAddFood: () =>
                          viewModel.openFoodSelector(context, 'snack'),
                      onItemConsumed: (item) {
                        viewModel.consumePlannedItem(item);
                      },
                    ),
                    SizedBox(height: 16.0),
                    FoodList(
                      title: 'Jantar',
                      foods: viewModel.getPlannedItemsForCategory('dinner'),
                      isPlanMode: true,
                      onAddFood: () =>
                          viewModel.openFoodSelector(context, 'dinner'),
                      onItemConsumed: (item) {
                        viewModel.consumePlannedItem(item);
                      },
                    ),
                    SizedBox(height: 128.0),
                  ],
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
          colors: [gradientTop, gradientBottom],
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
