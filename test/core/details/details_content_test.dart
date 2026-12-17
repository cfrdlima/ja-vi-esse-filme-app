import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/details/age_rating.dart';
import 'package:ja_vi_esse_filme/core/details/details_content.dart';
import 'package:ja_vi_esse_filme/core/details/photo_strip.dart';
import 'package:ja_vi_esse_filme/core/details/recommended_card.dart';
import 'package:ja_vi_esse_filme/core/details/trailer.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie_details.dart';

import '../../helpers/accessibility.dart';
import '../../helpers/test_app.dart';

void main() {
  Future<void> pumpContent(
    WidgetTester tester,
    AgeRating? ageRating, {
    List<String> photos = const [],
  }) => tester.pumpWidget(
    testApp(
      home: Scaffold(
        body: DetailsContent(
          onCastTap: (_) {},
          details: MovieDetails(
            id: 7,
            title: 'Duna',
            overview: '',
            voteAverage: 8.1,
            ageRating: ageRating,
            photos: photos,
          ),
          title: 'Duna',
          poster: const SizedBox(height: 180),
          facts: const ['2 h 46 min'],
        ),
      ),
    ),
  );

  testWidgets('deve mostrar a idade mínima por extenso', (tester) async {
    await pumpContent(tester, AgeRating.from12);

    expect(find.text('A partir de 12 anos'), findsOneWidget);
  });

  testWidgets('deve mostrar o Livre por extenso', (tester) async {
    await pumpContent(tester, AgeRating.everyone);

    expect(find.text('Livre para todos'), findsOneWidget);
  });

  testWidgets('deve pôr a classificação entre a duração e a nota', (
    tester,
  ) async {
    await pumpContent(tester, AgeRating.from12);

    expect(
      tester.getTopLeft(find.text('A partir de 12 anos')).dy,
      inExclusiveRange(
        tester.getTopLeft(find.text('2 h 46 min')).dy,
        tester.getTopLeft(find.byIcon(Icons.star)).dy,
      ),
    );
  });

  testWidgets('deve dizer ao leitor de tela que é a classificação indicativa', (
    tester,
  ) async {
    await pumpContent(tester, AgeRating.from12);

    expect(
      find.bySemanticsLabel('Classificação indicativa: a partir de 12 anos'),
      findsOneWidget,
    );
  });

  testWidgets('não deve mostrar a linha sem classificação do Brasil', (
    tester,
  ) async {
    await pumpContent(tester, null);

    expect(find.textContaining(RegExp('anos|Livre')), findsNothing);
  });

  testWidgets('deve ser acessível com a fonte 2x em 320dp', (tester) async {
    useNarrowPhone(tester);
    useLargeFont(tester);
    await pumpContent(tester, AgeRating.from12);

    await expectAccessible(tester);
  });

  testWidgets('deve pôr os recomendados depois dos trailers', (tester) async {
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: DetailsContent(
            onCastTap: (_) {},
            details: MovieDetails(
              id: 7,
              title: 'Duna',
              overview: '',
              trailers: [
                Trailer(
                  key: 'Way9Dexny3w',
                  name: 'Trailer oficial',
                  kind: TrailerKind.trailer,
                  official: true,
                  language: 'pt',
                ),
              ],
            ),
            title: 'Duna',
            poster: const SizedBox(height: 180),
            facts: const [],
            recommended: [
              RecommendedCard(
                title: 'Blade Runner',
                poster: const SizedBox(height: 180),
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      tester.getTopLeft(find.text('Recomendados')).dy,
      greaterThan(tester.getTopLeft(find.text('Trailer oficial')).dy),
    );
  });

  for (final width in [360.0, 384.0, 393.0, 411.0, 430.0]) {
    testWidgets('deve cortar um recomendado na borda em ${width.toInt()}dp, '
        'para mostrar que a fileira rola', (tester) async {
      tester.view
        ..physicalSize = Size(width * 3, 2400)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        testApp(
          home: Scaffold(
            body: DetailsContent(
              onCastTap: (_) {},
              details: MovieDetails(id: 7, title: 'Duna', overview: ''),
              title: 'Duna',
              poster: const SizedBox(height: 180),
              facts: const [],
              recommended: [
                for (var i = 0; i < 6; i++)
                  RecommendedCard(
                    title: 'Filme $i',
                    poster: const SizedBox(height: 180),
                    onTap: () {},
                  ),
              ],
            ),
          ),
        ),
      );

      final row = tester.getRect(
        find
            .ancestor(
              of: find.byType(RecommendedCard).first,
              matching: find.byType(SingleChildScrollView),
            )
            .first,
      );
      final cards = [
        for (var i = 0; i < 6; i++)
          tester.getRect(find.byType(RecommendedCard).at(i)),
      ];

      // Pelo menos 8dp à vista e 8dp escondidos, para o corte se notar.
      expect(
        cards.any(
          (card) => card.left <= row.right - 8 && card.right >= row.right + 8,
        ),
        isTrue,
      );
    });
  }

  testWidgets('sem fotos, a seção não deve aparecer', (tester) async {
    await pumpContent(tester, null);

    expect(find.byType(PhotoStrip), findsNothing);
  });

  testWidgets('com fotos, a seção deve vir com o título', (tester) async {
    await pumpContent(tester, null, photos: const ['/a.jpg']);

    expect([
      find.text('Fotos'),
      find.byType(PhotoStrip),
    ], everyElement(findsOneWidget));
  });
}
