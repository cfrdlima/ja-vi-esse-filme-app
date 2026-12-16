import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/series_genre.dart';

String seriesGenreLabel(AppLocalizations l10n, SeriesGenre genre) =>
    switch (genre) {
      SeriesGenre.actionAdventure => l10n.genreActionAdventure,
      SeriesGenre.animation => l10n.genreAnimation,
      SeriesGenre.comedy => l10n.genreComedy,
      SeriesGenre.crime => l10n.genreCrime,
      SeriesGenre.documentary => l10n.genreDocumentary,
      SeriesGenre.drama => l10n.genreDrama,
      SeriesGenre.family => l10n.genreFamily,
      SeriesGenre.western => l10n.genreWestern,
      SeriesGenre.sciFiFantasy => l10n.genreSciFiFantasy,
      SeriesGenre.warPolitics => l10n.genreWarPolitics,
      SeriesGenre.kids => l10n.genreKids,
      SeriesGenre.mystery => l10n.genreMystery,
      SeriesGenre.news => l10n.genreNews,
      SeriesGenre.soap => l10n.genreSoap,
      SeriesGenre.talk => l10n.genreTalk,
      SeriesGenre.reality => l10n.genreReality,
    };
