import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:invictus/core/models/professional_ad_model.dart';
import 'package:invictus/core/models/service_contract_model.dart';
import 'package:invictus/core/models/user_model.dart';
import 'package:invictus/core/models/workout_model.dart';
import 'package:invictus/core/models/diet_model.dart';

class MarketplaceService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ============== PROFESSIONAL ADS ==============

  /// Cria um novo anúncio de profissional
  Future<ProfessionalAdModel> createAd({
    required String professionalId,
    required String professionalName,
    required String professionalPhoto,
    required String title,
    required String specialty,
    required List<String> categories,
    required String description,
    required double pricePerSession,
  }) async {
    final docRef = _db.collection('professional_ads').doc();
    final now = DateTime.now();

    final ad = ProfessionalAdModel(
      id: docRef.id,
      professionalId: professionalId,
      professionalName: professionalName,
      professionalPhoto: professionalPhoto,
      title: title,
      specialty: specialty,
      categories: categories,
      description: description,
      pricePerSession: pricePerSession,
      isActive: true,
      createdAt: now,
      updatedAt: now,
    );

    await docRef.set(ad.toMap());
    return ad;
  }

  /// Atualiza um anúncio existente
  Future<void> updateAd({
    required String adId,
    String? title,
    String? specialty,
    List<String>? categories,
    String? description,
    double? pricePerSession,
    bool? isActive,
  }) async {
    final Map<String, dynamic> updates = {
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    };

    if (title != null) updates['title'] = title;
    if (specialty != null) updates['specialty'] = specialty;
    if (categories != null) updates['categories'] = categories;
    if (description != null) updates['description'] = description;
    if (pricePerSession != null) updates['pricePerSession'] = pricePerSession;
    if (isActive != null) updates['isActive'] = isActive;

    await _db.collection('professional_ads').doc(adId).update(updates);
  }

  /// Remove um anúncio
  Future<void> deleteAd(String adId) async {
    await _db.collection('professional_ads').doc(adId).delete();
  }

  /// Busca todos os anúncios ativos para o marketplace
  Future<List<ProfessionalAdModel>> getActiveAds() async {
    try {
      final snapshot = await _db
          .collection('professional_ads')
          .where('isActive', isEqualTo: true)
          .get();

      final ads = snapshot.docs
          .map((doc) => ProfessionalAdModel.fromMap(doc.data()))
          .toList();

      // Ordenar localmente por data de criação (descending)
      ads.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return ads;
    } catch (e) {
      print('Erro ao buscar anúncios ativos: $e');
      rethrow;
    }
  }

  /// Busca anúncios de um profissional específico
  Future<List<ProfessionalAdModel>> getProfessionalAds(
    String professionalId,
  ) async {
    try {
      final snapshot = await _db
          .collection('professional_ads')
          .where('professionalId', isEqualTo: professionalId)
          .get();

      final ads = snapshot.docs
          .map((doc) => ProfessionalAdModel.fromMap(doc.data()))
          .toList();

      // Ordenar localmente por data de criação (descending)
      ads.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return ads;
    } catch (e) {
      print('Erro ao buscar anúncios do profissional: $e');
      rethrow;
    }
  }

  /// Busca um anúncio por ID
  Future<ProfessionalAdModel?> getAdById(String adId) async {
    final doc = await _db.collection('professional_ads').doc(adId).get();
    if (!doc.exists) return null;
    return ProfessionalAdModel.fromMap(doc.data()!);
  }

  /// Busca anúncios por categoria
  Future<List<ProfessionalAdModel>> getAdsByCategory(String category) async {
    final snapshot = await _db
        .collection('professional_ads')
        .where('isActive', isEqualTo: true)
        .where('categories', arrayContains: category)
        .get();

    return snapshot.docs
        .map((doc) => ProfessionalAdModel.fromMap(doc.data()))
        .toList();
  }

  /// Busca anúncios por texto (título, descrição, nome, categoria ou tipo)
  Future<List<ProfessionalAdModel>> searchAds(String query) async {
    // Firestore não suporta full-text search nativo
    // Então buscamos todos os ativos e filtramos localmente
    final ads = await getActiveAds();
    final queryLower = query.toLowerCase().trim();

    // Mapeamento de termos de busca para specialty
    String? matchedSpecialty;
    if (_matchesPersonalTerms(queryLower)) {
      matchedSpecialty = 'personal';
    } else if (_matchesNutritionistTerms(queryLower)) {
      matchedSpecialty = 'nutritionist';
    }

    return ads.where((ad) {
      // Busca por specialty (tipo de profissional)
      if (matchedSpecialty != null) {
        if (ad.specialty == matchedSpecialty || ad.specialty == 'both') {
          return true;
        }
      }

      // Busca por texto em outros campos
      return ad.title.toLowerCase().contains(queryLower) ||
          ad.description.toLowerCase().contains(queryLower) ||
          ad.professionalName.toLowerCase().contains(queryLower) ||
          ad.categories.any((c) => c.toLowerCase().contains(queryLower)) ||
          ad.specialtyDisplay.toLowerCase().contains(queryLower);
    }).toList();
  }

  /// Verifica se o termo corresponde a personal trainer
  bool _matchesPersonalTerms(String query) {
    const terms = [
      'personal',
      'treino',
      'trainer',
      'treinador',
      'academia',
      'musculação',
      'exercício',
      'exercicio',
      'fitness',
    ];
    return terms.any((term) => query.contains(term));
  }

  /// Verifica se o termo corresponde a nutricionista
  bool _matchesNutritionistTerms(String query) {
    const terms = [
      'nutri',
      'nutricionista',
      'dieta',
      'alimentação',
      'alimentacao',
      'nutrição',
      'nutricao',
      'comida',
      'refeição',
      'refeicao',
    ];
    return terms.any((term) => query.contains(term));
  }

  // ============== SERVICE CONTRACTS ==============

  /// Cria um novo contrato (contratação)
  Future<ServiceContractModel> createContract({
    required ProfessionalAdModel ad,
    required UserModel client,
  }) async {
    final docRef = _db.collection('service_contracts').doc();
    final now = DateTime.now();

    final contract = ServiceContractModel(
      id: docRef.id,
      adId: ad.id,
      professionalId: ad.professionalId,
      clientId: client.uid,
      professionalName: ad.professionalName,
      professionalPhoto: ad.professionalPhoto,
      clientName: client.nome,
      clientPhoto: client.profilePicUrl,
      specialty: ad.specialty,
      adTitle: ad.title,
      priceAgreed: ad.pricePerSession,
      status: ContractStatus.accepted, // Instantâneo conforme requisito
      createdAt: now,
      respondedAt: now,
    );

    await docRef.set(contract.toMap());
    return contract;
  }

  /// Atualiza o status de um contrato
  Future<void> updateContractStatus(
    String contractId,
    ContractStatus newStatus,
  ) async {
    final Map<String, dynamic> updates = {'status': newStatus.name};

    if (newStatus == ContractStatus.accepted ||
        newStatus == ContractStatus.rejected) {
      updates['respondedAt'] = Timestamp.fromDate(DateTime.now());
    }

    if (newStatus == ContractStatus.completed) {
      updates['completedAt'] = Timestamp.fromDate(DateTime.now());
    }

    await _db.collection('service_contracts').doc(contractId).update(updates);
  }

  /// Busca contratos de um profissional
  Future<List<ServiceContractModel>> getProfessionalContracts(
    String professionalId,
  ) async {
    try {
      final snapshot = await _db
          .collection('service_contracts')
          .where('professionalId', isEqualTo: professionalId)
          .get();

      final contracts = snapshot.docs
          .map((doc) => ServiceContractModel.fromMap(doc.data()))
          .toList();

      // Ordenar localmente por data de criação (descending)
      contracts.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return contracts;
    } catch (e) {
      print('Erro ao buscar contratos do profissional: $e');
      rethrow;
    }
  }

  /// Busca contratos aceitos de um profissional (clientes ativos)
  Future<List<ServiceContractModel>> getAcceptedContracts(
    String professionalId,
  ) async {
    try {
      print(
        'MarketplaceService: Buscando clientes para profissional $professionalId',
      );

      // Buscar todos os contratos do profissional e filtrar localmente
      // Isso evita a necessidade de índice composto no Firestore
      final snapshot = await _db
          .collection('service_contracts')
          .where('professionalId', isEqualTo: professionalId)
          .get();

      print(
        'MarketplaceService: ${snapshot.docs.length} contratos totais encontrados',
      );

      final contracts = snapshot.docs
          .map((doc) {
            try {
              return ServiceContractModel.fromMap(doc.data());
            } catch (e) {
              print(
                'MarketplaceService: Erro ao parsear contrato ${doc.id}: $e',
              );
              return null;
            }
          })
          .whereType<ServiceContractModel>()
          .where((c) => c.status == ContractStatus.accepted)
          .toList();

      print(
        'MarketplaceService: ${contracts.length} contratos aceitos após filtro',
      );

      // Ordenar localmente por data de criação (descending)
      contracts.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return contracts;
    } catch (e) {
      print('Erro ao buscar contratos aceitos: $e');
      rethrow;
    }
  }

  /// Busca contratos de um cliente
  Future<List<ServiceContractModel>> getClientContracts(String clientId) async {
    try {
      final snapshot = await _db
          .collection('service_contracts')
          .where('clientId', isEqualTo: clientId)
          .get();

      final contracts = snapshot.docs
          .map((doc) => ServiceContractModel.fromMap(doc.data()))
          .toList();

      // Ordenar localmente por data de criação (descending)
      contracts.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return contracts;
    } catch (e) {
      print('Erro ao buscar contratos do cliente: $e');
      rethrow;
    }
  }

  /// Conta quantos contratos um anúncio tem
  Future<int> getContractCountForAd(String adId) async {
    final snapshot = await _db
        .collection('service_contracts')
        .where('adId', isEqualTo: adId)
        .where('status', isEqualTo: ContractStatus.accepted.name)
        .count()
        .get();

    return snapshot.count ?? 0;
  }

  /// Verifica se um cliente já contratou um anúncio específico
  Future<bool> hasClientContractedAd(String clientId, String adId) async {
    final snapshot = await _db
        .collection('service_contracts')
        .where('clientId', isEqualTo: clientId)
        .where('adId', isEqualTo: adId)
        .where('status', isEqualTo: ContractStatus.accepted.name)
        .limit(1)
        .get();

    return snapshot.docs.isNotEmpty;
  }

  // ============== RELATÓRIOS ==============

  /// Obtém estatísticas para relatórios do profissional
  Future<Map<String, dynamic>> getProfessionalStats(
    String professionalId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      print('MarketplaceService: Buscando stats para $professionalId');

      final snapshot = await _db
          .collection('service_contracts')
          .where('professionalId', isEqualTo: professionalId)
          .where('status', isEqualTo: ContractStatus.accepted.name)
          .get();

      print('MarketplaceService: ${snapshot.docs.length} contratos para stats');

      final contracts = snapshot.docs
          .map((doc) => ServiceContractModel.fromMap(doc.data()))
          .toList();

      // Filtrar por data se especificado
      List<ServiceContractModel> filteredContracts = contracts;
      if (startDate != null) {
        filteredContracts = filteredContracts
            .where((c) => c.createdAt.isAfter(startDate))
            .toList();
      }
      if (endDate != null) {
        filteredContracts = filteredContracts
            .where((c) => c.createdAt.isBefore(endDate))
            .toList();
      }

      // Calcular estatísticas
      final totalClients = filteredContracts
          .map((c) => c.clientId)
          .toSet()
          .length;
      final totalValue = filteredContracts.fold<double>(
        0,
        (total, c) => total + c.priceAgreed,
      );

      // Agrupar por anúncio
      final Map<String, List<ServiceContractModel>> byAd = {};
      for (final contract in filteredContracts) {
        byAd.putIfAbsent(contract.adId, () => []).add(contract);
      }

      // Contar anúncios ativos do profissional
      final adsSnapshot = await _db
          .collection('professional_ads')
          .where('professionalId', isEqualTo: professionalId)
          .where('isActive', isEqualTo: true)
          .count()
          .get();
      final totalActiveAds = adsSnapshot.count ?? 0;

      // Contratos deste mês (se não houver filtro, usar mês atual)
      final now = DateTime.now();
      final monthStart = startDate ?? DateTime(now.year, now.month, 1);
      final monthEnd =
          endDate ?? DateTime(now.year, now.month + 1, 0, 23, 59, 59);

      final contractsThisMonth = contracts.where((c) {
        return c.createdAt.isAfter(monthStart) &&
            c.createdAt.isBefore(monthEnd);
      }).length;

      return {
        'totalClients': totalClients,
        'totalContracts': filteredContracts.length,
        'totalRevenue': totalValue,
        'totalActiveAds': totalActiveAds,
        'contractsThisMonth': contractsThisMonth,
        'contractsByAd': byAd,
        'contracts': filteredContracts,
      };
    } catch (e) {
      print('Erro ao buscar estatísticas: $e');
      rethrow;
    }
  }

  // ============== CRIAÇÃO DE TREINO/DIETA PARA CLIENTE ==============

  /// Cria uma ficha de treino para um cliente
  Future<WorkoutModel> createWorkoutForClient({
    required String clientId,
    required String professionalId,
    required String workoutName,
  }) async {
    final docRef = _db.collection('workouts').doc();
    final now = DateTime.now();

    // Salvar como DocumentReference para manter consistência com o padrão do Firebase
    final workoutData = {
      'name': workoutName,
      'user_id': _db.collection('usuarios').doc(clientId),
      'creator_id': _db.collection('usuarios').doc(professionalId),
      'created_at': FieldValue.serverTimestamp(),
    };

    await docRef.set(workoutData);

    return WorkoutModel(
      id: docRef.id,
      name: workoutName,
      userId: clientId,
      creatorId: professionalId,
      createdAt: now,
      exercises: [],
    );
  }

  /// Cria uma dieta para um cliente
  Future<DietModel> createDietForClient({
    required String clientId,
    required String professionalId,
    required String dietName,
  }) async {
    final docRef = _db.collection('diets').doc();
    final now = DateTime.now();

    // Salvar como DocumentReference para manter consistência com o padrão do Firebase
    final dietData = {
      'name': dietName,
      'user_id': _db.collection('usuarios').doc(clientId),
      'creator_id': _db.collection('usuarios').doc(professionalId),
      'created_at': FieldValue.serverTimestamp(),
    };

    await docRef.set(dietData);

    return DietModel(
      id: docRef.id,
      name: dietName,
      userId: clientId,
      creatorId: professionalId,
      createdAt: now,
      mealItems: [],
    );
  }
}
