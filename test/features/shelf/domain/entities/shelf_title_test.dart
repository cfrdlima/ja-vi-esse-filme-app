import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/comment.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/rating.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/shelf_mark.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/shelf_title.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/title_copy.dart';
import 'package:ja_vi_esse_filme/features/shelf/domain/entities/watched_on.dart';

void main() {
  final copy = TitleCopy(titleId: 550, title: 'Clube da Luta');
  final cachedAt = DateTime.utc(2026, 11, 1);
  final watchedAt = DateTime.utc(2026, 11, 2);

  ShelfTitle movieWith(Map<ShelfMark, DateTime> marks) =>
      ShelfTitle(copy: copy, cachedAt: cachedAt, marks: marks);

  group('ShelfTitle', () {
    test('deve recusar um filme sem nenhuma marca', () {
      expect(() => movieWith({}), throwsArgumentError);
    });

    test('deve dizer que o filme está marcado como assistido', () {
      final movie = movieWith({ShelfMark.watched: watchedAt});

      expect(movie.isMarked(ShelfMark.watched), isTrue);
    });

    test('deve dizer que o filme não está nos favoritos', () {
      final movie = movieWith({ShelfMark.watched: watchedAt});

      expect(movie.isMarked(ShelfMark.favorite), isFalse);
    });

    test('deve devolver quando a marca entrou', () {
      final movie = movieWith({ShelfMark.watched: watchedAt});

      expect(movie.markedAt(ShelfMark.watched), watchedAt);
    });

    test('deve devolver as marcas que sobram sem a marca tirada', () {
      final movie = movieWith({
        ShelfMark.watched: watchedAt,
        ShelfMark.favorite: watchedAt,
      });

      expect(movie.marksWithout(ShelfMark.watched), {ShelfMark.favorite});
    });

    test('deve devolver nenhuma marca ao tirar a única', () {
      final movie = movieWith({ShelfMark.watched: watchedAt});

      expect(movie.marksWithout(ShelfMark.watched), isEmpty);
    });

    test('não deve deixar mudar as marcas por fora', () {
      final marks = {ShelfMark.watched: watchedAt};
      final movie = movieWith(marks);

      marks[ShelfMark.favorite] = watchedAt;

      expect(movie.isMarked(ShelfMark.favorite), isFalse);
    });

    test('deve considerar a cópia válida antes de 180 dias', () {
      final movie = movieWith({ShelfMark.watched: watchedAt});
      final now = cachedAt.add(const Duration(days: 179));

      expect(movie.isCopyExpired(now), isFalse);
    });

    test('deve considerar a cópia vencida com 180 dias, antes dos 6 meses', () {
      final movie = movieWith({ShelfMark.watched: watchedAt});
      final now = cachedAt.add(ShelfTitle.copyMaxAge);

      expect(movie.isCopyExpired(now), isTrue);
    });

    group('nota e dia em que assistiu', () {
      final rating = Rating(7);
      final watchedOn = WatchedOn(year: 2026, month: 11, day: 1);

      test('deve começar sem nota', () {
        expect(movieWith({ShelfMark.watched: watchedAt}).rating, isNull);
      });

      test('deve guardar a nota do filme assistido', () {
        final movie = ShelfTitle(
          copy: copy,
          cachedAt: cachedAt,
          marks: {ShelfMark.watched: watchedAt},
          rating: rating,
        );

        expect(movie.rating, rating);
      });

      test('deve guardar o dia em que o filme foi assistido', () {
        final movie = ShelfTitle(
          copy: copy,
          cachedAt: cachedAt,
          marks: {ShelfMark.watched: watchedAt},
          watchedOn: watchedOn,
        );

        expect(movie.watchedOn, watchedOn);
      });

      test('deve recusar a nota sem a marca Assistido', () {
        expect(
          () => ShelfTitle(
            copy: copy,
            cachedAt: cachedAt,
            marks: {ShelfMark.favorite: watchedAt},
            rating: rating,
          ),
          throwsArgumentError,
        );
      });

      test('deve recusar o dia sem a marca Assistido', () {
        expect(
          () => ShelfTitle(
            copy: copy,
            cachedAt: cachedAt,
            marks: {ShelfMark.favorite: watchedAt},
            watchedOn: watchedOn,
          ),
          throwsArgumentError,
        );
      });

      test('deve dizer que tirar o Assistido apaga a nota', () {
        final movie = ShelfTitle(
          copy: copy,
          cachedAt: cachedAt,
          marks: {ShelfMark.watched: watchedAt, ShelfMark.favorite: watchedAt},
          rating: rating,
        );

        expect(movie.losesPersonalDataWithout(ShelfMark.watched), isTrue);
      });

      test('deve dizer que tirar o Assistido apaga o dia', () {
        final movie = ShelfTitle(
          copy: copy,
          cachedAt: cachedAt,
          marks: {ShelfMark.watched: watchedAt},
          watchedOn: watchedOn,
        );

        expect(movie.losesPersonalDataWithout(ShelfMark.watched), isTrue);
      });

      test(
        'não deve dizer que tirar o Assistido sem nota nem dia apaga algo',
        () {
          final movie = movieWith({ShelfMark.watched: watchedAt});

          expect(movie.losesPersonalDataWithout(ShelfMark.watched), isFalse);
        },
      );

      test('não deve dizer que tirar o Favorito apaga a nota', () {
        final movie = ShelfTitle(
          copy: copy,
          cachedAt: cachedAt,
          marks: {ShelfMark.watched: watchedAt, ShelfMark.favorite: watchedAt},
          rating: rating,
        );

        expect(movie.losesPersonalDataWithout(ShelfMark.favorite), isFalse);
      });

      test('deve ser diferente de outro filme com outra nota', () {
        ShelfTitle rated(Rating rating) => ShelfTitle(
          copy: copy,
          cachedAt: cachedAt,
          marks: {ShelfMark.watched: watchedAt},
          rating: rating,
        );

        expect(rated(Rating(7)), isNot(rated(Rating(8))));
      });

      test('deve ser diferente de outro filme com outro dia', () {
        ShelfTitle watchedOnDay(int day) => ShelfTitle(
          copy: copy,
          cachedAt: cachedAt,
          marks: {ShelfMark.watched: watchedAt},
          watchedOn: WatchedOn(year: 2026, month: 11, day: day),
        );

        expect(watchedOnDay(1), isNot(watchedOnDay(2)));
      });
    });

    group('comentário (decisão 029)', () {
      ShelfTitle commented(String text, {ShelfMark mark = ShelfMark.watched}) =>
          ShelfTitle(
            copy: copy,
            cachedAt: cachedAt,
            marks: {mark: watchedAt},
            comment: Comment(text),
          );

      test('deve recusar o comentário sem a marca Assistido', () {
        expect(
          () => commented('Bom', mark: ShelfMark.favorite),
          throwsArgumentError,
        );
      });

      test('deve dizer que tirar o Assistido apaga o comentário', () {
        expect(
          commented('Bom').losesPersonalDataWithout(ShelfMark.watched),
          isTrue,
        );
      });

      test('deve ser diferente de outro filme com outro comentário', () {
        expect(commented('Bom'), isNot(commented('Ruim')));
      });
    });

    test('deve ser igual a outro filme com os mesmos dados', () {
      expect(
        movieWith({ShelfMark.watched: watchedAt}),
        movieWith({ShelfMark.watched: watchedAt}),
      );
    });

    group('listas (decisão 019)', () {
      const terror = 'Lst0aBcDeFgHiJkLmNoP';
      const comedy = 'Lst1aBcDeFgHiJkLmNoP';
      final addedAt = DateTime.utc(2026, 11, 3);

      ShelfTitle inLists(
        Map<String, DateTime> lists, {
        Map<ShelfMark, DateTime> marks = const {},
      }) => ShelfTitle(
        copy: copy,
        cachedAt: cachedAt,
        marks: marks,
        lists: lists,
      );

      test('deve aceitar o filme só numa lista, sem marca', () {
        expect(inLists({terror: addedAt}).isInList(terror), isTrue);
      });

      test('deve dizer que o filme não está numa lista', () {
        final movie = movieWith({ShelfMark.watched: watchedAt});

        expect(movie.isInList(terror), isFalse);
      });

      test('deve devolver as listas do filme', () {
        final movie = inLists({terror: addedAt, comedy: addedAt});

        expect(movie.listIds, {terror, comedy});
      });

      test('deve devolver quando o filme entrou na lista', () {
        expect(inLists({terror: addedAt}).addedToListAt(terror), addedAt);
      });

      test('deve continuar com outra marca ao tirar a única lista', () {
        final movie = inLists(
          {terror: addedAt},
          marks: {ShelfMark.favorite: watchedAt},
        );

        expect(movie.staysWithoutList(terror), isTrue);
      });

      test('deve continuar com outra lista ao tirar uma', () {
        final movie = inLists({terror: addedAt, comedy: addedAt});

        expect(movie.staysWithoutList(terror), isTrue);
      });

      test('não deve continuar sem marca ao tirar a única lista', () {
        expect(inLists({terror: addedAt}).staysWithoutList(terror), isFalse);
      });

      test('deve continuar numa lista ao tirar a única marca', () {
        final movie = inLists(
          {terror: addedAt},
          marks: {ShelfMark.watched: watchedAt},
        );

        expect(movie.staysWithoutMark(ShelfMark.watched), isTrue);
      });

      test('não deve continuar fora de lista ao tirar a única marca', () {
        final movie = movieWith({ShelfMark.watched: watchedAt});

        expect(movie.staysWithoutMark(ShelfMark.watched), isFalse);
      });

      test('deve continuar com outra marca ao tirar uma', () {
        final movie = movieWith({
          ShelfMark.watched: watchedAt,
          ShelfMark.favorite: watchedAt,
        });

        expect(movie.staysWithoutMark(ShelfMark.watched), isTrue);
      });

      test('não deve deixar mudar as listas por fora', () {
        final lists = {terror: addedAt};
        final movie = inLists(lists);

        lists[comedy] = addedAt;

        expect(movie.isInList(comedy), isFalse);
      });

      test('deve ser diferente de outro filme em outra lista', () {
        expect(inLists({terror: addedAt}), isNot(inLists({comedy: addedAt})));
      });
    });
  });
}
