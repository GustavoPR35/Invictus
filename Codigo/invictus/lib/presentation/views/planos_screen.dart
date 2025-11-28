import 'package:flutter/material.dart';

// substitui por um import de widgets
class ProfessionalAd {
  String id;
  String nome;
  String especialidade;
  String titulo;
  String descricao;
  String preco;
  String imageUrl;

  ProfessionalAd({
    required this.id,
    required this.nome,
    required this.especialidade,
    required this.titulo;
    required this.descricao,
    required this.preco,
    required this.imageUrl,
  });
}

class PlanosPage extends StatefulWidget {
  const PlanosPage({super.key});

  @override
  State<PlanosPage> createState() => _PlanosPageState();
}

class _PlanosPageState extends State<PlanosPage> {
  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).colorScheme.surface;
    final cardColor = Theme.of(context).navigationBarTheme.backgroundColor;
    final green = Theme.of(context).colorScheme.secondary;
    final textColor = Theme.of(context).colorScheme.onSurface;
    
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // campo de busca
            Container(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Icon(Icons.search, color: textColor),
                  SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Buscar profissionais ou especialidades...',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  Icon(Icons.filter_list, color: textColor),
                  SizedBox(width: 4),
                  Icon(Icons.location_on_outlined, color: textColor),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Text(
              'Especialidades Populares',
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: const [
                _ChipEspecialidade(texto: 'Emagrecimento'),
                _ChipEspecialidade(texto: 'Ganho de Massa'),
                _ChipEspecialidade(texto: 'Reabilitação'),
              ],
            ),
            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Profissionais em Destaque',
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Ver Todos',
                  style: TextStyle(
                    color: textColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // lista de cards (fixa só para exemplo)
            ProfissionalCard(
              cardColor: cardColor,
              green: green,
              nome: 'Dr. Carlos Silva',
              especialidade: 'Personal Trainer',
              descricao:
                  'Especialista em emagrecimento e condicionamento físico',
              preco: 'R\$ 80/sessão',
              imageUrl: 'https://via.placeholder.com/150',
              titulo: 'teste',
              id: '1',
              textoBotao: 'Excluir',
            ),
            const SizedBox(height: 12),
            ProfissionalCard(
              cardColor: cardColor,
              green: green,
              nome: 'Dra. Ana Costa',
              especialidade: 'Nutricionista',
              descricao:
                  'Planos alimentares personalizados para seus objetivos',
              preco: 'R\$ 360/sessão',
              imageUrl: 'https://via.placeholder.com/150',
              titulo: 'teste',
                            id: '2',
              textoBotao: 'Excluir',
            ),
            const SizedBox(height: 12),
            ProfissionalCard(
              cardColor: cardColor,
              green: green,
              nome: 'Dr. Rafael Lima',
              especialidade: 'Fisioterapeuta',
              descricao:
                  'Reabilitação e prevenção de lesões esportivas',
              preco: 'R\$ 100/sessão',
              imageUrl: 'https://via.placeholder.com/150',
              titulo: 'teste',
                            id: '3',
              textoBotao: 'Excluir',
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),

    );
  }
}

