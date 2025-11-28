import 'package:flutter/material.dart';
import 'package:invictus/core/models/professional_ad_model.dart';
import 'package:invictus/core/models/service_contract_model.dart';
import 'package:invictus/core/models/user_model.dart';
import 'package:invictus/core/models/workout_model.dart';
import 'package:invictus/core/models/diet_model.dart';
import 'package:invictus/core/services/marketplace_service.dart';
import 'package:invictus/core/services/fichas_service.dart';
import 'package:invictus/core/services/dietas_service.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';

class MarketplaceViewModel with ChangeNotifier {
  final MarketplaceService _marketplaceService;
  final FichasService _fichasService;
  final DietasService _dietasService;
  UserViewModel _userViewModel;

  MarketplaceViewModel(
    this._marketplaceService,
    this._fichasService,
    this._dietasService,
    this._userViewModel,
  );

  /// Atualiza o UserViewModel (usado pelo ProxyProvider)
  void updateUserViewModel(UserViewModel userViewModel) {
    _userViewModel = userViewModel;
    notifyListeners();
  }

  /// Obtém o ID do usuário atual
  String? get currentUserId => _userViewModel.user?.uid;

  /// Obtém o usuário atual
  UserModel? get currentUser => _userViewModel.user;

  // ============== STATE ==============

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;
  // Alias para compatibilidade com telas
  String? get errorMessage => _error;

  List<ProfessionalAdModel> _allAds = [];
  List<ProfessionalAdModel> get allAds => _allAds;
  // Alias para compatibilidade com telas
  List<ProfessionalAdModel> get marketplaceAds => _allAds;

  List<ProfessionalAdModel> _myAds = [];
  List<ProfessionalAdModel> get myAds => _myAds;

  List<ServiceContractModel> _myContracts = [];
  List<ServiceContractModel> get myContracts => _myContracts;

  List<ServiceContractModel> _myClients = [];
  List<ServiceContractModel> get myClients => _myClients;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  String? _selectedCategory;
  String? get selectedCategory => _selectedCategory;

  Map<String, dynamic>? _stats;
  Map<String, dynamic>? get stats => _stats;
  // Alias para compatibilidade com telas
  Map<String, dynamic>? get professionalStats => _stats;

  void clearData() {
    _searchQuery = '';
    _myClients = [];
    _myAds = [];
    _myContracts = [];
    _allAds = [];
  }

  // Categorias disponíveis
  static const List<String> availableCategories = [
    'Emagrecimento',
    'Ganho de Massa',
    'Reabilitação',
    'Condicionamento Físico',
    'Dieta Low Carb',
    'Dieta Vegetariana',
    'Nutrição Esportiva',
    'Treino Funcional',
    'Musculação',
    'Pilates',
  ];

  // ============== MARKETPLACE (Anúncios públicos) ==============

  /// Carrega todos os anúncios ativos para o marketplace
  Future<void> loadMarketplaceAds() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('MarketplaceViewModel: Carregando anúncios...');
      _allAds = await _marketplaceService.getActiveAds();
      print('MarketplaceViewModel: ${_allAds.length} anúncios carregados');
    } catch (e) {
      _error = 'Erro ao carregar anúncios: $e';
      print(_error);
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Busca anúncios por texto
  Future<void> searchAds(String query) async {
    _searchQuery = query;
    _isLoading = true;
    notifyListeners();

    try {
      if (query.isEmpty) {
        _allAds = await _marketplaceService.getActiveAds();
      } else {
        _allAds = await _marketplaceService.searchAds(query);
      }
    } catch (e) {
      _error = 'Erro na busca: $e';
      print(_error);
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Filtra por categoria
  Future<void> filterByCategory(String? category) async {
    _selectedCategory = category;
    _isLoading = true;
    notifyListeners();

    try {
      if (category == null || category.isEmpty) {
        _allAds = await _marketplaceService.getActiveAds();
      } else {
        _allAds = await _marketplaceService.getAdsByCategory(category);
      }
    } catch (e) {
      _error = 'Erro ao filtrar: $e';
      print(_error);
    }

    _isLoading = false;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    loadMarketplaceAds();
  }

  // ============== MEUS ANÚNCIOS (Profissional) ==============

  /// Carrega os anúncios do profissional logado
  Future<void> loadMyAds(String professionalId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _myAds = await _marketplaceService.getProfessionalAds(professionalId);

      // Carregar contagem de clientes para cada anúncio
      for (int i = 0; i < _myAds.length; i++) {
        final count = await _marketplaceService.getContractCountForAd(
          _myAds[i].id,
        );
        // Armazenar em cache se necessário
      }
    } catch (e) {
      _error = 'Erro ao carregar seus anúncios: $e';
      print(_error);
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Cria um novo anúncio
  Future<bool> createAd({
    required String professionalId,
    required String professionalName,
    required String professionalPhoto,
    required String title,
    required String specialty,
    required List<String> categories,
    required String description,
    required double pricePerSession,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final ad = await _marketplaceService.createAd(
        professionalId: professionalId,
        professionalName: professionalName,
        professionalPhoto: professionalPhoto,
        title: title,
        specialty: specialty,
        categories: categories,
        description: description,
        pricePerSession: pricePerSession,
      );

      _myAds.insert(0, ad);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Erro ao criar anúncio: $e';
      print(_error);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Atualiza um anúncio existente
  Future<bool> updateAd({
    required String adId,
    String? title,
    String? specialty,
    List<String>? categories,
    String? description,
    double? pricePerSession,
    bool? isActive,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _marketplaceService.updateAd(
        adId: adId,
        title: title,
        specialty: specialty,
        categories: categories,
        description: description,
        pricePerSession: pricePerSession,
        isActive: isActive,
      );

      // Atualizar localmente
      final index = _myAds.indexWhere((ad) => ad.id == adId);
      if (index != -1) {
        _myAds[index] = _myAds[index].copyWith(
          title: title,
          specialty: specialty,
          categories: categories,
          description: description,
          pricePerSession: pricePerSession,
          isActive: isActive,
          updatedAt: DateTime.now(),
        );
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Erro ao atualizar anúncio: $e';
      print(_error);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Remove um anúncio
  Future<bool> deleteAd(String adId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _marketplaceService.deleteAd(adId);
      _myAds.removeWhere((ad) => ad.id == adId);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Erro ao remover anúncio: $e';
      print(_error);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Obtém contagem de clientes para um anúncio
  Future<int> getClientCountForAd(String adId) async {
    try {
      return await _marketplaceService.getContractCountForAd(adId);
    } catch (e) {
      print('Erro ao contar clientes: $e');
      return 0;
    }
  }

  // ============== CONTRATAÇÃO ==============

  /// Contrata um profissional (cria contrato)
  Future<ServiceContractModel?> hireProfessional({
    required ProfessionalAdModel ad,
    required UserModel client,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Verificar se já contratou
      final alreadyHired = await _marketplaceService.hasClientContractedAd(
        client.uid,
        ad.id,
      );

      if (alreadyHired) {
        _error = 'Você já contratou este serviço';
        _isLoading = false;
        notifyListeners();
        return null;
      }

      final contract = await _marketplaceService.createContract(
        ad: ad,
        client: client,
      );

      _myContracts.insert(0, contract);
      _isLoading = false;
      notifyListeners();
      return contract;
    } catch (e) {
      _error = 'Erro ao contratar: $e';
      print(_error);
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Carrega contratos do cliente
  Future<void> loadMyContracts(String clientId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _myContracts = await _marketplaceService.getClientContracts(clientId);
    } catch (e) {
      _error = 'Erro ao carregar contratos: $e';
      print(_error);
    }

    _isLoading = false;
    notifyListeners();
  }

  // ============== CLIENTES DO PROFISSIONAL ==============

  /// Carrega os clientes (contratos aceitos) do profissional
  Future<void> loadMyClients(String professionalId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('MarketplaceViewModel: Carregando clientes para $professionalId');
      _myClients = await _marketplaceService.getAcceptedContracts(
        professionalId,
      );
      print('MarketplaceViewModel: ${_myClients.length} clientes carregados');
    } catch (e) {
      _error = 'Erro ao carregar clientes: $e';
      print(_error);
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Cria uma ficha de treino para um cliente
  Future<WorkoutModel?> createWorkoutForClient({
    required String clientId,
    required String professionalId,
    required String workoutName,
  }) async {
    try {
      final workout = await _marketplaceService.createWorkoutForClient(
        clientId: clientId,
        professionalId: professionalId,
        workoutName: workoutName,
      );
      return workout;
    } catch (e) {
      _error = 'Erro ao criar treino: $e';
      print(_error);
      notifyListeners();
      return null;
    }
  }

  /// Cria uma dieta para um cliente
  Future<DietModel?> createDietForClient({
    required String clientId,
    required String professionalId,
    required String dietName,
  }) async {
    try {
      final diet = await _marketplaceService.createDietForClient(
        clientId: clientId,
        professionalId: professionalId,
        dietName: dietName,
      );
      return diet;
    } catch (e) {
      _error = 'Erro ao criar dieta: $e';
      print(_error);
      notifyListeners();
      return null;
    }
  }

  // ============== RELATÓRIOS ==============

  /// Carrega estatísticas do profissional
  Future<void> loadProfessionalStats(
    String professionalId, {
    int? month,
    int? year,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      DateTime? startDate;
      DateTime? endDate;

      if (month != null && year != null) {
        startDate = DateTime(year, month, 1);
        endDate = DateTime(year, month + 1, 0, 23, 59, 59);
      }

      _stats = await _marketplaceService.getProfessionalStats(
        professionalId,
        startDate: startDate,
        endDate: endDate,
      );
    } catch (e) {
      _error = 'Erro ao carregar estatísticas: $e';
      print(_error);
    }

    _isLoading = false;
    notifyListeners();
  }
}
