import 'package:flutter/material.dart';
import 'package:invictus/core/services/firestore_service.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/dietas_viewmodel.dart';
import 'package:invictus/presentation/widgets/week_calendar.dart';
import 'package:invictus/presentation/widgets/food_list.dart';
import 'package:provider/provider.dart';

class DietasPage extends StatelessWidget {
  DietasPage({super.key});

  final foodService = FirestoreService();

  void _showDietSelectorSheet(
    BuildContext context,
    DietasViewModel viewModel,
    UserViewModel userViewModel,
  ) {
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
                        Widget trailingWidget;
                        Widget actionButtons = const SizedBox.shrink();
                        final bool isSelected =
                            viewModel.selectedDiet.id == diet.id;
                        final bool isDaily = diet.id == 'daily';
                        final bool isOwner =
                            diet.creatorId == userViewModel.user!.uid;
                        if (!isDaily && isOwner) {
                          actionButtons = Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(
                                  Icons.edit_outlined,
                                  size: 22,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                onPressed: () {
                                  Navigator.of(ctx).pop();
                                  viewModel.openEditDietDialog(context, diet);
                                },
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.delete_outline,
                                  size: 22,
                                  color: colorScheme.error,
                                ),
                                onPressed: () {
                                  Navigator.of(ctx).pop();
                                  viewModel.openRemoveDietDialog(context, diet);
                                },
                              ),
                            ],
                          );
                        }
                        if (isSelected) {
                          trailingWidget = Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              actionButtons,
                              Icon(Icons.check, color: colorScheme.primary),
                            ],
                          );
                        } else if (!isDaily && isOwner) {
                          trailingWidget = actionButtons;
                        } else {
                          trailingWidget = const SizedBox.shrink();
                        }
                        return ListTile(
                          title: Text(
                            diet.name,
                            style: TextStyle(
                              fontWeight: viewModel.selectedDiet.id == diet.id
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          trailing: trailingWidget,
                          onTap: () {
                            viewModel.selectDiet(diet);
                            Navigator.of(context).pop();
                          },
                        );
                      }),
                      const Divider(),
                      ListTile(
                        leading: Icon(Icons.add, color: colorScheme.primary),
                        title: Text(
                          'Criar Nova Dieta',
                          style: TextStyle(color: colorScheme.primary),
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          _showCreateDietDialog(
                            context,
                            viewModel,
                            userViewModel,
                          );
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

  void _showCreateDietDialog(
    BuildContext context,
    DietasViewModel viewModel,
    UserViewModel userViewModel,
  ) {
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
                  viewModel.createNewDiet(
                    nameController.text,
                    userViewModel.user!.uid,
                    null,
                  );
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
    final userViewModel = context.watch<UserViewModel>();
    final viewModel = context.watch<DietasViewModel>();
    final totalCals = userViewModel.user!.metaCalorica ?? 2100;
    final consumedCals = viewModel.totalConsumedCalories.round();
    final protein = viewModel.totalConsumedProtein;
    final carbs = viewModel.totalConsumedCarbs;
    final fats = viewModel.totalConsumedFats;
    final theme = Theme.of(context);
    Widget appBarTitle = GestureDetector(
      onTap: () {
        _showDietSelectorSheet(context, viewModel, userViewModel);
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
                  _CalorieTracker(
                    consumedCals: consumedCals,
                    totalCals: totalCals,
                    carbs: carbs,
                    fats: fats,
                    protein: protein,
                  ),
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
                  _MealSections(viewModel: viewModel),
                ],
              ),
            ),
    );
  }
}

class _CalorieTracker extends StatefulWidget {
  const _CalorieTracker({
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
  State<_CalorieTracker> createState() => _CalorieTrackerState();
}

class _CalorieTrackerState extends State<_CalorieTracker> {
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

class _MealSections extends StatelessWidget {
  final DietasViewModel viewModel;

  const _MealSections({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    if (viewModel.isDailyLogMode) {
      return Column(
        children: [
          FoodList(
            title: 'Café da Manhã',
            foods: viewModel.getItemsForCategory('breakfast'),
            consumedItems: viewModel.currentMealItems,
            isPlanMode: false,
            onAddFood: () => viewModel.openFoodSelector(context, 'breakfast'),
            onItemEdit: (item) => viewModel.openEditDialog(context, item),
            onItemRemove: (item) => viewModel.openRemoveDialog(context, item),
          ),
          const SizedBox(height: 16.0),
          FoodList(
            title: 'Almoço',
            foods: viewModel.getItemsForCategory('lunch'),
            consumedItems: viewModel.currentMealItems,
            isPlanMode: false,
            onAddFood: () => viewModel.openFoodSelector(context, 'lunch'),
            onItemEdit: (item) => viewModel.openEditDialog(context, item),
            onItemRemove: (item) => viewModel.openRemoveDialog(context, item),
          ),
          const SizedBox(height: 16.0),
          FoodList(
            title: 'Lanche',
            foods: viewModel.getItemsForCategory('snack'),
            consumedItems: viewModel.currentMealItems,
            isPlanMode: false,
            onAddFood: () => viewModel.openFoodSelector(context, 'snack'),
            onItemEdit: (item) => viewModel.openEditDialog(context, item),
            onItemRemove: (item) => viewModel.openRemoveDialog(context, item),
          ),
          const SizedBox(height: 16.0),
          FoodList(
            title: 'Jantar',
            foods: viewModel.getItemsForCategory('dinner'),
            consumedItems: viewModel.currentMealItems,
            isPlanMode: false,
            onAddFood: () => viewModel.openFoodSelector(context, 'dinner'),
            onItemEdit: (item) => viewModel.openEditDialog(context, item),
            onItemRemove: (item) => viewModel.openRemoveDialog(context, item),
          ),
          const SizedBox(height: 128.0),
        ],
      );
    } else {
      return Column(
        children: [
          FoodList(
            title: 'Café da Manhã',
            foods: viewModel.getPlannedItemsForCategory('breakfast'),
            consumedItems: viewModel.currentMealItems,
            isPlanMode: true,
            onAddFood: () => viewModel.openFoodSelector(context, 'breakfast'),
            onItemEdit: (item) => viewModel.openEditDialog(context, item),
            onItemRemove: (item) => viewModel.openRemoveDialog(context, item),
            onItemConsumed: (item) {
              viewModel.consumePlannedItem(item);
            },
          ),
          const SizedBox(height: 16.0),
          FoodList(
            title: 'Almoço',
            foods: viewModel.getPlannedItemsForCategory('lunch'),
            consumedItems: viewModel.currentMealItems,
            isPlanMode: true,
            onAddFood: () => viewModel.openFoodSelector(context, 'lunch'),
            onItemEdit: (item) => viewModel.openEditDialog(context, item),
            onItemRemove: (item) => viewModel.openRemoveDialog(context, item),
            onItemConsumed: (item) {
              viewModel.consumePlannedItem(item);
            },
          ),
          const SizedBox(height: 16.0),
          FoodList(
            title: 'Lanche',
            foods: viewModel.getPlannedItemsForCategory('snack'),
            consumedItems: viewModel.currentMealItems,
            isPlanMode: true,
            onAddFood: () => viewModel.openFoodSelector(context, 'snack'),
            onItemEdit: (item) => viewModel.openEditDialog(context, item),
            onItemRemove: (item) => viewModel.openRemoveDialog(context, item),
            onItemConsumed: (item) {
              viewModel.consumePlannedItem(item);
            },
          ),
          const SizedBox(height: 16.0),
          FoodList(
            title: 'Jantar',
            foods: viewModel.getPlannedItemsForCategory('dinner'),
            consumedItems: viewModel.currentMealItems,
            isPlanMode: true,
            onAddFood: () => viewModel.openFoodSelector(context, 'dinner'),
            onItemEdit: (item) => viewModel.openEditDialog(context, item),
            onItemRemove: (item) => viewModel.openRemoveDialog(context, item),
            onItemConsumed: (item) {
              viewModel.consumePlannedItem(item);
            },
          ),
          const SizedBox(height: 128.0),
        ],
      );
    }
  }
}
