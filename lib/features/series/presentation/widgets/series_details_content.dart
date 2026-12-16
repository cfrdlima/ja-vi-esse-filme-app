import 'package:flutter/material.dart';

import '../../../../core/details/cast_member.dart';
import '../../../../core/details/details_content.dart';
import '../../../../core/details/recommended_card.dart';
import '../../../../core/media/media_kind.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../shelf/domain/entities/title_copy.dart';
import '../../../shelf/presentation/widgets/shelf_marks_section.dart';
import '../../domain/entities/season.dart';
import '../../domain/entities/series.dart';
import '../../domain/entities/series_details.dart';
import 'seasons_section.dart';
import 'series_poster.dart';
import 'series_poster_hero.dart';

/// Sucesso dos detalhes da série, com as marcas da Estante (override `detalhes.md`, seção "Série").
class SeriesDetailsContent extends StatelessWidget {
  const SeriesDetailsContent({
    required this.details,
    required this.onRecommendedTap,
    required this.onCastTap,
    required this.onSeasonTap,
    this.posterKey,
    super.key,
  });

  final SeriesDetails details;
  final ValueChanged<Series> onRecommendedTap;
  final ValueChanged<CastMember> onCastTap;
  final ValueChanged<SeasonSummary> onSeasonTap;

  /// Ver `DetailsScaffold`: é a mesma chave do skeleton.
  final Key? posterKey;

  String? _whatIsNext(AppLocalizations l10n) {
    final today = DateUtils.dateOnly(DateTime.now());
    // O TMDB pode demorar a trocar o episódio que já foi ao ar.
    if (details.nextEpisode case final next?
        when !next.airDate.isBefore(today)) {
      if (next.season == SeasonSummary.specialsNumber) {
        return l10n.seriesNextSpecial(next.airDate);
      }
      return l10n.seriesNextEpisode(next.airDate, next.season, next.number);
    }
    return switch (details.status) {
      SeriesStatus.returning => l10n.seriesNextUnknown,
      SeriesStatus.ended => l10n.seriesEnded,
      SeriesStatus.canceled => l10n.seriesCanceled,
      null => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = details.title.isEmpty ? l10n.seriesUntitled : details.title;
    return DetailsContent(
      details: details,
      title: title,
      onCastTap: onCastTap,
      poster: SeriesPosterHero(
        key: posterKey,
        seriesId: details.id,
        child: SeriesPoster.labeled(
          posterPath: details.posterPath,
          label: l10n.detailsPosterOf(title),
        ),
      ),
      facts: [
        if (details.firstAirDate case final date?) l10n.releaseDate(date),
        if (details.seasonCount case final count?) l10n.seasonCount(count),
        ?_whatIsNext(l10n),
      ],
      marks: TitleCopy.canCopy(titleId: details.id, title: details.title)
          ? ShelfMarksSection(
              kind: MediaKind.series,
              titleId: details.id,
              title: details.title,
              posterPath: details.posterPath,
            )
          : null,
      parts: details.seasons.isEmpty
          ? null
          : SeasonsSection(seasons: details.seasons, onSeasonTap: onSeasonTap),
      recommended: [
        for (final series in details.recommended)
          RecommendedCard(
            key: ValueKey(series.id),
            title: series.name.isEmpty ? l10n.seriesUntitled : series.name,
            poster: SeriesPoster(series: series),
            onTap: () => onRecommendedTap(series),
          ),
      ],
    );
  }
}
