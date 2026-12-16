import '../../l10n/app_localizations.dart';
import '../explore/title_filter.dart';

String themeLabel(AppLocalizations l10n, TitleTheme theme) => switch (theme) {
  TitleTheme.anime => l10n.themeAnime,
  TitleTheme.trueStory => l10n.themeTrueStory,
  TitleTheme.book => l10n.themeBook,
  TitleTheme.biography => l10n.themeBiography,
  TitleTheme.wedding => l10n.themeWedding,
  TitleTheme.dinosaurs => l10n.themeDinosaurs,
  TitleTheme.highSchool => l10n.themeHighSchool,
  TitleTheme.space => l10n.themeSpace,
  TitleTheme.sports => l10n.themeSports,
  TitleTheme.dystopia => l10n.themeDystopia,
  TitleTheme.magic => l10n.themeMagic,
  TitleTheme.musical => l10n.themeMusical,
  TitleTheme.christmas => l10n.themeChristmas,
  TitleTheme.pirates => l10n.themePirates,
  TitleTheme.robots => l10n.themeRobots,
  TitleTheme.heist => l10n.themeHeist,
  TitleTheme.serialKiller => l10n.themeSerialKiller,
  TitleTheme.superheroes => l10n.themeSuperheroes,
  TitleTheme.vampires => l10n.themeVampires,
  TitleTheme.timeTravel => l10n.themeTimeTravel,
  TitleTheme.zombies => l10n.themeZombies,
};

// Marca não se traduz: os nomes ficam fora do ARB.

String studioName(Studio studio) => switch (studio) {
  Studio.a24 => 'A24',
  Studio.disney => 'Disney',
  Studio.dreamworks => 'DreamWorks',
  Studio.ghibli => 'Estúdio Ghibli',
  Studio.illumination => 'Illumination',
  Studio.marvel => 'Marvel',
  Studio.paramount => 'Paramount',
  Studio.pixar => 'Pixar',
  Studio.sony => 'Sony',
  Studio.universal => 'Universal',
  Studio.warner => 'Warner',
};

String networkName(Network network) => switch (network) {
  Network.abc => 'ABC',
  Network.appleTv => 'Apple TV+',
  Network.bbcOne => 'BBC One',
  Network.disneyPlus => 'Disney+',
  Network.fox => 'FOX',
  Network.globo => 'Globo',
  Network.hbo => 'HBO',
  Network.nbc => 'NBC',
  Network.netflix => 'Netflix',
  Network.primeVideo => 'Prime Video',
  Network.tvn => 'tvN (Coreia do Sul)',
};
