import '../../domain/entities/comment.dart';
import '../../domain/entities/rating.dart';
import '../../domain/entities/shelf_entry.dart';
import '../../domain/entities/shelf_mark.dart';
import '../../domain/entities/shelf_page.dart';
import '../../domain/entities/shelf_title.dart';
import '../../domain/entities/title_copy.dart';
import '../../domain/entities/watched_on.dart';
import '../gateways/shelf_gateway.dart';
import 'list_id.dart';

/// Converte o documento `users/{uid}/movies/{titleId}` (decisões 013, 018,
/// 019 e 029), já com as datas em `DateTime`, na entidade do domínio.
abstract final class ShelfTitleModel {
  /// O campo de data de cada marca, com o nome usado no `firestore.rules`.
  static String fieldOf(ShelfMark mark) => switch (mark) {
    ShelfMark.watched => 'watchedAt',
    ShelfMark.watchlist => 'watchlistAt',
    ShelfMark.favorite => 'favoriteAt',
  };

  /// Sem cachedAt legível, a cópia conta como vencida e é renovada.
  static final _expiredCopy = DateTime.utc(1970);

  /// A nota pessoal, que também ordena o filtro da Estante.
  static const ratingField = 'rating';
  static const _watchedOn = 'watchedOn';
  static const _comment = 'comment';
  static const _lists = 'lists';

  /// Parse defensivo: uma marca que não é data é ignorada, e o documento sem
  /// nenhuma marca nem lista é [NotOnShelf]. A nota, o dia ou o comentário ilegível, ou
  /// sem a marca Assistido, é ignorado, e também a lista com a chave fora do
  /// formato ou o valor que não é data. Lança [FormatException] sem `title`
  /// legível, porque sem ele o título não aparece na Estante.
  static ShelfEntry fromDocument(int titleId, Map<String, Object?> data) {
    final marks = {
      for (final mark in ShelfMark.values)
        if (data[fieldOf(mark)] case final DateTime at) mark: at,
    };
    final lists = _listsOf(data[_lists]);
    if (marks.isEmpty && lists.isEmpty) return const NotOnShelf();
    final watched = marks.containsKey(ShelfMark.watched);
    return OnShelf(
      ShelfTitle(
        copy: _copyOf(titleId, data),
        cachedAt: switch (data['cachedAt']) {
          final DateTime at => at,
          _ => _expiredCopy,
        },
        marks: marks,
        rating: watched ? _ratingOf(data[ratingField]) : null,
        watchedOn: watched ? _watchedOnOf(data[_watchedOn]) : null,
        comment: watched ? _commentOf(data[_comment]) : null,
        lists: lists,
      ),
    );
  }

  static Map<String, DateTime> _listsOf(Object? value) => switch (value) {
    final Map<String, Object?> lists => {
      for (final MapEntry(:key, :value) in lists.entries)
        if (listIdPattern.hasMatch(key) && value is DateTime) key: value,
    },
    _ => const {},
  };

  /// O campo que ordena os filmes da lista [listId], o mais recente
  /// primeiro. Lança [ArgumentError] com o id fora do formato: ele vira
  /// caminho de campo, e um ponto apontaria para outro campo.
  static String listOrderField(String listId) =>
      '$_lists.${_checkedListId(listId)}';

  static String _checkedListId(String listId) {
    if (!listIdPattern.hasMatch(listId)) {
      throw ArgumentError.value(listId, 'listId', 'fora do formato do id');
    }
    return listId;
  }

  /// Escrita com `merge` que põe o filme na lista [listId] com a hora do
  /// servidor e regrava a [copy], como o [markFields]. O `merge` mantém as
  /// outras listas.
  static Map<String, FieldWrite> addToListFields(
    TitleCopy copy,
    String listId,
  ) => {
    _lists: MapFields({_checkedListId(listId): const ServerTime()}),
    ...copyFields(copy),
  };

  /// Atualização que tira o [title] da lista [listId] quando ele continua no
  /// documento ([ShelfTitle.staysWithoutList]). Com a última lista, sai o
  /// mapa inteiro, porque as regras recusam o mapa vazio.
  static Map<String, FieldWrite> removeFromListFields(
    ShelfTitle title,
    String listId,
  ) {
    final field = listOrderField(listId);
    if (title.listIds.every((id) => id == listId)) {
      return {_lists: const DeleteField()};
    }
    return {field: const DeleteField()};
  }

  static Rating? _ratingOf(Object? value) => switch (value) {
    final int halfStars
        when halfStars >= 1 && halfStars <= Rating.maxHalfStars =>
      Rating(halfStars),
    _ => null,
  };

  static Comment? _commentOf(Object? value) {
    if (value is! String) return null;
    try {
      return Comment(value);
    } on InvalidCommentException {
      return null;
    }
  }

  // Só o formato; o intervalo e o dia do calendário vêm do `WatchedOn`, mais
  // estrito que a `isWatchedOn` do `firestore.rules`.
  static final _isoDay = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  static WatchedOn? _watchedOnOf(Object? value) {
    if (value is! String) return null;
    final match = _isoDay.firstMatch(value);
    if (match == null) return null;
    try {
      return WatchedOn(
        year: int.parse(match[1]!),
        month: int.parse(match[2]!),
        day: int.parse(match[3]!),
      );
    } on ArgumentError {
      return null;
    }
  }

  /// A página de uma aba a partir da consulta com [limit]. Um documento
  /// ilegível é pulado, para um documento estragado não derrubar a aba, mas
  /// conta para saber se há mais.
  static ShelfPage pageFrom(
    List<ShelfDocument> documents, {
    required int limit,
  }) => ShelfPage(
    titles: [
      for (final (:id, :fields) in documents)
        if (_titleOf(id, fields) case final ShelfTitle title) title,
    ],
    hasMore: documents.length >= limit,
  );

  // Igual à `isTmdbId` do `firestore.rules`.
  static final _tmdbId = RegExp(r'^[1-9][0-9]{0,9}$');

  static ShelfTitle? _titleOf(String id, Map<String, Object?> fields) {
    if (!_tmdbId.hasMatch(id)) return null;
    try {
      return switch (fromDocument(int.parse(id), fields)) {
        OnShelf(:final title) => title,
        NotOnShelf() => null,
      };
    } on FormatException {
      return null;
    }
  }

  /// Escrita com `merge` que põe a [mark] e regrava a [copy] com o
  /// `cachedAt` do servidor. Sem pôster, apaga o que estava salvo, para a
  /// cópia não misturar o título novo com o pôster antigo.
  static Map<String, FieldWrite> markFields(TitleCopy copy, ShelfMark mark) => {
    fieldOf(mark): const ServerTime(),
    ...copyFields(copy),
  };

  /// Atualização que regrava só a [copy] com o `cachedAt` do servidor, para
  /// renovar o prazo dela sem mexer nas marcas (decisão 013).
  static Map<String, FieldWrite> copyFields(TitleCopy copy) => {
    'title': SetField(copy.title),
    'posterPath': switch (copy.posterPath) {
      final String path => SetField(path),
      null => const DeleteField(),
    },
    'cachedAt': const ServerTime(),
  };

  /// Atualização que tira a [mark] quando sobra outra. Sem nenhuma, o
  /// documento é apagado, e não atualizado (decisão 013). Sem o Assistido,
  /// a nota, o dia e o comentário saem juntos, mesmo que o aparelho não os veja: eles
  /// podem ter vindo de outro aparelho, e as regras os recusam sem o
  /// `watchedAt` (decisões 018 e 029).
  static Map<String, FieldWrite> unmarkFields(ShelfMark mark) => {
    fieldOf(mark): const DeleteField(),
    if (mark == ShelfMark.watched) ...{
      ...noRatingFields(),
      ...noWatchedOnFields(),
      ...noCommentFields(),
    },
  };

  static Map<String, FieldWrite> ratingFields(Rating rating) => {
    ratingField: SetField(rating.halfStars),
  };

  static Map<String, FieldWrite> noRatingFields() => {
    ratingField: const DeleteField(),
  };

  /// No formato `AAAA-MM-DD` das regras.
  static Map<String, FieldWrite> watchedOnFields(WatchedOn day) => {
    _watchedOn: SetField(
      '${_digits(day.year, 4)}-${_digits(day.month, 2)}-${_digits(day.day, 2)}',
    ),
  };

  static Map<String, FieldWrite> noWatchedOnFields() => {
    _watchedOn: const DeleteField(),
  };

  static Map<String, FieldWrite> commentFields(Comment comment) => {
    _comment: SetField(comment.value),
  };

  static Map<String, FieldWrite> noCommentFields() => {
    _comment: const DeleteField(),
  };

  static String _digits(int value, int width) =>
      value.toString().padLeft(width, '0');

  static TitleCopy _copyOf(int titleId, Map<String, Object?> data) {
    final title = data['title'];
    if (title is! String || title.trim().isEmpty) {
      // Sem o valor na mensagem: ela pode ir para o log.
      throw const FormatException('documento da Estante sem title');
    }
    return TitleCopy(
      titleId: titleId,
      title: title,
      posterPath: switch (data['posterPath']) {
        final String path => path,
        _ => null,
      },
    );
  }
}
