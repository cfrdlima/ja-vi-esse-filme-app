import 'package:flutter/material.dart';

import '../../../../core/details/person_photo.dart';
import '../../../../core/media/media_kind.dart';
import '../../../../core/network/tmdb_image_url.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_theme_tokens.dart';
import '../../../../core/widgets/expandable_text.dart';
import '../../../../core/widgets/media_kind_selector.dart';
import '../../../../core/widgets/poster_grid.dart';
import '../../../../core/widgets/section_title.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../movies/domain/entities/movie.dart';
import '../../../movies/presentation/widgets/movie_poster.dart';
import '../../../series/domain/entities/series.dart';
import '../../../series/presentation/widgets/series_poster.dart';
import '../../domain/entities/person.dart';

/// Sucesso da página da pessoa: foto, biografia e os títulos em que atuou
/// (override `pessoa.md`).
class PersonContent extends StatefulWidget {
  const PersonContent({
    required this.person,
    required this.onMovieTap,
    required this.onSeriesTap,
    super.key,
  });

  final Person person;
  final ValueChanged<Movie> onMovieTap;
  final ValueChanged<Series> onSeriesTap;

  @override
  State<PersonContent> createState() => _PersonContentState();
}

class _PersonContentState extends State<PersonContent> {
  late var _kind = widget.person.movies.isEmpty
      ? MediaKind.series
      : MediaKind.movies;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final person = widget.person;
    final posters = switch (_kind) {
      MediaKind.movies => [
        for (final movie in person.movies)
          MoviePoster(
            key: ValueKey(movie.id),
            movie: movie,
            onTap: () => widget.onMovieTap(movie),
          ),
      ],
      MediaKind.series => [
        for (final series in person.series)
          SeriesPoster(
            key: ValueKey(series.id),
            series: series,
            onTap: () => widget.onSeriesTap(series),
          ),
      ],
    };
    return PosterGridWidthGuard(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _About(person: person)),
          SliverToBoxAdapter(
            child: _TitlesHeader(
              person: person,
              selected: _kind,
              onSelected: (kind) => setState(() => _kind = kind),
            ),
          ),
          SliverPadding(
            padding: PosterGrid.padding(tokens),
            sliver: SliverGrid.builder(
              // Um filme e uma série podem ter o mesmo id.
              key: ValueKey(_kind),
              gridDelegate: PosterGrid.delegate(tokens),
              itemCount: posters.length,
              itemBuilder: (_, index) => posters[index],
            ),
          ),
        ],
      ),
    );
  }
}

/// Foto, nome e biografia.
class _About extends StatelessWidget {
  const _About({required this.person});

  final Person person;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    final name = person.name.isEmpty ? l10n.personUnnamed : person.name;
    return Padding(
      padding: EdgeInsets.fromLTRB(spacing.md, spacing.md, spacing.md, 0),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.readableWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: AppSizes.detailsPosterWidth,
                    child: Semantics(
                      label: l10n.personPhotoOf(name),
                      image: true,
                      excludeSemantics: true,
                      child: PersonPhoto(
                        url: switch (person.photoPath) {
                          final path? => TmdbImageUrl.largeProfile(path),
                          null => null,
                        },
                        width: AppSizes.detailsPosterWidth,
                      ),
                    ),
                  ),
                  SizedBox(width: spacing.md),
                  Expanded(
                    child: Text(name, style: theme.textTheme.headlineSmall),
                  ),
                ],
              ),
              if (person.biography.isNotEmpty) ...[
                SizedBox(height: spacing.lg),
                SectionTitle(text: l10n.personBiographyTitle),
                SizedBox(height: spacing.sm),
                ExpandableText(text: person.biography),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// O que fica acima da grade: o seletor, quando há dos dois tipos; o nome do
/// tipo, quando há um só; ou o aviso de que não há nenhum.
class _TitlesHeader extends StatelessWidget {
  const _TitlesHeader({
    required this.person,
    required this.selected,
    required this.onSelected,
  });

  final Person person;
  final MediaKind selected;
  final ValueChanged<MediaKind> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppThemeTokens>()!.spacing;
    final l10n = AppLocalizations.of(context);
    final hasMovies = person.movies.isNotEmpty;
    final hasSeries = person.series.isNotEmpty;
    if (hasMovies && hasSeries) {
      return Padding(
        padding: EdgeInsets.only(top: spacing.md),
        child: MediaKindSelector(selected: selected, onSelected: onSelected),
      );
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(spacing.md, spacing.lg, spacing.md, 0),
      child: hasMovies || hasSeries
          ? SectionTitle(
              text: hasMovies ? l10n.mediaKindMovies : l10n.mediaKindSeries,
            )
          : Text(
              l10n.personNoTitles,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
    );
  }
}
