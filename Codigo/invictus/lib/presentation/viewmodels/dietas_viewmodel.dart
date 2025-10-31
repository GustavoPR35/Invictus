import 'package:flutter/material.dart';
import 'package:invictus/core/models/diet_model.dart';
import 'package:invictus/core/models/selectable_item.dart';
import 'package:invictus/core/models/selection_type.dart';
import 'package:invictus/core/services/firestore_service.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/views/searchselector_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DietasViewModel with ChangeNotifier {
  final FirestoreService _firestoreService;
  UserViewModel _userViewModel;

  DietasViewModel(this._firestoreService, this._userViewModel) {
    fetchUserDiets();
  }

  // --- ESTADO (STATE) ---
  bool _isLoading = true;
  bool get isLoading => _isLoading;

  DietModel _selectedDiet = DietModel.defaultDiet();
  DietModel get selectedDiet => _selectedDiet;

  List<DietModel> _userDiets = [DietModel.defaultDiet()];
  List<DietModel> get userDiets => _userDiets;

  void updateUserViewModel(UserViewModel newUserViewModel) {
    if (_userViewModel.user?.uid != newUserViewModel.user?.uid) {
      _userViewModel = newUserViewModel;
      fetchUserDiets();
    } else {
      _userViewModel = newUserViewModel;
    }
  }

  // --- AÇÕES (ACTIONS) ---

  Future<void> fetchUserDiets() async {
    _isLoading = true;
    notifyListeners();
    final diets = await _firestoreService.getUserDiets(
      _userViewModel.user!.uid,
    );
    _userDiets = [DietModel.defaultDiet(), ...diets];
    _selectedDiet = _userDiets.first;
    _isLoading = false;
    notifyListeners();
  }

  void selectDiet(DietModel diet) {
    _selectedDiet = diet;
    notifyListeners();
  }

  Future<void> createNewDiet(String name) async {
    if (name.isEmpty) return;

    _isLoading = true;
    notifyListeners();

    try {
      final newDiet = await _firestoreService.createDiet(
        name: name,
        userId: _userViewModel.user!.uid,
        creatorId: _userViewModel.user!.uid,
      );

      _userDiets.insert(1, newDiet);
      _selectedDiet = newDiet;
    } catch (e) {
      print('Erro no ViewModel ao criar dieta: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> openFoodSelector(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> recentIds = prefs.getStringList('recent_food_ids') ?? [];
    List<SelectableItem> recentItems = [];
    if (recentIds.isNotEmpty) {
      // Usa o _firestoreService que o ViewModel já possui
      recentItems = await _firestoreService.getFoodsByIds(recentIds);
    }

    // É importante verificar se o context ainda é válido após um 'await'
    if (!context.mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchSelectorPage(
          type: SelectionType.food,
          // Usa o _firestoreService do ViewModel
          searchLogic: (query) => _firestoreService.searchFoods(query),
          onItemSelected: (selectedItem) {
            print('Alimento selecionado: ${selectedItem.title}');
            // TODO: Adicionar o item à dieta selecionada (outra função no VM)
          },
          recentItems: recentItems,
        ),
      ),
    );
  }
}
