import 'package:flutter/material.dart';

class ProfissionalCard extends StatelessWidget {
  final Color? cardColor;
  final Color green;
  final String nome;
  final String especialidade;
  final String titulo;
  final String descricao;
  final String preco;
  final String imageUrl;
  final String textoBotao;
  final String id;
  
  const ProfissionalCard({
    required this.cardColor,
    required this.green,
    required this.nome,
    required this.especialidade,
    required this.descricao,
    required this.preco,
    required this.imageUrl,
    required this.titulo,
    required this.textoBotao,
    required this.id,
  });

  @override
  Widget build(BuildContext context) {
      final textColor = Theme.of(context).colorScheme.onSurface;
      final secondColor = Theme.of(context).colorScheme.primary;
      final surfacePrimary = Theme.of(context).colorScheme.surfaceContainerLowest;
    return Container(
    decoration: BoxDecoration(
      color: cardColor,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: surfacePrimary,
        width: 1.5, // ajuste a espessura
      ),
    ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundImage: NetworkImage(imageUrl),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nome,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  especialidade,
                  style: TextStyle(
                    color: secondColor,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  descricao,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: secondColor,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  preco,
                  style: TextStyle(
                    color: green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: () {},
                child: Text(
                  textoBotao,
                  style: TextStyle(fontSize: 14, color: cardColor),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}