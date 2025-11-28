import 'package:flutter/material.dart';
import 'package:invictus/presentation/widgets/professional_card.dart';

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
          'Meus anúncios',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),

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
