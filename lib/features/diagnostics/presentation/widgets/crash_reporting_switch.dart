import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../core/widgets/retry_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/crash_reporting_consent_notifier.dart';
import '../state/crash_reporting_consent_state.dart';

/// O switch "Enviar relatórios de erro" do Perfil (override `perfil.md`,
/// decisão 022). Funciona com ou sem conta.
class CrashReportingSwitch extends StatelessWidget {
  const CrashReportingSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<CrashReportingConsentNotifier>();
    final state = notifier.state;
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          title: Text(l10n.crashReportsTitle),
          subtitle: Text(l10n.crashReportsDescription),
          isThreeLine: true,
          value: state.enabled,
          onChanged: switch (state) {
            ConsentSaving() => null,
            _ => (enabled) => unawaited(
              enabled ? notifier.enable() : notifier.disable(),
            ),
          },
        ),
        if (state is ConsentSaveFailed)
          _SaveFailedMessage(onRetry: () => unawaited(notifier.retry())),
      ],
    );
  }
}

class _SaveFailedMessage extends StatelessWidget {
  const _SaveFailedMessage({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              AppLocalizations.of(context).crashReportsSaveFailed,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
          RetryButton.text(onPressed: onRetry),
        ],
      ),
    );
  }
}
