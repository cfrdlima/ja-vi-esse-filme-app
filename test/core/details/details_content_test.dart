import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/details/age_rating.dart';
import 'package:ja_vi_esse_filme/core/details/details_content.dart';
import 'package:ja_vi_esse_filme/core/details/recommended_card.dart';
import 'package:ja_vi_esse_filme/core/details/trailer.dart';
import 'package:ja_vi_esse_filme/features/movies/domain/entities/movie_details.dart';

import '../../helpers/accessibility.dart';
import '../../helpers/test_app.dart';

void main() {
  Future<void> pumpContent(WidgetTester tester, AgeRating? ageRating) =>
      tester.pumpWidget(
        testApp(
          home: Scaffold(
            body: DetailsContent(
              details: MovieDetails(
                id: 7,
                title: 'Duna',
                overview: '',
                voteAverage: 8.1,
                ageRating: ageRating,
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
}
