import 'package:flutter/material.dart';
import 'package:invictus/presentation/widgets/professional_card.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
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
              textoBotao: 'Contratar',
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
              textoBotao: 'Contratar',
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
              textoBotao: 'Contratar',
            ),
            const SizedBox(height: 80),
          ],
        ),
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
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto,
        style: TextStyle(color: textColor, fontSize: 12),
      ),
    );
  }
}

// class _ProfissionalCard extends StatelessWidget {
//   final Color? cardColor;
//   final Color green;
//   final String nome;
//   final String especialidade;
//   final String titulo;
//   final String descricao;
//   final String preco;
//   final String imageUrl;

//   const _ProfissionalCard({
//     required this.cardColor,
//     required this.green,
//     required this.nome,
//     required this.especialidade,
//     required this.descricao,
//     required this.preco,
//     required this.imageUrl,
//     required this.titulo,
//   });

//   @override
//   Widget build(BuildContext context) {
//       final textColor = Theme.of(context).colorScheme.onSurface;
//       final secondColor = Theme.of(context).colorScheme.primary;
//       final surfacePrimary = Theme.of(context).colorScheme.surfaceContainerLowest;
//     return Container(
//     decoration: BoxDecoration(
//       color: cardColor,
//       borderRadius: BorderRadius.circular(16),
//       border: Border.all(
//         color: surfacePrimary,
//         width: 1.5, // ajuste a espessura
//       ),
//     ),
//       padding: const EdgeInsets.all(12),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: 24,
//             backgroundImage: NetworkImage(imageUrl),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   nome,
//                   style: TextStyle(
//                     color: textColor,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 Text(
//                   especialidade,
//                   style: TextStyle(
//                     color: secondColor,
//                     fontSize: 12,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   descricao,
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                   style: TextStyle(
//                     color: secondColor,
//                     fontSize: 11,
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   preco,
//                   style: TextStyle(
//                     color: green,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(width: 8),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.end,
//             children: [
//               const SizedBox(height: 12),
//               ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: green,
                  
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                 ),
//                 onPressed: () {},
//                 child: Text(
//                   'Contratar',
//                   style: TextStyle(fontSize: 14, color: cardColor),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }
