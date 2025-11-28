import 'package:flutter/material.dart';
import 'package:invictus/core/models/professional_ad_model.dart';
import 'package:invictus/presentation/viewmodels/marketplace_viewmodel.dart';
import 'package:invictus/presentation/views/criar_anuncio_screen.dart';
import 'package:provider/provider.dart';

class PlanosPage extends StatefulWidget {
  const PlanosPage({super.key});

  @override
  State<PlanosPage> createState() => _PlanosPageState();
}

class _PlanosPageState extends State<PlanosPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = context.read<MarketplaceViewModel>();
      final userId = viewModel.currentUserId;
      if (userId != null) {
        viewModel.loadMyAds(userId);
      }
    });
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

  Future<void> _confirmDelete(ProfessionalAdModel ad) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir anúncio'),
        content: Text('Tem certeza que deseja excluir "${ad.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final success = await context.read<MarketplaceViewModel>().deleteAd(
        ad.id,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Anúncio excluído com sucesso!'
                  : 'Erro ao excluir anúncio',
            ),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _editAd(ProfessionalAdModel ad) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => CriarAnuncioPage(adToEdit: ad)),
    );
    if (result == true && mounted) {
      final viewModel = context.read<MarketplaceViewModel>();
      final userId = viewModel.currentUserId;
      if (userId != null) {
        viewModel.loadMyAds(userId);
      }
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
          'Meus anúncios',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<MarketplaceViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.myAds.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.campaign_outlined,
                    size: 64,
                    color: textColor.withOpacity(0.4),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Você ainda não tem anúncios',
                    style: TextStyle(
                      color: textColor.withOpacity(0.6),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Crie seu primeiro anúncio para\natrair clientes!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: textColor.withOpacity(0.4),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () {
              final userId = viewModel.currentUserId;
              if (userId != null) {
                return viewModel.loadMyAds(userId);
              }
              return Future.value();
            },
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 16.0,
              ),
              itemCount: viewModel.myAds.length,
              itemBuilder: (context, index) {
                final ad = viewModel.myAds[index];

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: surfacePrimary, width: 1.5),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ad.title,
                                    style: TextStyle(
                                      color: textColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _getSpecialtyLabel(ad.specialty),
                                    style: TextStyle(
                                      color: accentColor,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: ad.isActive
                                    ? green.withOpacity(0.2)
                                    : Colors.grey.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                ad.isActive ? 'Ativo' : 'Inativo',
                                style: TextStyle(
                                  color: ad.isActive ? green : Colors.grey,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          ad.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: textColor.withOpacity(0.7),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: ad.categories.take(3).map((cat) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: accentColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                cat,
                                style: TextStyle(
                                  color: accentColor,
                                  fontSize: 10,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text(
                              'R\$ ${ad.pricePerSession.toStringAsFixed(2)}/sessão',
                              style: TextStyle(
                                color: green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Icon(
                              Icons.people_outline,
                              size: 16,
                              color: textColor.withOpacity(0.6),
                            ),
                            const SizedBox(width: 4),
                            FutureBuilder<int>(
                              future: viewModel.getClientCountForAd(ad.id),
                              builder: (context, snapshot) {
                                final count = snapshot.data ?? 0;
                                return Text(
                                  '$count cliente${count != 1 ? 's' : ''}',
                                  style: TextStyle(
                                    color: textColor.withOpacity(0.6),
                                    fontSize: 12,
                                  ),
                                );
                              },
                            ),
                            const Spacer(),
                            IconButton(
                              onPressed: () => _editAd(ad),
                              icon: Icon(
                                Icons.edit_outlined,
                                color: accentColor,
                                size: 20,
                              ),
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(8),
                            ),
                            IconButton(
                              onPressed: () => _confirmDelete(ad),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                                size: 20,
                              ),
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(8),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
