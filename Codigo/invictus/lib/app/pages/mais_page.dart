import 'package:flutter/material.dart';
import 'package:invictus/app/pages/escolha_profissional_page.dart';
import 'package:invictus/presentation/managers/theme_manager.dart';
import 'package:invictus/presentation/viewmodels/friends_viewmodel.dart';
import 'package:invictus/presentation/viewmodels/user_viewmodel.dart';
import 'package:invictus/presentation/views/friends_screen.dart';
import 'package:invictus/presentation/views/leaderboard_screen.dart';
import 'package:provider/provider.dart';

class MaisPage extends StatefulWidget {
  const MaisPage({super.key});
  @override
  State<MaisPage> createState() => _MaisPageState();
}

class _MaisPageState extends State<MaisPage> {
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dividerColor = theme.dividerColor.withValues(alpha: 0.3);
    UserViewModel userViewModel = context.watch<UserViewModel>();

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
                CircleAvatar(
                  radius: 20,
                  backgroundImage: NetworkImage(
                    userViewModel.user!.profilePicUrl!,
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
                TextButton(
                  onPressed: () {},
                  child: const Text('Editar perfil'),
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
            onTap: () {},
          ),
          _DividerLine(color: dividerColor),
          _NavTile(
            iconBg: Colors.grey.shade800,
            icon: Icons.email_outlined,
            title: 'Email',
            subtitle: userViewModel.user!.email,
            onTap: () {},
          ),
          _DividerLine(color: dividerColor),
          _NavTile(
            iconBg: Colors.grey.shade800,
            icon: Icons.wc_outlined,
            title: 'Sexo',
            subtitle: renderSexo(userViewModel.user!.sexo!),
            onTap: () {},
          ),
          _DividerLine(color: dividerColor),
          _NavTile(
            iconBg: Colors.grey.shade800,
            icon: Icons.record_voice_over_outlined,
            title: 'Pronomes',
            subtitle: renderPronome(userViewModel.user!.pronome!),
            onTap: () {},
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
          Consumer<FriendsViewModel>(
            builder: (context, friendsViewModel, child) {
              final pendingCount = friendsViewModel.pendingRequests.length;
              return _NavTileWithBadge(
                iconBg: Colors.grey.shade800,
                icon: Icons.people,
                title: 'Amigos',
                subtitle: 'Lista de amigos',
                badgeCount: pendingCount,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const FriendsScreen()),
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

          // Grupo: Preferências
          _SectionHeader(title: 'Preferências'),
          Consumer<ThemeManager>(
            builder: (context, manager, _) {
              final temaAtual = manager.themeSelected();
              return ListTile(
                leading: _IconBadge(
                  icon: Icons.color_lens_outlined,
                  bg: Colors.indigo.shade800,
                ),
                title: const Text(
                  'Tema',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: Text(
                  temaAtual,
                  style: const TextStyle(color: Colors.grey),
                ),
                onTap: () {
                  manager.toggleTheme(); // alterna o tema ao tocar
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
          _SwitchTile(
            iconBg: Colors.blueGrey.shade800,
            icon: Icons.contrast_outlined,
            title: 'Alto contraste',
            value: altoContraste,
            onChanged: (v) => setState(() => altoContraste = v),
          ),
          _DividerLine(color: dividerColor),
          _DividerLine(color: dividerColor),
          _NavTile(
            iconBg: Colors.blueGrey.shade800,
            icon: Icons.format_size_outlined,
            title: 'Tamanho da fonte',
            subtitle: 'Médio',
            onTap: () {},
          ),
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
              await userViewModel.signOut();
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
