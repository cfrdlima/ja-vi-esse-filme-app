import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/details/provider_logo.dart';
import '../../../../core/details/watch_options.dart';
import '../../../../core/error/retry_wait.dart';
import '../../../../core/l10n/failure_message.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../core/widgets/list_rows_skeleton.dart';
import '../../../../core/widgets/retry_button.dart';
import '../../../../core/widgets/state_message.dart';
import '../../../../l10n/app_localizations.dart';
import '../state/my_streamings_notifier.dart';
import '../state/streaming_services_notifier.dart';
import '../state/streaming_services_state.dart';

/// A escolha dos serviços que a pessoa assina (override `streamings.md`).
class StreamingsScreen extends StatelessWidget {
  const StreamingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<StreamingServicesNotifier>();
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.streamingsTitle)),
      body: switch (notifier.state) {
        StreamingServicesLoading() => SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: ListRowsSkeleton(label: l10n.streamingsLoading),
        ),
        StreamingServicesError(:final failure) => StateMessage(
          message: failureMessage(l10n, failure),
          action: RetryButton.filled(
            onPressed: notifier.load,
            wait: retryWaitOf(failure),
          ),
        ),
        StreamingServicesLoaded(services: []) => StateMessage(
          message: l10n.streamingsEmpty,
          action: RetryButton.filled(onPressed: notifier.load),
        ),
        StreamingServicesLoaded(:final services) => _Services(
          services: services,
        ),
      },
    );
  }
}

class _Services extends StatelessWidget {
  const _Services({required this.services});

  final List<WatchProvider> services;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(spacing.md),
                  child: Text(
                    l10n.streamingsIntro,
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ),
              SliverList.builder(
                itemCount: services.length,
                itemBuilder: (_, index) => _ServiceTile(
                  key: ValueKey(services[index].id),
                  service: services[index],
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(spacing.md),
                  child: Text(
                    l10n.watchSource,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Sempre à vista: a lista é longa, e o voltar da barra pode não
        // parecer "salvar" a quem tem pouca prática.
        Padding(
          padding: EdgeInsets.all(spacing.md),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => unawaited(Navigator.maybePop(context)),
              child: Text(l10n.streamingsDone),
            ),
          ),
        ),
      ],
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({required this.service, super.key});

  final WatchProvider service;

  Future<void> _toggle(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context).streamingsSaveFailed;
    final saved = await context.read<MyStreamingsNotifier>().toggle(service.id);
    if (saved) return;
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final chosen = context.select(
      (MyStreamingsNotifier mine) => mine.chosen.contains(service.id),
    );
    return CheckboxListTile(
      value: chosen,
      onChanged: (_) => unawaited(_toggle(context)),
      secondary: ProviderLogo(path: service.logoPath),
      title: Text(service.name),
    );
  }
}
