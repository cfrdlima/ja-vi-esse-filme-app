import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/state/session_notifier.dart';
import '../../../auth/presentation/state/session_state.dart';
import '../../../diagnostics/presentation/widgets/crash_reporting_switch.dart';
import '../widgets/account_section.dart';
import '../widgets/delete_account_section.dart';

/// Aba Perfil: o bloco da conta, as entradas dos streamings e da tela Sobre e o switch dos
/// relatórios de erro.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _scroll = ScrollController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // O botão de excluir fica no fim da lista, e o aviso de que a conta foi
    // excluída, no alto: sem isto, ele nasce fora da tela.
    if (Provider.of<SessionNotifier>(context).state is SessionAccountDeleted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.jumpTo(0);
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = Theme.of(context).extension<AppThemeTokens>()!.spacing;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabProfile)),
      body: ListView(
        controller: _scroll,
        children: [
          // Só o bloco da conta fica na largura de leitura; a lista ocupa a
          // tela toda, para rolar de qualquer ponto no tablet.
          Align(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.readableWidth,
              ),
              child: Padding(
                padding: EdgeInsets.all(spacing.md),
                child: const AccountSection(),
              ),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.live_tv),
            title: Text(l10n.streamingsTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go(AppRoutes.profileStreamings),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(
              l10n.profileAboutEntry,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go(AppRoutes.about),
          ),
          // Depois do "Sobre", que leva à atribuição ao TMDB e à política e
          // fica na dobra; o texto de apoio do switch é longo.
          const CrashReportingSwitch(),
          // No fim, longe do "Sair" (`destructive-nav-separation`).
          const DeleteAccountSection(),
        ],
      ),
    );
  }
}
