import 'package:flutter/material.dart';

class RelatoriosPage extends StatefulWidget {
  const RelatoriosPage({super.key});

  @override
  State<RelatoriosPage> createState() => _RelatoriosPageState();
}

class _RelatoriosPageState extends State<RelatoriosPage> {
  final _clientes = [
    {'nome': 'Maria Silva', 'valor': 250.0},
    {'nome': 'João Souza', 'valor': 150.0},
    {'nome': 'Ana Oliveira', 'valor': 200.0},
  ];

  double get _totalValor =>
      _clientes.fold(0.0, (sum, c) => sum + (c['valor'] as double));

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final backgroundColor = colorScheme.surfaceContainerHighest;
    final cardBorderColor = colorScheme.surfaceContainerLowest;
    final surfaceColor = colorScheme.surface;
    final textColor = colorScheme.onSurface;
    final accentColor = colorScheme.primary;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('Relatórios'),
        backgroundColor: backgroundColor,
        elevation: 0,
        foregroundColor: textColor,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Cards de resumo
            Row(
              children: [
                Expanded(
                  child: _ResumoCard(
                    title: 'Clientes',
                    value: _clientes.length.toString(),
                    icon: Icons.group,
                    color: accentColor,
                    surfaceColor: surfaceColor,
                    borderColor: cardBorderColor,
                    textColor: textColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ResumoCard(
                    title: 'Valor total',
                    value: 'R\$ ${_totalValor.toStringAsFixed(2)}',
                    icon: Icons.payments,
                    color: Colors.green,
                    surfaceColor: surfaceColor,
                    borderColor: cardBorderColor,
                    textColor: textColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            Text(
              'Detalhamento por cliente',
              style: TextStyle(
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(16.0),
                    border: Border.all(color: cardBorderColor),
                  ),
                  child: ListView.separated(
                    itemCount: _clientes.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      color: cardBorderColor.withOpacity(0.6),
                    ),
                    itemBuilder: (context, index) {
                      final cliente = _clientes[index];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: accentColor.withOpacity(0.15),
                          child: Icon(
                            Icons.person,
                            color: accentColor,
                          ),
                        ),
                        title: Text(
                          cliente['nome'] as String,
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          'Valor pago: R\$ ${(cliente['valor'] as double).toStringAsFixed(2)}',
                          style: TextStyle(
                            color: accentColor,
                            fontSize: 13,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResumoCard extends StatelessWidget {
  const _ResumoCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.surfaceColor,
    required this.borderColor,
    required this.textColor,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final Color surfaceColor;
  final Color borderColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: textColor.withOpacity(0.8),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
