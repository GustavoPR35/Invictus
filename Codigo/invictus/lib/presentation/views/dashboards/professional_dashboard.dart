import 'package:flutter/material.dart';
import 'package:invictus/core/models/service_contract_model.dart';
import 'package:invictus/core/models/user_model.dart' as UserModel;
import 'package:invictus/presentation/viewmodels/marketplace_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/widgets/week_calendar.dart';
import 'package:provider/provider.dart';
import 'package:invictus/presentation/views/clientes_screen.dart';
import 'package:invictus/presentation/views/planos_screen.dart';
import 'package:invictus/presentation/views/relatorios_screen.dart';
import 'package:invictus/presentation/views/criar_anuncio_screen.dart';
import 'package:invictus/presentation/views/chat_screen.dart';

class ProfessionalDashboard extends StatefulWidget {
  const ProfessionalDashboard({super.key});

  @override
  State<ProfessionalDashboard> createState() => _ProfessionalDashboardState();
}

class _ProfessionalDashboardState extends State<ProfessionalDashboard> {
  @override
  Widget build(BuildContext context) {
    final userViewModel = context.watch<UserViewModel>();

    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(
            height: 350,
            child: Stack(
              children: [
                const _GradientHeader(),
                Positioned(
                  top: 175,
                  left: 0,
                  right: 0,
                  child: _ActionsSection(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20.0),
          _ChatsAtivosSection(),
          const SizedBox(height: 32.0),
        ],
      ),
    );
  }
}

class _GradientHeader extends StatelessWidget {
  const _GradientHeader();

  @override
  Widget build(BuildContext context) {
    final gradientTop = Theme.of(context).colorScheme.surfaceBright;
    final gradientBottom = Theme.of(context).colorScheme.surfaceDim;
    final greetingsFontColor = Theme.of(context).colorScheme.onSurface;
    final userViewModel = context.watch<UserViewModel>();
    final String role = _getRoleString(userViewModel);

    return Container(
      // Gradient Header
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [gradientTop, gradientBottom],
        ),
      ),
      child: Container(
        padding: const EdgeInsets.only(
          top: 8.0,
          bottom: 8.0,
          left: 32.0,
          right: 32.0,
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16.0),
        width: double.infinity,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    userViewModel.user?.nome ?? 'Usuário',
                    style: TextStyle(
                      fontSize: 35.0,
                      color: greetingsFontColor,
                      letterSpacing: 2.0,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    role,
                    style: TextStyle(fontSize: 14.0, color: greetingsFontColor),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            CircleAvatar(
              radius: 35,
              backgroundImage: NetworkImage(
                userViewModel.user?.profilePicUrl ??
                    UserModel.DEFAULT_PROFILE_URL,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _getRoleString(UserViewModel userViewModel) {
  final user = userViewModel.user!;

  if (user.isProfessional) {
    if (user.isPersonalTrainer && user.isNutritionist) {
      return 'Personal Trainer | Nutricionista';
    } else if (user.isPersonalTrainer) {
      return 'Personal Trainer';
    } else if (user.isNutritionist) {
      return 'Nutricionista';
    }
  }
  return 'Usuário';
}

class _ActionsSection extends StatelessWidget {
  const _ActionsSection();

  @override
  Widget build(BuildContext context) {
    final backgroundColor = Theme.of(
      context,
    ).colorScheme.surfaceContainerHighest;
    final borderColor = Theme.of(context).colorScheme.surfaceContainerLowest;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16.0),
      child: Container(
        margin: const EdgeInsets.only(left: 32.0, right: 32.0),
        decoration: BoxDecoration(
          color: backgroundColor,
          border: Border.all(color: borderColor),
          borderRadius: BorderRadius.circular(16.0),
        ),
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 4.0,
            children: [
              _ActionsSectionItem(
                action: 'Clientes',
                icon: Icons.group,
                itemColor: const Color(0xFFFF9973),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ClientesPage()),
                  );
                },
              ),
              _ActionsSectionItem(
                action: 'Meus\nanuncios',
                icon: Icons.assignment,
                itemColor: const Color(0xFFFFBA10),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PlanosPage()),
                  );
                },
              ),
              _ActionsSectionItem(
                action: 'Relatórios',
                icon: Icons.bar_chart,
                itemColor: const Color(0xFF8CBB87),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RelatoriosPage()),
                  );
                },
              ),
              _ActionsSectionItem(
                action: 'Criar\nanúncio',
                icon: Icons.add,
                itemColor: const Color(0xFF87BBA2),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CriarAnuncioPage()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionsSectionItem extends StatelessWidget {
  const _ActionsSectionItem({
    required this.action,
    required this.icon,
    required this.itemColor,
    required this.onTap,
  });

  final String action;
  final IconData icon;
  final Color itemColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      mouseCursor: SystemMouseCursors.click,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.0),
        child: Stack(
          children: [
            Container(
              width: 90,
              height: 120,
              color: itemColor.withValues(alpha: 0.3),
            ),
            Positioned(
              top: 20,
              left: 0,
              bottom: 0,
              right: 0,
              child: Column(
                children: [
                  Icon(icon, color: itemColor, size: 32.0),
                  const SizedBox(height: 8.0),
                  Text(
                    textAlign: TextAlign.center,
                    action,
                    style: TextStyle(
                      fontSize: 14.0,
                      color: itemColor,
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

class _ConsultasCalendar extends StatefulWidget {
  const _ConsultasCalendar();

  @override
  State<_ConsultasCalendar> createState() => _ConsultasCalendarState();
}

class _ConsultasCalendarState extends State<_ConsultasCalendar> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          margin: EdgeInsets.only(left: 32.0, right: 32.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                textAlign: TextAlign.left,
                "Próximas consultas",
                style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
              ),
              InkWell(
                mouseCursor: SystemMouseCursors.click,
                onTap: () {
                  // Handle "See more" tap
                },
                child: Text(
                  "Ver mais",
                  style: TextStyle(
                    fontSize: 14.0,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16.0),
        WeekCalendar(
          onDaySelected: (DateTime selectedDate) {
            // Handle day selection
          },
        ),
      ],
    );
  }
}

class _ChatsAtivosSection extends StatefulWidget {
  const _ChatsAtivosSection();

  @override
  State<_ChatsAtivosSection> createState() => _ChatsAtivosSectionState();
}

class _ChatsAtivosSectionState extends State<_ChatsAtivosSection> {
  bool _hasError = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadClients();
    });
  }

  Future<void> _loadClients() async {
    final userViewModel = context.read<UserViewModel>();
    final marketplaceViewModel = context.read<MarketplaceViewModel>();
    final userId = userViewModel.user?.uid;

    print('ProfessionalDashboard: Carregando clientes para userId: $userId');

    if (userId != null) {
      try {
        await marketplaceViewModel.loadMyClients(userId);
        print(
          'ProfessionalDashboard: ${marketplaceViewModel.myClients.length} clientes carregados',
        );
        if (mounted) {
          setState(() {
            _hasError = false;
            _errorMessage = null;
          });
        }
      } catch (e) {
        print('ProfessionalDashboard: Erro ao carregar clientes: $e');
        if (mounted) {
          setState(() {
            _hasError = true;
            _errorMessage = e.toString();
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final fontColor = Theme.of(context).colorScheme.tertiaryFixed;
    final userViewModel = context.watch<UserViewModel>();
    final marketplaceViewModel = context.watch<MarketplaceViewModel>();
    final currentUserId = userViewModel.user?.uid;

    if (currentUserId == null) {
      return const SizedBox.shrink();
    }

    final clients = marketplaceViewModel.myClients;
    final hasClients = clients.isNotEmpty;
    final isLoading = marketplaceViewModel.isLoading;

    return Container(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            margin: EdgeInsets.only(left: 32.0, right: 32.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  textAlign: TextAlign.left,
                  "Chats com clientes",
                  style: TextStyle(
                    fontSize: 20.0,
                    fontWeight: FontWeight.bold,
                    color: fontColor,
                  ),
                ),
                Row(
                  children: [
                    InkWell(
                      onTap: _loadClients,
                      child: Icon(
                        Icons.refresh,
                        size: 20,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    InkWell(
                      onTap: hasClients
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ClientesPage(),
                                ),
                              );
                            }
                          : null,
                      child: Text(
                        "${clients.length} ${clients.length == 1 ? 'cliente' : 'clientes'}",
                        style: TextStyle(
                          fontSize: 14.0,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8.0),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(32.0),
              child: CircularProgressIndicator(),
            )
          else if (_hasError)
            _ErrorPlaceholder(message: _errorMessage, onRetry: _loadClients)
          else if (!hasClients)
            _EmptyClientsPlaceholder()
          else
            ...clients
                .take(5) // Limita a 5 clientes no dashboard
                .map(
                  (contract) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: _ClientChatItem(
                      contract: contract,
                      currentUserId: currentUserId,
                    ),
                  ),
                )
                .toList(),
        ],
      ),
    );
  }
}

class _ErrorPlaceholder extends StatelessWidget {
  final String? message;
  final VoidCallback onRetry;

  const _ErrorPlaceholder({this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    final errorColor = Theme.of(context).colorScheme.error;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 32.0),
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: errorColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: errorColor.withOpacity(0.6),
          ),
          const SizedBox(height: 12),
          Text(
            'Erro ao carregar clientes',
            style: TextStyle(
              color: textColor.withOpacity(0.6),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 4),
            Text(
              message!,
              style: TextStyle(color: textColor.withOpacity(0.4), fontSize: 12),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }
}

class _EmptyClientsPlaceholder extends StatelessWidget {
  const _EmptyClientsPlaceholder();

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 32.0),
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.people_outline,
            size: 48,
            color: textColor.withOpacity(0.4),
          ),
          const SizedBox(height: 12),
          Text(
            'Nenhum cliente ainda',
            style: TextStyle(
              color: textColor.withOpacity(0.6),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Quando alguém contratar seus serviços,\naparecerá aqui para você conversar',
            style: TextStyle(color: textColor.withOpacity(0.4), fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ClientChatItem extends StatelessWidget {
  final ServiceContractModel contract;
  final String currentUserId;

  const _ClientChatItem({required this.contract, required this.currentUserId});

  String _getSpecialtyLabel(String specialty) {
    switch (specialty) {
      case 'personal':
        return 'Personal';
      case 'nutritionist':
        return 'Nutrição';
      case 'both':
        return 'Personal + Nutrição';
      default:
        return specialty;
    }
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = Theme.of(
      context,
    ).colorScheme.surfaceContainerHighest;
    final borderColor = Theme.of(context).colorScheme.surfaceContainerLowest;
    final accentColor = Theme.of(context).colorScheme.primary;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16.0),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(left: 32.0, right: 32.0),
        decoration: BoxDecoration(
          color: backgroundColor,
          border: Border.all(color: borderColor),
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16.0),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(
                    currentUserId: currentUserId,
                    friendId: contract.clientId,
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundImage: contract.clientPhoto.isNotEmpty
                        ? NetworkImage(contract.clientPhoto)
                        : NetworkImage(UserModel.DEFAULT_PROFILE_URL),
                  ),
                  const SizedBox(width: 16.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          contract.clientName,
                          style: const TextStyle(
                            fontSize: 16.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4.0),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: accentColor.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _getSpecialtyLabel(contract.specialty),
                                style: TextStyle(
                                  fontSize: 11.0,
                                  color: accentColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Icon(Icons.chat_bubble_outline, color: accentColor, size: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
