import 'package:flutter/material.dart';
import 'package:invictus/core/models/professional_ad_model.dart';
import 'package:invictus/presentation/viewmodels/marketplace_viewmodel.dart';
import 'package:provider/provider.dart';

class CriarAnuncioPage extends StatefulWidget {
  final ProfessionalAdModel? adToEdit;

  const CriarAnuncioPage({super.key, this.adToEdit});

  @override
  State<CriarAnuncioPage> createState() => _CriarAnuncioPageState();
}

class _CriarAnuncioPageState extends State<CriarAnuncioPage> {
  final _formKey = GlobalKey<FormState>();

  final List<String> _specialtyOptions = ['personal', 'nutritionist', 'both'];

  final List<String> _allCategories = [
    'Emagrecimento',
    'Ganho de Massa',
    'Reabilitação',
    'Condicionamento Físico',
    'Musculação',
    'Funcional',
    'Dieta Low Carb',
    'Dieta Cetogênica',
    'Vegetariano',
    'Vegano',
    'Hipertrofia',
    'Flexibilidade',
    'Esportes',
  ];

  String? _selectedSpecialty;
  final Set<String> _selectedCategories = {};
  final _titleController = TextEditingController();
  final _descricaoController = TextEditingController();
  final _precoController = TextEditingController();

  bool get _isEditing => widget.adToEdit != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final ad = widget.adToEdit!;
      _titleController.text = ad.title;
      _selectedSpecialty = ad.specialty;
      _selectedCategories.addAll(ad.categories);
      _descricaoController.text = ad.description;
      _precoController.text = ad.pricePerSession.toString();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descricaoController.dispose();
    _precoController.dispose();
    super.dispose();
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

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione ao menos uma categoria')),
      );
      return;
    }

    final viewModel = context.read<MarketplaceViewModel>();
    final preco = double.parse(
      _precoController.text.replaceAll(',', '.').trim(),
    );

    bool success;
    if (_isEditing) {
      success = await viewModel.updateAd(
        adId: widget.adToEdit!.id,
        title: _titleController.text.trim(),
        specialty: _selectedSpecialty!,
        categories: _selectedCategories.toList(),
        description: _descricaoController.text.trim(),
        pricePerSession: preco,
      );
    } else {
      final user = viewModel.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erro: usuário não encontrado'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      success = await viewModel.createAd(
        professionalId: user.uid,
        professionalName: user.nome,
        professionalPhoto: user.profilePicUrl,
        title: _titleController.text.trim(),
        specialty: _selectedSpecialty!,
        categories: _selectedCategories.toList(),
        description: _descricaoController.text.trim(),
        pricePerSession: preco,
      );
    }

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Anúncio atualizado com sucesso!'
                : 'Anúncio criado com sucesso!',
          ),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(viewModel.errorMessage ?? 'Erro ao salvar anúncio'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final backgroundColor = colorScheme.surface;
    final cardBorderColor = colorScheme.surfaceContainerLowest;
    final textColor = colorScheme.onSurface;
    final accentColor = colorScheme.primary;
    final superAccentColor = colorScheme.secondary;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar anúncio' : 'Criar anúncio'),
        backgroundColor: backgroundColor,
        elevation: 0,
        foregroundColor: textColor,
      ),
      body: Consumer<MarketplaceViewModel>(
        builder: (context, viewModel, child) {
          return Stack(
            children: [
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24.0,
                    vertical: 16.0,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: cardBorderColor),
                      ),
                      padding: const EdgeInsets.all(20.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Detalhes do anúncio',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Título
                            TextFormField(
                              controller: _titleController,
                              keyboardType: TextInputType.text,
                              decoration: InputDecoration(
                                labelText: 'Título do anúncio',
                                labelStyle: TextStyle(color: accentColor),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Informe o título';
                                }
                                if (value.trim().length < 3) {
                                  return 'O título deve ter pelo menos 3 caracteres';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 16),

                            // Especialidade
                            DropdownButtonFormField<String>(
                              value: _selectedSpecialty,
                              decoration: InputDecoration(
                                labelText: 'Especialidade',
                                labelStyle: TextStyle(color: accentColor),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              items: _specialtyOptions
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(_getSpecialtyLabel(e)),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                setState(() => _selectedSpecialty = value);
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Selecione uma especialidade';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Categorias (múltipla seleção)
                            Text(
                              'Categorias',
                              style: TextStyle(
                                color: accentColor,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _allCategories.map((cat) {
                                final isSelected = _selectedCategories.contains(
                                  cat,
                                );
                                return FilterChip(
                                  label: Text(cat),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    setState(() {
                                      if (selected) {
                                        _selectedCategories.add(cat);
                                      } else {
                                        _selectedCategories.remove(cat);
                                      }
                                    });
                                  },
                                  selectedColor: accentColor.withOpacity(0.3),
                                  checkmarkColor: accentColor,
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 16),

                            // Descrição
                            TextFormField(
                              controller: _descricaoController,
                              maxLines: 4,
                              decoration: InputDecoration(
                                labelText: 'Descrição do anúncio',
                                alignLabelWithHint: true,
                                labelStyle: TextStyle(color: accentColor),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Informe uma descrição';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Preço
                            TextFormField(
                              controller: _precoController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: InputDecoration(
                                labelText: 'Preço por sessão (R\$)',
                                labelStyle: TextStyle(color: accentColor),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Informe o preço';
                                }
                                final parsed = double.tryParse(
                                  value.replaceAll(',', '.').trim(),
                                );
                                if (parsed == null || parsed <= 0) {
                                  return 'Informe um valor válido';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 24),

                            SizedBox(
                              height: 48,
                              child: ElevatedButton(
                                onPressed: viewModel.isLoading
                                    ? null
                                    : _submitForm,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: superAccentColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                ),
                                child: Text(
                                  _isEditing
                                      ? 'Salvar alterações'
                                      : 'Publicar anúncio',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (viewModel.isLoading)
                Container(
                  color: Colors.black26,
                  child: const Center(child: CircularProgressIndicator()),
                ),
            ],
          );
        },
      ),
    );
  }
}
