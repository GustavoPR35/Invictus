import 'package:flutter/material.dart';

class CriarAnuncioPage extends StatefulWidget {
  const CriarAnuncioPage({super.key});

  @override
  State<CriarAnuncioPage> createState() => _CriarAnuncioPageState();
}

class _CriarAnuncioPageState extends State<CriarAnuncioPage> {
  final _formKey = GlobalKey<FormState>();

  final List<String> _especialidades = [
    'Personal Trainer',
    'Emagrecimento',
    'Ganho de Massa',
    'Reabilitação',
    'Nutrição',
  ];

  String? _especialidade;
  final _descricaoController = TextEditingController();
  final _precoController = TextEditingController();

  @override
  void dispose() {
    _descricaoController.dispose();
    _precoController.dispose();
    super.dispose();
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
        title: const Text('Criar anúncio'),
        backgroundColor: backgroundColor,
        elevation: 0,
        foregroundColor: textColor,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.0),
            child: Container(
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: cardBorderColor ?? Colors.transparent),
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
                    // Titutlo
                      TextFormField(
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
                      initialValue: _especialidade,
                      decoration: InputDecoration(
                        labelText: 'Especialidade',
                        labelStyle: TextStyle(color: accentColor),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: _especialidades
                          .map(
                            (e) => DropdownMenuItem(
                              value: e,
                              child: Text(e),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() => _especialidade = value);
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Selecione uma especialidade';
                        }
                        return null;
                      },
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
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Preço (R\$)',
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
                            value.replaceAll(',', '.').trim());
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
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            // aqui você salva/enviar anúncio
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Anúncio criado com sucesso!'),
                                backgroundColor: accentColor,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: superAccentColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: const Text(
                          'Publicar anúncio',
                          style: TextStyle(fontWeight: FontWeight.bold),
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
    );
  }
}
