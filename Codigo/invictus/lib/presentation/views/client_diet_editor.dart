import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:invictus/core/models/diet_model.dart';
import 'package:invictus/core/models/food_model.dart';
import 'package:invictus/core/models/meal_log_item.dart';
import 'package:invictus/core/models/selection_type.dart';
import 'package:invictus/core/services/dietas_service.dart';
import 'package:invictus/presentation/views/searchselector_screen.dart';
import 'package:invictus/presentation/widgets/food_list.dart';
import 'package:invictus/presentation/widgets/macro_info.dart';
import 'package:provider/provider.dart';

/// Tela para o profissional editar os alimentos de uma dieta criada para o cliente.
class ClientDietEditorPage extends StatefulWidget {
  final DietModel diet;
  final String clientName;
  final String professionalId;

  const ClientDietEditorPage({
    super.key,
    required this.diet,
    required this.clientName,
    required this.professionalId,
  });

  @override
  State<ClientDietEditorPage> createState() => _ClientDietEditorPageState();
}

class _ClientDietEditorPageState extends State<ClientDietEditorPage> {
  late final DietasService _dietasService;
  List<MealLogItem> _mealItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _dietasService = context.read<DietasService>();
    _loadMealItems();
  }

  Future<void> _loadMealItems() async {
    setState(() => _isLoading = true);
    try {
      final items = await _dietasService.getDietPlanItems(widget.diet.id);
      setState(() {
        _mealItems = items;
        _isLoading = false;
      });
    } catch (e) {
      print('Erro ao carregar alimentos: $e');
      setState(() => _isLoading = false);
    }
  }

  List<MealLogItem> _getItemsForCategory(String categoryKey) {
    return _mealItems
        .where((item) => item.mealCategory == categoryKey)
        .toList();
  }

  double get _totalCalories =>
      _mealItems.fold(0.0, (sum, item) => sum + item.calories);

  double get _totalProtein =>
      _mealItems.fold(0.0, (sum, item) => sum + item.protein);

  double get _totalCarbs =>
      _mealItems.fold(0.0, (sum, item) => sum + item.carbs);

  double get _totalFats => _mealItems.fold(0.0, (sum, item) => sum + item.fats);

  Future<void> _openFoodSelector(String mealCategory) async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchSelectorPage(
          type: SelectionType.food,
          searchLogic: (query) => _dietasService.searchFoods(query),
          onItemSelected: (selectedItem) async {
            FoodModel food = await _dietasService.getFoodById(selectedItem.id);
            _showFoodDetailsSheet(food, mealCategory);
          },
        ),
      ),
    );
  }

  void _showFoodDetailsSheet(FoodModel food, String mealCategory) {
    final TextEditingController gramsController = TextEditingController();
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final bottomPadding = MediaQuery.of(sheetContext).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.only(
            top: 24,
            left: 16,
            right: 16,
            bottom: bottomPadding + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                food.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text('Informações por 100g', style: theme.textTheme.labelMedium),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MacroInfo(
                    label: 'Calorias',
                    value: food.calorias?.toStringAsFixed(0) ?? '0',
                    unit: 'kcal',
                  ),
                  MacroInfo(
                    label: 'Proteínas',
                    value: food.proteinas?.toStringAsFixed(1) ?? '0',
                    unit: 'g',
                  ),
                  MacroInfo(
                    label: 'Carbos',
                    value: food.carboidratos?.toStringAsFixed(1) ?? '0',
                    unit: 'g',
                  ),
                  MacroInfo(
                    label: 'Gorduras',
                    value: food.gorduras?.toStringAsFixed(1) ?? '0',
                    unit: 'g',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextField(
                controller: gramsController,
                decoration: InputDecoration(
                  labelText: 'Quantidade (g)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.scale),
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () async {
                    final grams = double.tryParse(gramsController.text) ?? 0;
                    if (grams > 0) {
                      Navigator.of(sheetContext).pop();
                      await _addFoodToDiet(food, grams, mealCategory);

                      // Retorna até a tela do editor
                      if (mounted) {
                        Navigator.popUntil(context, (route) {
                          return route.settings.name == 'client_diet_editor' ||
                              route.isFirst;
                        });
                      }
                    }
                  },
                  child: Text(
                    'Adicionar à ${_convertMealCategoryToName(mealCategory)}',
                    style: TextStyle(color: theme.colorScheme.surface),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _addFoodToDiet(
    FoodModel food,
    double grams,
    String category,
  ) async {
    try {
      final double calories = ((food.calorias ?? 0) / 100) * grams;
      final double protein = ((food.proteinas ?? 0) / 100) * grams;
      final double carbs = ((food.carboidratos ?? 0) / 100) * grams;
      final double fats = ((food.gorduras ?? 0) / 100) * grams;

      final MealLogItem newItem = MealLogItem(
        id: '',
        mealCategory: category,
        foodRef: FirebaseFirestore.instance.collection('foods').doc(food.id),
        foodName: food.title,
        grams: grams,
        calories: calories,
        protein: protein,
        carbs: carbs,
        fats: fats,
      );

      await _dietasService.addMealItemToDiet(
        dietId: widget.diet.id,
        mealItem: newItem,
      );

      await _loadMealItems();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Alimento adicionado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('Erro ao adicionar alimento: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao adicionar alimento: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _openEditDialog(MealLogItem item) {
    final TextEditingController gramsController = TextEditingController(
      text: item.grams.toStringAsFixed(0),
    );
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final bottomPadding = MediaQuery.of(sheetContext).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.only(
            top: 24,
            left: 16,
            right: 16,
            bottom: bottomPadding + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.foodName,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Informações por ${item.grams.toStringAsFixed(0)}g',
                style: theme.textTheme.labelMedium,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MacroInfo(
                    label: 'Calorias',
                    value: item.calories.toStringAsFixed(0),
                    unit: 'kcal',
                  ),
                  MacroInfo(
                    label: 'Proteínas',
                    value: item.protein.toStringAsFixed(1),
                    unit: 'g',
                  ),
                  MacroInfo(
                    label: 'Carbos',
                    value: item.carbs.toStringAsFixed(1),
                    unit: 'g',
                  ),
                  MacroInfo(
                    label: 'Gorduras',
                    value: item.fats.toStringAsFixed(1),
                    unit: 'g',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextField(
                controller: gramsController,
                decoration: InputDecoration(
                  labelText: 'Quantidade (g)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.scale),
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () async {
                    final grams = double.tryParse(gramsController.text) ?? 0;
                    if (grams > 0) {
                      Navigator.of(sheetContext).pop();
                      await _updateMealItem(item, grams);
                    }
                  },
                  child: Text(
                    'Alterar quantidade',
                    style: TextStyle(color: theme.colorScheme.surface),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openRemoveDialog(MealLogItem item) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final bottomPadding = MediaQuery.of(sheetContext).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.only(
            top: 24,
            left: 16,
            right: 16,
            bottom: bottomPadding + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.foodName,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Informações por ${item.grams.toStringAsFixed(0)}g',
                style: theme.textTheme.labelMedium,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MacroInfo(
                    label: 'Calorias',
                    value: item.calories.toStringAsFixed(0),
                    unit: 'kcal',
                  ),
                  MacroInfo(
                    label: 'Proteínas',
                    value: item.protein.toStringAsFixed(1),
                    unit: 'g',
                  ),
                  MacroInfo(
                    label: 'Carbos',
                    value: item.carbs.toStringAsFixed(1),
                    unit: 'g',
                  ),
                  MacroInfo(
                    label: 'Gorduras',
                    value: item.fats.toStringAsFixed(1),
                    unit: 'g',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.error,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () async {
                    Navigator.of(sheetContext).pop();
                    await _removeMealItem(item);
                  },
                  child: Text(
                    'Remover alimento',
                    style: TextStyle(color: theme.colorScheme.onError),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _updateMealItem(MealLogItem oldItem, double newGrams) async {
    try {
      FoodModel? baseFood;
      baseFood = await _dietasService.getFoodById(oldItem.foodRef.id);

      final double calories = ((baseFood.calorias ?? 0) / 100) * newGrams;
      final double protein = ((baseFood.proteinas ?? 0) / 100) * newGrams;
      final double carbs = ((baseFood.carboidratos ?? 0) / 100) * newGrams;
      final double fats = ((baseFood.gorduras ?? 0) / 100) * newGrams;

      final path = 'diets/${widget.diet.id}/meal_items/${oldItem.id}';
      await _dietasService.updateMealItem(path, {
        'grams': newGrams,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fats': fats,
      });

      await _loadMealItems();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Alimento atualizado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('Erro ao atualizar alimento: $e');
    }
  }

  Future<void> _removeMealItem(MealLogItem item) async {
    try {
      final path = 'diets/${widget.diet.id}/meal_items/${item.id}';
      await _dietasService.removeMealItem(path);
      await _loadMealItems();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Alimento removido!'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      print('Erro ao remover alimento: $e');
    }
  }

  String _convertMealCategoryToName(String mealCategory) {
    switch (mealCategory) {
      case 'breakfast':
        return 'Café da Manhã';
      case 'lunch':
        return 'Almoço';
      case 'dinner':
        return 'Jantar';
      case 'snack':
        return 'Lanche';
      default:
        return 'Refeição';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.diet.name,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Dieta para ${widget.clientName}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Header com macros totais
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          colorScheme.primaryContainer,
                          colorScheme.primary.withOpacity(0.7),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.restaurant_menu,
                              color: colorScheme.onPrimaryContainer,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                widget.diet.name,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _MacroSummary(
                              label: 'Calorias',
                              value: _totalCalories.toStringAsFixed(0),
                              unit: 'kcal',
                            ),
                            _MacroSummary(
                              label: 'Proteínas',
                              value: _totalProtein.toStringAsFixed(1),
                              unit: 'g',
                            ),
                            _MacroSummary(
                              label: 'Carbos',
                              value: _totalCarbs.toStringAsFixed(1),
                              unit: 'g',
                            ),
                            _MacroSummary(
                              label: 'Gorduras',
                              value: _totalFats.toStringAsFixed(1),
                              unit: 'g',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Seções de refeições
                  FoodList(
                    title: 'Café da Manhã',
                    foods: _getItemsForCategory('breakfast'),
                    consumedItems: const [],
                    isPlanMode: false,
                    onAddFood: () => _openFoodSelector('breakfast'),
                    onItemEdit: _openEditDialog,
                    onItemRemove: _openRemoveDialog,
                  ),
                  const SizedBox(height: 16),

                  FoodList(
                    title: 'Almoço',
                    foods: _getItemsForCategory('lunch'),
                    consumedItems: const [],
                    isPlanMode: false,
                    onAddFood: () => _openFoodSelector('lunch'),
                    onItemEdit: _openEditDialog,
                    onItemRemove: _openRemoveDialog,
                  ),
                  const SizedBox(height: 16),

                  FoodList(
                    title: 'Lanche',
                    foods: _getItemsForCategory('snack'),
                    consumedItems: const [],
                    isPlanMode: false,
                    onAddFood: () => _openFoodSelector('snack'),
                    onItemEdit: _openEditDialog,
                    onItemRemove: _openRemoveDialog,
                  ),
                  const SizedBox(height: 16),

                  FoodList(
                    title: 'Jantar',
                    foods: _getItemsForCategory('dinner'),
                    consumedItems: const [],
                    isPlanMode: false,
                    onAddFood: () => _openFoodSelector('dinner'),
                    onItemEdit: _openEditDialog,
                    onItemRemove: _openRemoveDialog,
                  ),

                  const SizedBox(height: 128),
                ],
              ),
            ),
    );
  }
}

class _MacroSummary extends StatelessWidget {
  final String label;
  final String value;
  final String unit;

  const _MacroSummary({
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(
          '$value$unit',
          style: TextStyle(
            color: colorScheme.onPrimaryContainer,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: colorScheme.onPrimaryContainer.withOpacity(0.8),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
