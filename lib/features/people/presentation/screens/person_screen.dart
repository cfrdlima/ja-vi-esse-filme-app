import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/details/details_scaffold.dart';
import '../../../../core/details/details_skeleton.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../movies/domain/entities/movie.dart';
import '../../../series/domain/entities/series.dart';
import '../../domain/entities/person.dart';
import '../state/person_notifier.dart';
import '../widgets/person_content.dart';

/// Página de uma pessoa do elenco, numa rota dentro da aba que a abriu
/// (override `pessoa.md`).
class PersonScreen extends StatelessWidget {
  const PersonScreen({
    required this.onMovieTap,
    required this.onSeriesTap,
    super.key,
  });

  final ValueChanged<Movie> onMovieTap;
  final ValueChanged<Series> onSeriesTap;

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<PersonNotifier>();
    final l10n = AppLocalizations.of(context);
    return DetailsScaffold<Person>(
      state: notifier.state,
      titleOf: (person) => person.name,
      untitledLabel: l10n.personUnnamed,
      notFoundMessage: l10n.personNotFound,
      onRetry: notifier.load,
      skeletonBuilder: (_) => DetailsSkeleton(label: l10n.personLoading),
      contentBuilder: (person, _) => PersonContent(
        person: person,
        onMovieTap: onMovieTap,
        onSeriesTap: onSeriesTap,
      ),
    );
  }
}
