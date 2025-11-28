import 'package:flutter/material.dart';
import 'package:invictus/core/models/professional_ad_model.dart';
import 'package:invictus/presentation/viewmodels/marketplace_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:provider/provider.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final _searchController = TextEditingController();
  String? _selectedCategory;

  // Categorias com ícones para melhor UX
  final List<Map<String, dynamic>> _categoriesData = [
    {'name': 'Emagrecimento', 'icon': Icons.fitness_center},
    {'name': 'Ganho de Massa', 'icon': Icons.sports_gymnastics},
    {'name': 'Musculação', 'icon': Icons.sports_mma},
    {'name': 'Funcional', 'icon': Icons.directions_run},
    {'name': 'Hipertrofia', 'icon': Icons.sports_kabaddi},
    {'name': 'Reabilitação', 'icon': Icons.healing},
    {'name': 'Condicionamento', 'icon': Icons.speed},
    {'name': 'Dieta Low Carb', 'icon': Icons.restaurant},
    {'name': 'Vegetariano', 'icon': Icons.eco},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MarketplaceViewModel>().loadMarketplaceAds();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    if (query.isEmpty) {
      context.read<MarketplaceViewModel>().loadMarketplaceAds();
    } else {
      context.read<MarketplaceViewModel>().searchAds(query);
    }
  }

  void _onCategorySelected(String? category) {
    setState(() {
      _selectedCategory = category;
    });
    if (category != null) {
      context.read<MarketplaceViewModel>().filterByCategory(category);
    } else {
      context.read<MarketplaceViewModel>().loadMarketplaceAds();
    }
  }

  void _showAdDetails(ProfessionalAdModel ad) {
    final colorScheme = Theme.of(context).colorScheme;
    final textColor = colorScheme.onSurface;
    final accentColor = colorScheme.primary;
    final green = colorScheme.secondary;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  // Header com foto e nome
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundImage: ad.professionalPhoto.isNotEmpty
                            ? NetworkImage(ad.professionalPhoto)
                            : null,
                        child: ad.professionalPhoto.isEmpty
                            ? Icon(Icons.person, size: 32, color: accentColor)
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ad.professionalName,
                              style: TextStyle(
                                color: textColor,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              _getSpecialtyLabel(ad.specialty),
                              style: TextStyle(
                                color: accentColor,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Título do anúncio
                  Text(
                    ad.title,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Categorias
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ad.categories.map((cat) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: accentColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(
                            color: accentColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Descrição
                  Text(
                    'Descrição',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ad.description,
                    style: TextStyle(
                      color: textColor.withOpacity(0.8),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Preço
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Valor por sessão',
                          style: TextStyle(color: textColor, fontSize: 14),
                        ),
                        Text(
                          'R\$ ${ad.pricePerSession.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: green,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Botão contratar
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: Consumer<MarketplaceViewModel>(
                      builder: (context, viewModel, child) {
                        return ElevatedButton(
                          onPressed: viewModel.isLoading
                              ? null
                              : () => _hireProfessional(ad),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: green,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: viewModel.isLoading
                              ? const SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Contratar',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _hireProfessional(ProfessionalAdModel ad) async {
    final userViewModel = context.read<UserViewModel>();
    final marketplaceViewModel = context.read<MarketplaceViewModel>();

    if (userViewModel.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Você precisa estar logado para contratar'),
        ),
      );
      return;
    }

    final contract = await marketplaceViewModel.hireProfessional(
      ad: ad,
      client: userViewModel.user!,
    );

    if (!mounted) return;
    Navigator.of(context).pop(); // Fecha o bottom sheet

    if (contract != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Você contratou ${ad.professionalName} com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            marketplaceViewModel.errorMessage ?? 'Erro ao contratar',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _getSpecialtyLabel(String specialty) {
    switch (specialty) {
      case 'personal':
        return 'Personal Trainer';
      case 'nutritionist':
        return 'Nutricionista';
      case 'both':
        return 'Personal + Nutricionista';
      default:
        return specialty;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).colorScheme.surface;
    final cardColor = Theme.of(context).navigationBarTheme.backgroundColor;
    final green = Theme.of(context).colorScheme.secondary;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final accentColor = Theme.of(context).colorScheme.primary;
    final surfacePrimary = Theme.of(context).colorScheme.surfaceContainerLowest;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        centerTitle: true,
        title: const Text(
          'Marketplace',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Campo de busca
                Container(
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Icon(Icons.search, color: textColor),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: _onSearch,
                          decoration: InputDecoration(
                            hintText:
                                'Buscar por nome, personal, nutricionista...',
                            hintStyle: TextStyle(
                              color: textColor.withOpacity(0.5),
                              fontSize: 14,
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      if (_searchController.text.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            _onSearch('');
                          },
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                Text(
                  'Categorias',
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                SizedBox(
                  height: 44,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categoriesData.length + 1, // +1 para "Todos"
                    itemBuilder: (context, index) {
                      // Primeiro item é "Todos"
                      if (index == 0) {
                        final isSelected = _selectedCategory == null;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => _onCategorySelected(null),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected ? accentColor : cardColor,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: isSelected
                                      ? accentColor
                                      : surfacePrimary,
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.apps,
                                    size: 18,
                                    color: isSelected
                                        ? Colors.white
                                        : accentColor,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Todos',
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : textColor,
                                      fontSize: 13,
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }

                      final categoryData = _categoriesData[index - 1];
                      final category = categoryData['name'] as String;
                      final icon = categoryData['icon'] as IconData;
                      final isSelected = _selectedCategory == category;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => _onCategorySelected(category),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected ? accentColor : cardColor,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: isSelected
                                    ? accentColor
                                    : surfacePrimary,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  icon,
                                  size: 16,
                                  color: isSelected
                                      ? Colors.white
                                      : accentColor,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  category,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : textColor,
                                    fontSize: 12,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Profissionais',
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Consumer<MarketplaceViewModel>(
                      builder: (context, viewModel, child) {
                        return Text(
                          '${viewModel.marketplaceAds.length} encontrados',
                          style: TextStyle(
                            color: textColor.withOpacity(0.6),
                            fontSize: 12,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Lista de profissionais
          Expanded(
            child: Consumer<MarketplaceViewModel>(
              builder: (context, viewModel, child) {
                if (viewModel.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (viewModel.errorMessage != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red.withOpacity(0.6),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Erro ao carregar anúncios',
                          style: TextStyle(
                            color: textColor.withOpacity(0.6),
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => viewModel.loadMarketplaceAds(),
                          child: const Text('Tentar novamente'),
                        ),
                      ],
                    ),
                  );
                }

                if (viewModel.marketplaceAds.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.storefront_outlined,
                          size: 64,
                          color: textColor.withOpacity(0.4),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Nenhum profissional disponível',
                          style: TextStyle(
                            color: textColor.withOpacity(0.6),
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Os profissionais aparecerão aqui\nquando criarem seus anúncios',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: textColor.withOpacity(0.4),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextButton.icon(
                          onPressed: () => viewModel.loadMarketplaceAds(),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Atualizar'),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => viewModel.loadMarketplaceAds(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: viewModel.marketplaceAds.length,
                    itemBuilder: (context, index) {
                      final ad = viewModel.marketplaceAds[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GestureDetector(
                          onTap: () => _showAdDetails(ad),
                          child: Container(
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: surfacePrimary,
                                width: 1.5,
                              ),
                            ),
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundImage:
                                      ad.professionalPhoto.isNotEmpty
                                      ? NetworkImage(ad.professionalPhoto)
                                      : null,
                                  child: ad.professionalPhoto.isEmpty
                                      ? Icon(Icons.person, color: accentColor)
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ad.professionalName,
                                        style: TextStyle(
                                          color: textColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        _getSpecialtyLabel(ad.specialty),
                                        style: TextStyle(
                                          color: accentColor,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        ad.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: textColor.withOpacity(0.7),
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'R\$ ${ad.pricePerSession.toStringAsFixed(2)}/sessão',
                                        style: TextStyle(
                                          color: green,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: green,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  onPressed: () => _showAdDetails(ad),
                                  child: Text(
                                    'Ver',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: cardColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ChipEspecialidade extends StatelessWidget {
  final String texto;

  const _ChipEspecialidade({required this.texto});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    final cardColor = Theme.of(context).navigationBarTheme.backgroundColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(texto, style: TextStyle(color: textColor, fontSize: 12)),
    );
  }
}
