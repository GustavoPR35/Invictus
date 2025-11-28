import 'package:flutter/material.dart';
import 'package:invictus/presentation/viewmodels/marketplace_viewmodel.dart';
import 'package:provider/provider.dart';

class RelatoriosPage extends StatefulWidget {
  const RelatoriosPage({super.key});

  @override
  State<RelatoriosPage> createState() => _RelatoriosPageState();
}

class _RelatoriosPageState extends State<RelatoriosPage> {
  DateTime _selectedMonth = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadStats();
    });
  }

  void _loadStats() {
    final viewModel = context.read<MarketplaceViewModel>();
    final userId = viewModel.currentUserId;
    print('RelatoriosPage: userId = $userId');
    if (userId != null) {
      // Carregar estatísticas
      viewModel.loadProfessionalStats(
        userId,
        month: _selectedMonth.month,
        year: _selectedMonth.year,
      );
      // Carregar lista de clientes também
      viewModel.loadMyClients(userId);
    } else {
      print('RelatoriosPage: ERRO - userId é null!');
    }
  }

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + delta,
      );
    });
    _loadStats();
  }

  String _getMonthName(int month) {
    const months = [
      'Janeiro',
      'Fevereiro',
      'Março',
      'Abril',
      'Maio',
      'Junho',
      'Julho',
      'Agosto',
      'Setembro',
      'Outubro',
      'Novembro',
      'Dezembro',
    ];
    return months[month - 1];
  }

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
      body: Consumer<MarketplaceViewModel>(
        builder: (context, viewModel, child) {
          final stats = viewModel.professionalStats;

          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 16.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Seletor de mês
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cardBorderColor),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: () => _changeMonth(-1),
                      ),
                      Text(
                        '${_getMonthName(_selectedMonth.month)} ${_selectedMonth.year}',
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed:
                            _selectedMonth.month == DateTime.now().month &&
                                _selectedMonth.year == DateTime.now().year
                            ? null
                            : () => _changeMonth(1),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Cards de resumo
                if (viewModel.isLoading)
                  const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: _ResumoCard(
                          title: 'Clientes',
                          value: stats?['totalClients']?.toString() ?? '0',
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
                          value:
                              'R\$ ${(stats?['totalRevenue'] ?? 0.0).toStringAsFixed(2)}',
                          icon: Icons.payments,
                          color: Colors.green,
                          surfaceColor: surfaceColor,
                          borderColor: cardBorderColor,
                          textColor: textColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _ResumoCard(
                          title: 'Anúncios ativos',
                          value: stats?['totalActiveAds']?.toString() ?? '0',
                          icon: Icons.campaign,
                          color: Colors.orange,
                          surfaceColor: surfaceColor,
                          borderColor: cardBorderColor,
                          textColor: textColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ResumoCard(
                          title: 'Contratos no mês',
                          value:
                              stats?['contractsThisMonth']?.toString() ?? '0',
                          icon: Icons.description,
                          color: Colors.blue,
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
                        child: viewModel.myClients.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.receipt_long_outlined,
                                      size: 48,
                                      color: textColor.withOpacity(0.3),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Nenhum contrato neste período',
                                      style: TextStyle(
                                        color: textColor.withOpacity(0.5),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                itemCount: viewModel.myClients.length,
                                separatorBuilder: (_, __) => Divider(
                                  height: 1,
                                  color: cardBorderColor.withOpacity(0.6),
                                ),
                                itemBuilder: (context, index) {
                                  final contract = viewModel.myClients[index];
                                  return ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    leading: CircleAvatar(
                                      backgroundImage:
                                          contract.clientPhoto.isNotEmpty
                                          ? NetworkImage(contract.clientPhoto)
                                          : null,
                                      backgroundColor: accentColor.withOpacity(
                                        0.15,
                                      ),
                                      child: contract.clientPhoto.isEmpty
                                          ? Icon(
                                              Icons.person,
                                              color: accentColor,
                                            )
                                          : null,
                                    ),
                                    title: Text(
                                      contract.clientName,
                                      style: TextStyle(
                                        color: textColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          contract.adTitle,
                                          style: TextStyle(
                                            color: textColor.withOpacity(0.6),
                                            fontSize: 12,
                                          ),
                                        ),
                                        Text(
                                          'Valor: R\$ ${contract.priceAgreed.toStringAsFixed(2)}',
                                          style: TextStyle(
                                            color: accentColor,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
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
