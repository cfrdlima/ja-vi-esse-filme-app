import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../explore/explore_notifier.dart';
import '../explore/title_filter.dart';
import 'retry_button.dart';
import 'state_message.dart';

/// O vazio da grade de um gênero. Com filtro, pedir de novo daria o mesmo
/// vazio: a saída é limpar os filtros.
class ExploreEmptyView extends StatelessWidget {
  const ExploreEmptyView({
    required this.notifier,
    required this.message,
    required this.filteredMessage,
    super.key,
  });

  final ExploreNotifier<Object> notifier;
  final String message;
  final String filteredMessage;

  @override
  Widget build(BuildContext context) => notifier.filter.isEmpty
      ? StateMessage(
          message: message,
          action: RetryButton.filled(onPressed: notifier.load),
        )
      : StateMessage(
          message: filteredMessage,
          action: FilledButton(
            onPressed: () => notifier.applyFilter(const TitleFilter()),
            child: Text(AppLocalizations.of(context).filterClear),
          ),
        );
}
