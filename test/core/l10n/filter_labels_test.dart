import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/explore/title_filter.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/core/l10n/filter_labels.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';

void main() {
  final l10n = lookupAppLocalizations(AppLocale.locale);

  // Pares em ordem: a da tela é a alfabética.
  test('cada tema, estúdio e emissora deve ter o nome dele, em ordem', () {
    expect(
      [
        [for (final t in TitleTheme.values) (t, themeLabel(l10n, t))],
        [for (final s in Studio.values) (s, studioName(s))],
        [for (final n in Network.values) (n, networkName(n))],
      ],
      const [
        [
          (TitleTheme.anime, 'Anime'),
          (TitleTheme.book, 'Baseado em livro'),
          (TitleTheme.biography, 'Biografia'),
          (TitleTheme.wedding, 'Casamento'),
          (TitleTheme.dinosaurs, 'Dinossauros'),
          (TitleTheme.highSchool, 'Escola'),
          (TitleTheme.space, 'Espaço'),
          (TitleTheme.sports, 'Esporte'),
          (TitleTheme.trueStory, 'Fatos reais'),
          (TitleTheme.dystopia, 'Futuro sombrio'),
          (TitleTheme.magic, 'Magia'),
          (TitleTheme.musical, 'Musical'),
          (TitleTheme.christmas, 'Natal'),
          (TitleTheme.pirates, 'Piratas'),
          (TitleTheme.robots, 'Robôs'),
          (TitleTheme.heist, 'Roubos e golpes'),
          (TitleTheme.serialKiller, 'Serial killer'),
          (TitleTheme.superheroes, 'Super-heróis'),
          (TitleTheme.vampires, 'Vampiros'),
          (TitleTheme.timeTravel, 'Viagem no tempo'),
          (TitleTheme.zombies, 'Zumbis'),
        ],
        [
          (Studio.a24, 'A24'),
          (Studio.disney, 'Disney'),
          (Studio.dreamworks, 'DreamWorks'),
          (Studio.ghibli, 'Estúdio Ghibli'),
          (Studio.illumination, 'Illumination'),
          (Studio.marvel, 'Marvel'),
          (Studio.paramount, 'Paramount'),
          (Studio.pixar, 'Pixar'),
          (Studio.sony, 'Sony'),
          (Studio.universal, 'Universal'),
          (Studio.warner, 'Warner'),
        ],
        [
          (Network.abc, 'ABC'),
          (Network.appleTv, 'Apple TV+'),
          (Network.bbcOne, 'BBC One'),
          (Network.disneyPlus, 'Disney+'),
          (Network.fox, 'FOX'),
          (Network.globo, 'Globo'),
          (Network.hbo, 'HBO'),
          (Network.nbc, 'NBC'),
          (Network.netflix, 'Netflix'),
          (Network.primeVideo, 'Prime Video'),
          (Network.tvn, 'tvN (Coreia)'),
        ],
      ],
    );
  });
}
