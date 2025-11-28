import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:invictus/core/models/diet_model.dart';
import 'package:invictus/core/models/food_model.dart';
import 'package:invictus/core/models/meal_log_item.dart';
import 'package:invictus/core/models/selectable_item.dart';
import 'package:invictus/core/models/selection_type.dart';
import 'package:invictus/core/services/dietas_service.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/views/searchselector_screen.dart';
import 'package:invictus/presentation/widgets/macro_info.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DietasViewModel with ChangeNotifier {
  final DietasService _dietasService;
  UserViewModel _userViewModel;

  DietasViewModel(this._dietasService, this._userViewModel) {
    final defaultDiet = DietModel.defaultDietFromUser(_userViewModel.user!);
    _selectedDiet = defaultDiet;
    _userDiets = [defaultDiet];
    fetchUserDiets();
  }

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  bool _isItemsLoading = true;
  bool get isItemsLoading => _isItemsLoading;

  DietModel _selectedDiet = DietModel.defaultDiet();
  DietModel get selectedDiet => _selectedDiet;

  List<DietModel> _userDiets = [DietModel.defaultDiet()];
  List<DietModel> get userDiets => _userDiets;

  bool get isDailyLogMode => _selectedDiet.id == 'daily';
  bool get isPlanMode => !isDailyLogMode;

  List<MealLogItem> _currentMealItems = [];
  List<MealLogItem> get currentMealItems => _currentMealItems;

  List<MealLogItem> _plannedMealItems = [];
  List<MealLogItem> get plannedMealItems => _plannedMealItems;

  void clearData() {
    _currentMealItems = [];
    _plannedMealItems = [];
    _userDiets = [DietModel.defaultDiet()];
    _selectedDiet = DietModel.defaultDiet();
  }

  String get currentMealCategoryKey {
    final int hour = DateTime.now().hour;
    if (hour < 10) {
      return 'breakfast';
    } else if (hour < 14) {
      return 'lunch';
    } else if (hour < 18) {
      return 'snack';
    } else {
      return 'dinner';
    }
  }

  String get currentMealDisplayName {
    switch (currentMealCategoryKey) {
      case 'breakfast':
        return 'Café da Manhã';
      case 'lunch':
        return 'Almoço';
      case 'snack':
        return 'Lanche';
      case 'dinner':
        return 'Jantar';
      default:
        return 'Refeição';
    }
  }

  List<MealLogItem> get currentMealItemsForQuickAccess {
    return getItemsForCategory(currentMealCategoryKey);
  }

  double get totalConsumedCalories {
    final sum = _currentMealItems.fold(0.0, (sum, item) => sum + item.calories);
    final fixed = sum.toStringAsFixed(2);
    return double.parse(fixed);
  }

  double get totalConsumedProtein {
    final sum = _currentMealItems.fold(0.0, (sum, item) => sum + item.protein);
    final fixed = sum.toStringAsFixed(2);
    return double.parse(fixed);
  }

  double get totalConsumedCarbs {
    final sum = _currentMealItems.fold(0.0, (sum, item) => sum + item.carbs);
    final fixed = sum.toStringAsFixed(2);
    return double.parse(fixed);
  }

  double get totalConsumedFats {
    final sum = _currentMealItems.fold(0.0, (sum, item) => sum + item.fats);
    final fixed = sum.toStringAsFixed(2);
    return double.parse(fixed);
  }

  String get _todayDate {
    return DateTime.now().toIso8601String().substring(0, 10);
  }

  void updateUserViewModel(UserViewModel newUserViewModel) {
    if (_userViewModel.user?.uid != newUserViewModel.user?.uid) {
      _userViewModel = newUserViewModel;
      fetchUserDiets();
    } else {
      _userViewModel = newUserViewModel;
    }
  }

  Future<void> fetchUserDiets() async {
    _isLoading = true;
    notifyListeners();
    final diets = await _dietasService.getUserDiets(_userViewModel.user!.uid);
    _userDiets = [
      DietModel.defaultDietFromUser(_userViewModel.user!),
      ...diets,
    ];
    selectDiet(_userDiets.first);
    _isLoading = false;
    notifyListeners();
  }

  void selectDiet(DietModel diet) {
    _selectedDiet = diet;
    notifyListeners();

    _isItemsLoading = true;
    notifyListeners();

    if (diet.id == 'daily') {
      _fetchDailyLogItems();
      _plannedMealItems = [];
    } else {
      _fetchDietPlanItems(diet.id);
    }
    notifyListeners();
  }

  List<MealLogItem> getItemsForCategory(String categoryKey) {
    return _currentMealItems
        .where((item) => item.mealCategory == categoryKey)
        .toList();
  }

  List<MealLogItem> getPlannedItemsForCategory(String categoryKey) {
    return _plannedMealItems
        .where((item) => item.mealCategory == categoryKey)
        .toList();
  }

  Future<void> _fetchDailyLogItems() async {
    final userId = _userViewModel.user!.uid;
    _currentMealItems = await _dietasService.getDailyLogItems(
      userId,
      _todayDate,
    );
    _isItemsLoading = false;
    notifyListeners();
  }

  Future<void> _fetchDietPlanItems(String dietId) async {
    _plannedMealItems = await _dietasService.getDietPlanItems(dietId);
    _isItemsLoading = false;
    notifyListeners();
  }

  Future<void> updateMealItemGrams(MealLogItem oldItem, double newGrams) async {
    FoodModel? baseFood;
    try {
      baseFood = await _dietasService.getFoodById(oldItem.foodRef.id);
    } catch (e) {
      print("Erro ao buscar FoodModel para editar: $e");
      return;
    }

    final double calories = ((baseFood.calorias ?? 0) / 100) * newGrams;
    final double protein = ((baseFood.proteinas ?? 0) / 100) * newGrams;
    final double carbs = ((baseFood.carboidratos ?? 0) / 100) * newGrams;
    final double fats = ((baseFood.gorduras ?? 0) / 100) * newGrams;

    final Map<String, dynamic> updateData = {
      'grams': newGrams,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fats': fats,
    };

    String path;
    if (isDailyLogMode) {
      path =
          'usuarios/${_userViewModel.user!.uid}/daily_logs/$_todayDate/meal_items/${oldItem.id}';
    } else {
      path = 'diets/${_selectedDiet.id}/meal_items/${oldItem.id}';
    }

    try {
      await _dietasService.updateMealItem(path, updateData);
      _updateMealItemInLocalState(oldItem.id, updateData);
    } catch (e) {
      print("Erro ao ATUALIZAR no ViewModel: $e");
    }
  }

  Future<void> removeMealItem(
    MealLogItem itemToRemove, {
    bool toggle = false,
  }) async {
    String path = 'diets/${_selectedDiet.id}/meal_items/${itemToRemove.id}';
    try {
      if (isDailyLogMode || toggle) {
        await _dietasService.removeMealItemFromLog(
          userId: _userViewModel.user!.uid,
          date: _todayDate,
          itemId: itemToRemove.id,
        );
      } else {
        await _dietasService.removeMealItem(path);
      }
      _removeMealItemFromLocalState(itemToRemove);
    } catch (e) {
      print("Erro ao REMOVER no ViewModel: $e");
    }
    notifyListeners();
  }

  Future<void> createNewDiet(
    String diet_name,
    String user_uid,
    String? creator_uid,
  ) async {
    if (diet_name.isEmpty) return;
    if (user_uid.isEmpty) return;
    creator_uid ??= user_uid;

    _isLoading = true;
    notifyListeners();

    try {
      final newDiet = await _dietasService.createDiet(
        name: diet_name,
        userId: user_uid,
        creatorId: creator_uid,
      );

      _userDiets.insert(1, newDiet);
      _selectedDiet = newDiet;
    } catch (e) {
      print('Erro no ViewModel ao criar dieta: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateDiet(String diet_id, String new_name) async {
    if (diet_id.isEmpty || new_name.isEmpty) return;
    _isLoading = true;
    notifyListeners();
    try {
      await _dietasService.updateDiet(diet_id, new_name);
      final int index = _userDiets.indexWhere((d) => d.id == diet_id);
      if (index != -1) {
        final oldDiet = _userDiets[index];
        final updatedDiet = DietModel(
          id: oldDiet.id,
          name: new_name,
          userId: oldDiet.userId,
          creatorId: oldDiet.creatorId,
          createdAt: oldDiet.createdAt,
          mealItems: oldDiet.mealItems,
        );
        _userDiets[index] = updatedDiet;
        if (_selectedDiet.id == diet_id) {
          _selectedDiet = updatedDiet;
        }
      }
    } catch (e) {
      print('Erro no ViewModel ao ATUALIZAR dieta: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> removeDiet(String diet_id) async {
    if (diet_id.isEmpty) return;
    if (diet_id == 'daily') {
      print("Erro: Não se pode deletar o Diário.");
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      await _dietasService.removeDiet(diet_id);
      _userDiets.removeWhere((diet) => diet.id == diet_id);
      if (_selectedDiet.id == diet_id) {
        _selectedDiet = _userDiets.first;
      }
    } catch (e) {
      print('Erro no ViewModel ao REMOVER dieta: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> consumePlannedItem(MealLogItem itemFromPlan) async {
    try {
      final int existingIndex = _currentMealItems.indexWhere(
        (loggedItem) =>
            loggedItem.foodRef.id == itemFromPlan.foodRef.id &&
            loggedItem.mealCategory == itemFromPlan.mealCategory,
      );

      if (existingIndex != -1) {
        final itemToRemove = _currentMealItems[existingIndex];
        if (itemToRemove.id.isEmpty) {
          print("Erro: Tentando deletar item sem ID");
          return;
        }
        await removeMealItem(itemToRemove, toggle: true);
        print("Item removido/desmarcado: ${itemFromPlan.foodName}");
      } else {
        final MealLogItem itemToLog = MealLogItem(
          id: '',
          mealCategory: itemFromPlan.mealCategory,
          foodRef: itemFromPlan.foodRef,
          foodName: itemFromPlan.foodName,
          grams: itemFromPlan.grams,
          calories: itemFromPlan.calories,
          protein: itemFromPlan.protein,
          carbs: itemFromPlan.carbs,
          fats: itemFromPlan.fats,
        );
        await _dietasService.addMealItemToDailyLog(
          userId: _userViewModel.user!.uid,
          date: _todayDate,
          mealItem: itemToLog,
        );
      }
      await _userViewModel.fetchUserStreaks();
      await _fetchDailyLogItems();
      notifyListeners();
    } catch (e) {
      print("Erro ao consumir item: $e");
    }
  }

  Future<void> openFoodSelector(
    BuildContext context,
    String mealCategory,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> recentIds = prefs.getStringList('recent_food_ids') ?? [];
    List<SelectableItem> recentItems = [];
    if (recentIds.isNotEmpty) {
      recentItems = await _dietasService.getFoodsByIds(recentIds);
    }

    if (!context.mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchSelectorPage(
          type: SelectionType.food,
          searchLogic: (query) => _dietasService.searchFoods(query),
          onItemSelected: (selectedItem) async {
            FoodModel food = await _dietasService.getFoodById(selectedItem.id);
            _showFoodDetailsSheet(context, food, mealCategory);
            //_showGramsDialog(context, food, mealCategory);
          },
          recentItems: recentItems,
        ),
      ),
    );
  }

  void _showFoodDetailsSheet(
    BuildContext context,
    FoodModel food,
    String mealCategory,
  ) {
    final TextEditingController gramsController = TextEditingController();
    final theme = Theme.of(context); // Pega o tema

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
              // --- 1. TÍTULO E DETALHES ---
              Text(
                food.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text('Informações por 100g', style: theme.textTheme.labelMedium),
              SizedBox(height: 16),
              // --- 2. LINHA DE MACROS ---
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
              SizedBox(height: 24),

              TextField(
                controller: gramsController,
                decoration: InputDecoration(
                  labelText: 'Quantidade (g)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Icons.scale),
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
              ),
              SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.onPrimary,
                    padding: EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () {
                    final grams = double.tryParse(gramsController.text) ?? 0;
                    if (grams > 0) {
                      addFoodToCurrentSelection(food, grams, mealCategory);
                      Navigator.of(sheetContext).pop();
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

  void openEditDietDialog(BuildContext context, DietModel diet) {
    final TextEditingController nameController = TextEditingController(
      text: diet.name,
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
              // --- 1. TÍTULO E DETALHES ---
              Text(
                "Nome da dieta",
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 24),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Nome da dieta',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Icons.edit),
                ),
                autofocus: true,
              ),
              SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.onPrimary,
                    padding: EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () {
                    if (nameController.text.isNotEmpty) {
                      updateDiet(diet.id, nameController.text);
                      Navigator.of(sheetContext).pop();
                    }
                  },
                  child: Text(
                    'Alterar nome',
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

  void openRemoveDietDialog(BuildContext context, DietModel diet) {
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
              // --- 1. TÍTULO E DETALHES ---
              Text(
                "${diet.name}",
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.onPrimary,
                    padding: EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () {
                    removeDiet(diet.id);
                    Navigator.of(sheetContext).pop();
                  },
                  child: Text(
                    'Deseja remover esse dieta?',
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

  void openEditDialog(BuildContext context, MealLogItem item) {
    final TextEditingController gramsController = TextEditingController();
    gramsController.text = item.grams.toStringAsFixed(0);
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
              // --- 1. TÍTULO E DETALHES ---
              Text(
                item.foodName,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Informações por ${item.grams.toStringAsFixed(0)}g',
                style: theme.textTheme.labelMedium,
              ),
              SizedBox(height: 16),
              // --- 2. LINHA DE MACROS ---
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
              SizedBox(height: 24),
              TextField(
                controller: gramsController,
                decoration: InputDecoration(
                  labelText: 'Quantidade (g)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Icons.scale),
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
              ),
              SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.onPrimary,
                    padding: EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () {
                    final grams = double.tryParse(gramsController.text) ?? 0;
                    if (grams > 0) {
                      updateMealItemGrams(item, grams);
                      Navigator.of(sheetContext).pop();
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

  void openRemoveDialog(BuildContext context, MealLogItem item) {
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
              // --- 1. TÍTULO E DETALHES ---
              Text(
                item.foodName,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Informações por ${item.grams.toStringAsFixed(0)}g',
                style: theme.textTheme.labelMedium,
              ),
              SizedBox(height: 16),
              // --- 2. LINHA DE MACROS ---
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
              SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.onPrimary,
                    padding: EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () {
                    removeMealItem(item);
                    Navigator.of(sheetContext).pop();
                  },
                  child: Text(
                    'Deseja remover esse alimento?',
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

  Future<void> addFoodToCurrentSelection(
    FoodModel food,
    double grams,
    String category,
  ) async {
    final double calories = ((food.calorias ?? 0) / 100) * grams;
    final double protein = ((food.proteinas ?? 0) / 100) * grams;
    final double carbs = ((food.carboidratos ?? 0) / 100) * grams;
    final double fats = ((food.gorduras ?? 0) / 100) * grams;
    final MealLogItem newLogItem = MealLogItem(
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
    try {
      if (_selectedDiet.id == 'daily') {
        await _dietasService.addMealItemToDailyLog(
          userId: _userViewModel.user!.uid,
          mealItem: newLogItem,
          date: _todayDate,
        );
      } else {
        print("!!!!!!!!!!!!! DIETA ATUAL: ${_selectedDiet.id}");
        await _dietasService.addMealItemToDiet(
          dietId: _selectedDiet.id,
          mealItem: newLogItem,
        );
      }
      await _userViewModel.fetchUserStreaks();
    } catch (e) {
      print("Erro ao salvar $e");
    }
    selectDiet(_selectedDiet);
  }

  void _removeMealItemFromLocalState(MealLogItem itemToRemove) {
    final listToUpdate = isDailyLogMode ? _currentMealItems : _plannedMealItems;
    listToUpdate.removeWhere((item) => item.id == itemToRemove.id);
    notifyListeners(); // ATUALIZA A UI
  }

  void _updateMealItemInLocalState(
    String itemId,
    Map<String, dynamic> updateData,
  ) {
    final listToUpdate = isDailyLogMode ? _currentMealItems : _plannedMealItems;
    final int index = listToUpdate.indexWhere((item) => item.id == itemId);
    if (index == -1) return; // Não achou
    final MealLogItem oldItem = listToUpdate[index];
    final MealLogItem updatedItem = oldItem.copyWith(
      grams: updateData['grams'],
      calories: updateData['calories'],
      protein: updateData['protein'],
      carbs: updateData['carbs'],
      fats: updateData['fats'],
    );
    listToUpdate[index] = updatedItem; // Substitui o antigo pelo novo
    notifyListeners(); // ATUALIZA A UI
  }

  String _convertMealCategoryToName(String mealCategory) {
    switch (mealCategory) {
      case 'breakfast':
        return 'Café da Manhã';
      case 'lunch':
        return 'Almoço';
      case 'dinner':
        return 'Janta';
      case 'snack':
        return 'Lanche';
      default:
        return 'Lanche';
    }
  }
}
