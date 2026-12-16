import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/movie_genre.dart';

String movieGenreLabel(AppLocalizations l10n, MovieGenre genre) =>
    switch (genre) {
      MovieGenre.action => l10n.genreAction,
      MovieGenre.animation => l10n.genreAnimation,
      MovieGenre.adventure => l10n.genreAdventure,
      MovieGenre.comedy => l10n.genreComedy,
      MovieGenre.crime => l10n.genreCrime,
      MovieGenre.documentary => l10n.genreDocumentary,
      MovieGenre.drama => l10n.genreDrama,
      MovieGenre.family => l10n.genreFamily,
      MovieGenre.fantasy => l10n.genreFantasy,
      MovieGenre.western => l10n.genreWestern,
      MovieGenre.scienceFiction => l10n.genreScienceFiction,
      MovieGenre.war => l10n.genreWar,
      MovieGenre.history => l10n.genreHistory,
      MovieGenre.mystery => l10n.genreMystery,
      MovieGenre.music => l10n.genreMusic,
      MovieGenre.romance => l10n.genreRomance,
      MovieGenre.thriller => l10n.genreThriller,
      MovieGenre.horror => l10n.genreHorror,
    };
