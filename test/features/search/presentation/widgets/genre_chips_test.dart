import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/l10n/app_locale.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie_genre.dart';
import 'package:ja_vi_esse_filme/features/movies/presentation/formatting/movie_genre_label.dart';
import 'package:ja_vi_esse_filme/features/search/presentation/widgets/genre_chips.dart';
import 'package:ja_vi_esse_filme/features/series/domain/entities/series_genre.dart';
import 'package:ja_vi_esse_filme/features/series/presentation/formatting/series_genre_label.dart';
import 'package:ja_vi_esse_filme/l10n/app_localizations.dart';

import '../../../../helpers/accessibility.dart';
import '../../../../helpers/test_app.dart';

void main() {
  final l10n = lookupAppLocalizations(AppLocale.locale);

  // Com a fonte de verdade: a dos testes é bem mais larga.
  setUpAll(() async {
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter-Variable.ttf'));
    await inter.load();
  });

  // O chip corta o rótulo sem acusar overflow, então a conta é feita aqui.
  Future<List<String>> cutLabels(WidgetTester tester, Widget chips) async {
    useNarrowPhone(tester);
    useLargeFont(tester);
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: chips,
          ),
        ),
      ),
    );
    return [
      for (final label in tester.renderObjectList<RenderParagraph>(
        find.descendant(
          of: find.byType(ActionChip),
          matching: find.byType(RichText),
        ),
      ))
        if (label.getMaxIntrinsicWidth(double.infinity) > label.size.width + 1)
          label.text.toPlainText(),
    ];
  }

  testWidgets('nenhum gênero de filme deve ser cortado em 320dp com a fonte '
      '2x', (tester) async {
    final cut = await cutLabels(
      tester,
      GenreChips(
        genres: MovieGenre.values,
        labelOf: (genre) => movieGenreLabel(l10n, genre),
        onSelected: (_) {},
        onAllSelected: () {},
      ),
    );

    expect(cut, isEmpty);
  });

  testWidgets('nenhum gênero de série deve ser cortado em 320dp com a fonte '
      '2x', (tester) async {
    final cut = await cutLabels(
      tester,
      GenreChips(
        genres: SeriesGenre.values,
        labelOf: (genre) => seriesGenreLabel(l10n, genre),
        onSelected: (_) {},
        onAllSelected: () {},
      ),
    );

    expect(cut, isEmpty);
  });
}
