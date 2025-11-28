import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:invictus/app/pages/escolha_profissional_page.dart';
import 'package:invictus/core/models/user_model.dart' as UserModel;
import 'package:invictus/core/services/chat_service.dart';
import 'package:invictus/presentation/managers/theme_manager.dart';
import 'package:invictus/presentation/viewmodels/chat_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/dietas_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/fichas_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/friends_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/leaderboard_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/location_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/marketplace_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/onboarding_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/register_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/views/conversations_screen.dart';
import 'package:invictus/presentation/views/leaderboard_screen.dart';
import 'package:invictus/presentation/views/marketplace_screen.dart';
import 'package:invictus/restart_widget.dart';
import 'package:provider/provider.dart';

class MaisPage extends StatefulWidget {
  const MaisPage({super.key});
  @override
  State<MaisPage> createState() => _MaisPageState();
}

class _MaisPageState extends State<MaisPage> {
  static const List<String> listaSexos = ['m', 'f'];
  static const List<String> listaPronomes = ['ele', 'ela', 'elu'];
  static const List<String> listaObjetivos = [
    'hypertrophy',
    'lose_weight',
    'healthy_life',
  ];
  static const List<String> diasOrdenados = [
    'SEG',
    'TER',
    'QUA',
    'QUI',
    'SEX',
    'SAB',
    'DOM',
  ];

  bool altoContraste = false;
  bool talkBack = false;
  bool gestosSimplificados = false;

  String renderSexo(String sexo) {
    switch (sexo) {
      case 'm':
        return "Masculino";
      case 'f':
        return "Feminino";
      default:
        return "Outro";
    }
  }

  String renderPronome(String pronome) {
    switch (pronome) {
      case 'ele':
        return "Ele/dele";
      case 'ela':
        return "Ela/dela";
      case 'elu':
        return "Elu/delu";
      default:
        return "Elu/delu";
    }
  }

  String renderObjetivo(String objetivo) {
    switch (objetivo) {
      case 'lose_weight':
        return "Perder peso";
      case 'healthy_life':
        return "Manter peso";
      case 'hypertrophy':
        return "Ganhar massa muscular";
      default:
        return "Perder peso";
    }
  }

  String renderDias(String dias) {
    switch (dias) {
      case 'DOM':
        return "Domingo";
      case 'SEG':
        return "Segunda-feira";
      case 'TER':
        return "Terça-feira";
      case 'QUA':
        return "Quarta-feira";
      case 'QUI':
        return "Quinta-feira";
      case 'SEX':
        return "Sexta-feira";
      case 'SAB':
        return "Sábado";
      default:
        return "Domingo";
    }
  }

  void _showEditTextField({
    required BuildContext context,
    required String label,
    required String initialValue,
    required Function(String) onSave,
    bool isNumber = false,
    String? suffix,
  }) {
    final controller = TextEditingController(text: initialValue);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            top: 20,
            left: 20,
            right: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Editar $label",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType: isNumber
                    ? const TextInputType.numberWithOptions(decimal: true)
                    : TextInputType.text,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: label,
                  suffixText: suffix,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    onSave(controller.text);
                    Navigator.pop(ctx);
                  },
                  child: const Text("Salvar"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSelectionSheet({
    required BuildContext context,
    required String title,
    required List<String> options,
    required String currentValue,
    required Function(String) onSelect,
    String Function(String)? labelBuilder,
  }) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ...options.map((option) {
              final String displayText = labelBuilder != null
                  ? labelBuilder(option)
                  : option;
              final isSelected = option == currentValue;
              return ListTile(
                title: Text(displayText),
                trailing: isSelected
                    ? Icon(Icons.check, color: Theme.of(context).primaryColor)
                    : null,
                onTap: () {
                  onSelect(option);
                  Navigator.pop(ctx);
                },
              );
            }),
            const SizedBox(height: 20),
          ],
        );
      },
    );
  }

  void _showMultiSelectionSheet({
    required BuildContext context,
    required String title,
    required List<String> currentValues,
    required Function(List<String>) onSave,
    String Function(String)? labelBuilder,
  }) {
    final List<String> selectedDays = List.from(currentValues);
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: diasOrdenados.map((day) {
                      final String displayText = labelBuilder != null
                          ? labelBuilder(day)
                          : day;
                      final isSelected = selectedDays.contains(day);
                      return CheckboxListTile(
                        title: Text(displayText),
                        value: isSelected,
                        activeColor: Theme.of(context).primaryColor,
                        onChanged: (bool? value) {
                          setModalState(() {
                            if (value == true) {
                              selectedDays.add(day);
                            } else {
                              selectedDays.remove(day);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        onSave(selectedDays);
                        Navigator.pop(ctx);
                      },
                      child: const Text("Salvar"),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showProfilePictureOptions(
    BuildContext context,
    UserViewModel userViewModel,
  ) {
    final theme = Theme.of(context);
    final isDefaultImage =
        userViewModel.user!.profilePicUrl == UserModel.DEFAULT_PROFILE_URL;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Wrap(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundColor: theme.colorScheme.primary,
                        child: CircleAvatar(
                          radius: 57,
                          backgroundImage: userViewModel.user != null
                              ? NetworkImage(userViewModel.user!.profilePicUrl)
                              : NetworkImage(UserModel.DEFAULT_PROFILE_URL),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "Foto de Perfil",
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Tirar nova foto'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await userViewModel.pickImageOnly(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Escolher da galeria'),
                onTap: () async {
                  Navigator.pop(ctx);
                  await userViewModel.pickImageOnly(ImageSource.gallery);
                },
              ),
              if (!isDefaultImage)
                ListTile(
                  leading: Icon(
                    Icons.delete_outline,
                    color: theme.colorScheme.error,
                  ),
                  title: Text(
                    'Remover foto atual',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await userViewModel.removeProfilePicture();
                  },
                ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dividerColor = theme.dividerColor.withValues(alpha: 0.3);
    UserViewModel userViewModel = context.watch<UserViewModel>();

    if (userViewModel.user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Mais opções'), centerTitle: true),

      // Rodapé com linha acima
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: dividerColor, width: 0.5)),
        ),
        child: const BottomAppBar(
          elevation: 0,
          color: Colors.transparent,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                '© 2025 Todos os direitos reservados',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          ),
        ),
      ),

      body: ListView(
        children: [
          // Header perfil
          Container(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: dividerColor)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    _showProfilePictureOptions(context, userViewModel);
                  },
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: CircleAvatar(
                          radius: 24,
                          backgroundImage: userViewModel.user != null
                              ? NetworkImage(userViewModel.user!.profilePicUrl)
                              : NetworkImage(UserModel.DEFAULT_PROFILE_URL),
                          onBackgroundImageError: (_, __) {},
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.secondary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Theme.of(context).scaffoldBackgroundColor,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.edit,
                            size: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userViewModel.user!.nome,
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: 2),
                      Text(
                        userViewModel.user!.email,
                        style: TextStyle(color: Colors.grey),
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.verified, size: 16, color: Colors.blue),
                          SizedBox(width: 4),
                          Text(
                            'Conta verificada',
                            style: TextStyle(color: Colors.blue),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Grupo: Perfil
          _SectionHeader(title: 'Perfil'),
          _NavTile(
            iconBg: Colors.grey.shade800,
            icon: Icons.badge_outlined,
            title: 'Nome',
            subtitle: userViewModel.user!.nome,
            onTap: () {
              _showEditTextField(
                context: context,
                label: "Nome",
                initialValue: userViewModel.user!.nome,
                onSave: (newValue) {
                  if (newValue.isNotEmpty) {
                    final updatedUser = userViewModel.user!.copyWith(
                      nome: newValue,
                    );
                    userViewModel.updateUserData(user: updatedUser);
                  }
                },
              );
            },
          ),
          _DividerLine(color: dividerColor),
          _NavTile(
            iconBg: Colors.grey.shade800,
            icon: Icons.email_outlined,
            title: 'Email',
            subtitle: userViewModel.user!.email,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    "Email de login não pode ser alterado por aqui.",
                  ),
                ),
              );
            },
          ),
          _DividerLine(color: dividerColor),
          _NavTile(
            iconBg: Colors.grey.shade800,
            icon: Icons.wc_outlined,
            title: 'Sexo',
            subtitle: renderSexo(userViewModel.user!.sexo!),
            onTap: () {
              _showSelectionSheet(
                context: context,
                title: "Selecione o Sexo",
                options: listaSexos,
                currentValue: userViewModel.user!.sexo ?? '',
                labelBuilder: renderSexo,
                onSelect: (newValue) {
                  final updatedUser = userViewModel.user!.copyWith(
                    sexo: newValue,
                  );
                  userViewModel.updateUserData(user: updatedUser);
                },
              );
            },
          ),
          _DividerLine(color: dividerColor),
          _NavTile(
            iconBg: Colors.grey.shade800,
            icon: Icons.record_voice_over_outlined,
            title: 'Pronomes',
            subtitle: renderPronome(userViewModel.user!.pronome!),
            onTap: () {
              _showSelectionSheet(
                context: context,
                title: "Selecione os Pronomes",
                options: listaPronomes,
                currentValue: userViewModel.user!.pronome ?? '',
                labelBuilder: renderPronome,
                onSelect: (newValue) {
                  final updatedUser = userViewModel.user!.copyWith(
                    pronome: newValue,
                  );
                  userViewModel.updateUserData(user: updatedUser);
                },
              );
            },
          ),
          _DividerLine(color: dividerColor),
          _NavTile(
            iconBg: Colors.grey.shade800,
            icon: Icons.monitor_weight,
            title: 'Peso',
            subtitle: "${userViewModel.user!.peso!} kg",
            onTap: () {
              _showEditTextField(
                context: context,
                label: "Peso",
                initialValue: userViewModel.user!.peso?.toString() ?? '',
                isNumber: true,
                suffix: "kg",
                onSave: (newValue) {
                  final double? newWeight = double.tryParse(
                    newValue.replaceAll(',', '.'),
                  );
                  if (newWeight != null) {
                    final updatedUser = userViewModel.user!.copyWith(
                      peso: newWeight,
                    );
                    userViewModel.updateUserData(user: updatedUser);
                  }
                },
              );
            },
          ),
          _DividerLine(color: dividerColor),
          _NavTile(
            iconBg: Colors.grey.shade800,
            icon: Icons.design_services,
            title: 'Altura',
            subtitle: "${userViewModel.user!.altura!} cm",
            onTap: () {
              _showEditTextField(
                context: context,
                label: "Altura",
                initialValue: userViewModel.user!.altura?.toString() ?? '',
                isNumber: true,
                suffix: "cm",
                onSave: (newValue) {
                  final int? newHeight = int.tryParse(newValue);
                  if (newHeight != null) {
                    final updatedUser = userViewModel.user!.copyWith(
                      altura: newHeight,
                    );
                    userViewModel.updateUserData(user: updatedUser);
                  }
                },
              );
            },
          ),
          _DividerLine(color: dividerColor),
          _NavTile(
            iconBg: Colors.grey.shade800,
            icon: Icons.assignment,
            title: 'Objetivo',
            subtitle: renderObjetivo(userViewModel.user!.objetivo!),
            onTap: () {
              _showSelectionSheet(
                context: context,
                title: "Qual seu objetivo principal?",
                options: listaObjetivos,
                currentValue: userViewModel.user!.objetivo ?? '',
                labelBuilder: renderObjetivo,
                onSelect: (newValue) {
                  final updatedUser = userViewModel.user!.copyWith(
                    objetivo: newValue,
                  );
                  userViewModel.updateUserData(user: updatedUser);
                },
              );
            },
          ),
          _DividerLine(color: dividerColor),
          _NavTile(
            iconBg: Colors.grey.shade800,
            icon: Icons.calendar_month,
            title: 'Dias de Atividade',
            subtitle: "Quais seus dias para treinar?",
            onTap: () {
              _showMultiSelectionSheet(
                context: context,
                title: "Dias de Atividade",
                currentValues:
                    userViewModel.user!.diasAtividade?.toList() ?? [],
                labelBuilder: renderDias,
                onSave: (List<String> diasSelecionados) {
                  final Set<String> novosDiasSet = diasSelecionados.toSet();
                  final updatedUser = userViewModel.user!.copyWith(
                    diasAtividade: novosDiasSet,
                  );
                  userViewModel.updateUserData(user: updatedUser);
                },
              );
            },
          ),
          _DividerLine(color: dividerColor),
          _NavTile(
            iconBg: Colors.grey.shade800,
            icon: Icons.work,
            title: 'Seja um profissional',
            subtitle: 'Desbloqueie funções para profissionais',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const EscolhaProfissionalPage(),
                ),
              );
            },
          ),

          // Grupo: Social
          _SectionHeader(title: 'Social'),
          Builder(
            builder: (context) {
              final userId = userViewModel.user?.uid;
              if (userId == null) {
                return _NavTile(
                  iconBg: Colors.grey.shade800,
                  icon: Icons.chat,
                  title: 'Conversas',
                  subtitle: 'Chat com profissionais e amigos',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ConversationsScreen(),
                      ),
                    );
                  },
                );
              }

              return StreamBuilder<int>(
                stream: ChatService().getTotalUnreadCountStream(userId),
                builder: (context, snapshot) {
                  final unreadCount = snapshot.data ?? 0;
                  return _NavTileWithBadge(
                    iconBg: Colors.grey.shade800,
                    icon: Icons.chat,
                    title: 'Conversas',
                    subtitle: 'Chat com profissionais e amigos',
                    badgeCount: unreadCount,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ConversationsScreen(),
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
          _DividerLine(color: dividerColor),
          _NavTile(
            iconBg: Colors.grey.shade800,
            icon: Icons.leaderboard,
            title: 'Leaderboard',
            subtitle: 'Ranking entre amigos',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const LeaderboardScreen()),
              );
            },
          ),
          _DividerLine(color: dividerColor),
          _NavTile(
            iconBg: Colors.grey.shade800,
            icon: Icons.storefront,
            title: 'Marketplace',
            subtitle: 'Encontre o profissional ideal',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MarketplaceScreen()),
              );
            },
          ),

          // Grupo: Preferências
          _SectionHeader(title: 'Preferências'),
          Consumer<ThemeManager>(
            builder: (context, manager, _) {
              String textoModo = manager.themeSelected();
              if (manager.themeMode == ThemeMode.system) {
                final brightness = MediaQuery.of(context).platformBrightness;
                final tipoSistema = brightness == Brightness.dark
                    ? "Escuro"
                    : "Claro";
                textoModo = "Sistema ($tipoSistema)";
              }
              String textoFinal = textoModo;
              if (manager.isHighContrast) {
                textoFinal += " - Alto Contraste";
              }
              return ListTile(
                leading: _IconBadge(
                  icon: Icons.color_lens_outlined,
                  bg: manager.isHighContrast
                      ? Colors.black
                      : Colors.indigo.shade800,
                ),
                title: const Text(
                  'Tema',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: Text(
                  textoFinal,
                  style: const TextStyle(color: Colors.grey),
                ),
                onTap: () {
                  manager.toggleTheme();
                },
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
              );
            },
          ),
          _DividerLine(color: dividerColor),
          _NavTile(
            iconBg: Colors.orange.shade800,
            icon: Icons.language_outlined,
            title: 'Idioma',
            subtitle: 'Português (BR)',
            onTap: () {},
          ),
          _DividerLine(color: dividerColor),
          _NavTile(
            iconBg: Colors.teal.shade800,
            icon: Icons.access_time_outlined,
            title: 'Fuso horário',
            subtitle: '(GMT -3:00) Brasília',
            onTap: () {},
          ),

          // Grupo: Acessibilidade
          _SectionHeader(title: 'Acessibilidade'),
          Consumer<ThemeManager>(
            builder: (context, manager, _) {
              return _SwitchTile(
                iconBg: Colors.blueGrey.shade800,
                icon: Icons.contrast_outlined,
                title: 'Alto contraste',
                value: manager.isHighContrast,
                onChanged: (v) => setState(() => manager.toggleContrast()),
              );
            },
          ),
          _DividerLine(color: dividerColor),
          _DividerLine(color: dividerColor),
          // Grupo: Conta
          _SectionHeader(title: 'Conta'),
          _NavTile(
            iconBg: Colors.grey.shade800,
            icon: Icons.privacy_tip_outlined,
            title: 'Privacidade',
            onTap: () {},
          ),
          _DividerLine(color: dividerColor),
          _NavTile(
            iconBg: Colors.grey.shade800,
            icon: Icons.help_outline,
            title: 'Ajuda e suporte',
            onTap: () {},
          ),
          _DividerLine(color: dividerColor),
          _NavTile(
            iconBg: Colors.transparent,
            iconColor: Colors.red,
            icon: Icons.logout,
            title: 'Sair da conta',
            titleColor: Colors.red,
            onTap: () async {
              Provider.of<DietasViewModel>(context, listen: false).clearData();
              Provider.of<FichasViewModel>(context, listen: false).clearData();
              Provider.of<FriendsViewModel>(context, listen: false).clearData();
              Provider.of<LeaderboardViewModel>(
                context,
                listen: false,
              ).clearData();
              Provider.of<LocationViewModel>(
                context,
                listen: false,
              ).clearData();
              Provider.of<MarketplaceViewModel>(
                context,
                listen: false,
              ).clearData();
              Provider.of<OnboardingViewModel>(
                context,
                listen: false,
              ).clearData();
              Provider.of<RegisterViewModel>(
                context,
                listen: false,
              ).clearData();
              await userViewModel.signOut();
              if(context.mounted){
                RestartWidget.restartApp(context);
              }
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});
  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w600, color: textColor),
      ),
    );
  }
}

class _DividerLine extends StatelessWidget {
  final Color color;
  const _DividerLine({required this.color});
  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, thickness: 0.6, color: color);
  }
}

class _IconBadge extends StatelessWidget {
  final IconData icon;
  final Color bg;
  final Color color;
  const _IconBadge({
    required this.icon,
    required this.bg,
    this.color = Colors.white,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final Color? titleColor;
  final VoidCallback? onTap;

  const _NavTile({
    required this.icon,
    required this.iconBg,
    this.iconColor,
    required this.title,
    this.subtitle,
    this.titleColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: _IconBadge(
        icon: icon,
        bg: iconBg,
        color: iconColor ?? Colors.white,
      ),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w500, color: titleColor),
      ),
      subtitle: subtitle != null
          ? Text(subtitle!, style: const TextStyle(color: Colors.grey))
          : null,
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}

class _NavTileWithBadge extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final int badgeCount;
  final VoidCallback? onTap;

  const _NavTileWithBadge({
    required this.icon,
    required this.iconBg,
    this.iconColor,
    required this.title,
    this.subtitle,
    this.badgeCount = 0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final badgeColor = isDark
        ? const Color(0xFFCCFF00)
        : const Color(0xFF0B9FCB);
    final badgeTextColor = Colors.black;

    return ListTile(
      leading: Stack(
        clipBehavior: Clip.none,
        children: [
          _IconBadge(icon: icon, bg: iconBg, color: iconColor ?? Colors.white),
          if (badgeCount > 0)
            Positioned(
              right: -6,
              top: -4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                constraints: const BoxConstraints(minWidth: 18),
                child: Text(
                  badgeCount > 99 ? '99+' : badgeCount.toString(),
                  style: TextStyle(
                    color: badgeTextColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: subtitle != null
          ? Text(subtitle!, style: const TextStyle(color: Colors.grey))
          : null,
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: _IconBadge(icon: icon, bg: iconBg),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: Switch.adaptive(
        value: value,
        onChanged: onChanged,
        thumbColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) {
            return const Color(0xFF1F2937);
          }
          return null;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) {
            return const Color(0xFF9CA3AF);
          }
          return null;
        }),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}
