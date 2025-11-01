import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:invictus/core/models/diet_model.dart';
import 'package:invictus/core/models/food_model.dart';
import 'package:invictus/core/models/meal_log_item.dart';
import 'package:invictus/core/models/selectable_item.dart';
import 'package:invictus/core/models/selection_type.dart';
import 'package:invictus/core/services/firestore_service.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/views/searchselector_screen.dart';
import 'package:invictus/presentation/widgets/macro_info.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DietasViewModel with ChangeNotifier {
  final FirestoreService _firestoreService;
  UserViewModel _userViewModel;

  DietasViewModel(this._firestoreService, this._userViewModel) {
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
    final diets = await _firestoreService.getUserDiets(
      _userViewModel.user!.uid,
    );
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
    _currentMealItems = await _firestoreService.getDailyLogItems(
      userId,
      _todayDate,
    );
    _isItemsLoading = false;
    notifyListeners();
  }

  Future<void> _fetchDietPlanItems(String dietId) async {
    _plannedMealItems = await _firestoreService.getDietPlanItems(dietId);
    _isItemsLoading = false;
    notifyListeners();
  }

  void _showFoodDetailsSheet(
    BuildContext context, // Contexto da SearchSelectorPage
    FoodModel food,
    String mealCategory,
  ) {
    final TextEditingController gramsController = TextEditingController();
    final theme = Theme.of(context); // Pega o tema

    showModalBottomSheet(
      context: context,
      // Garante que o BottomSheet suba acima do teclado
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
      final newDiet = await _firestoreService.createDiet(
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

  Future<void> consumePlannedItem(MealLogItem itemFromPlan) async {
    try {
      bool alreadyConsumed = _currentMealItems.any(
        (loggedItem) =>
            loggedItem.foodRef.id == itemFromPlan.foodRef.id &&
            loggedItem.mealCategory == itemFromPlan.mealCategory,
      );

      if (alreadyConsumed) {
        print(
          "JÁ FOI CONSUMIDO: ${itemFromPlan.foodName}. Não vai adicionar de novo.",
        );
        return;
      }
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
      await _firestoreService.addMealItemToDailyLog(
        userId: _userViewModel.user!.uid,
        date: _todayDate,
        mealItem: itemToLog,
      );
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
      recentItems = await _firestoreService.getFoodsByIds(recentIds);
    }

    if (!context.mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchSelectorPage(
          type: SelectionType.food,
          searchLogic: (query) => _firestoreService.searchFoods(query),
          onItemSelected: (selectedItem) async {
            FoodModel food = await _firestoreService.getFoodById(
              selectedItem.id,
            );
            _showFoodDetailsSheet(context, food, mealCategory);
            //_showGramsDialog(context, food, mealCategory);
          },
          recentItems: recentItems,
        ),
      ),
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
        await _firestoreService.addMealItemToDailyLog(
          userId: _userViewModel.user!.uid,
          mealItem: newLogItem,
          date: _todayDate,
        );
      } else {
        print("!!!!!!!!!!!!! DIETA ATUAL: ${_selectedDiet.id}");
        await _firestoreService.addMealItemToDiet(
          dietId: _selectedDiet.id,
          mealItem: newLogItem,
        );
      }
    } catch (e) {
      print("Erro ao salvar $e");
    }
    selectDiet(_selectedDiet);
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
