import 'media_kind.dart';

/// O par de dependências que existe uma vez para os filmes e outra para as
/// séries. Quem usa diz o tipo, e um id de filme nunca vai parar na
/// dependência das séries (decisão 026).
final class ByMediaKind<T> {
  const ByMediaKind({required this.movies, required this.series});

  final T movies;
  final T series;

  T of(MediaKind kind) => switch (kind) {
    MediaKind.movies => movies,
    MediaKind.series => series,
  };
}
