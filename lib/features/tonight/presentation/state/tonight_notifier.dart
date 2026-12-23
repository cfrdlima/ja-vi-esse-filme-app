import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/explore/title_filter.dart';
import '../../../../core/paging/paged_result.dart';
import '../../domain/entities/suggestion.dart';
import '../../domain/usecases/title_draw.dart';
import 'tonight_state.dart';

/// O sorteio de "O que ver hoje?", de filmes ou de séries. [G] é o gênero de
/// um dos dois, e [shared], o que já vem ligado da troca de tipo.
class TonightNotifier<G extends Object> extends ChangeNotifier {
  TonightNotifier({
    required this._explore,
    required this._wasSeen,
    required this._fits,
    required this._random,
    required this._now,
    TitleFilter shared = const TitleFilter(),
  }) : _filter = _noChoice
           .withStreamings(shared.streamings)
           .withNoAnimation(shared.noAnimation);

  /// Uma sugestão ruim queima o sorteio: só os bem avaliados entram. A pessoa
  /// pode trocar a nota, mas os desconhecidos ficam sempre de fora.
  static const _noChoice = TitleFilter(
    rating: MinimumRating.seven,
    knownOnly: true,
  );

  final Future<PagedResult<Suggestion>> Function(
    G? genre,
    TitleFilter filter, {
    required int page,
  })
  _explore;
  final Future<bool> Function(int id) _wasSeen;
  final Future<bool> Function(int id, TitleFilter filter) _fits;
  final Random _random;
  final DateTime Function() _now;

  G? _genre;
  G? get genre => _genre;

  TitleFilter _filter;
  TitleFilter get filter => _filter;

  bool get hasChoices => _genre != null || _filter != _noChoice;

  TonightState _state = const TonightLoading();
  TonightState get state => _state;

  late TitleDraw _bag = _newBag();
  bool _drawing = false;
  bool _disposed = false;

  /// Sorteia outro título. Um toque durante o sorteio é ignorado.
  Future<void> draw() async {
    if (_drawing) return;
    _drawing = true;
    final bag = _bag;
    _show(const TonightLoading());
    final drawn = await _drawFrom(bag);
    // A pessoa trocou as escolhas no meio: quem vale é o sorteio novo.
    if (_disposed || bag != _bag) return;
    _drawing = false;
    _show(drawn);
  }

  static Future<TonightState> _drawFrom(TitleDraw bag) async {
    try {
      final suggestion = await bag.next();
      return suggestion == null
          ? const TonightEmpty()
          : TonightDrawn(suggestion);
    } on Failure catch (failure) {
      return TonightError(failure);
    } on Exception {
      return const TonightError(
        UnexpectedFailure('exceção fora das falhas tipadas'),
      );
    }
  }

  void selectGenre(G? genre) => _choose(genre, _filter);

  void applyFilter(TitleFilter filter) => _choose(_genre, filter);

  void clearFilters() => _choose(null, _noChoice);

  void _choose(G? genre, TitleFilter filter) {
    if (genre == _genre && filter == _filter) return;
    _genre = genre;
    _filter = filter;
    _bag.cancel();
    _bag = _newBag();
    _drawing = false;
    unawaited(draw());
  }

  TitleDraw _newBag() {
    final genre = _genre;
    final filter = _filter;
    return TitleDraw(
      fetchPage: (page) => _explore(genre, filter, page: page),
      wasSeen: _wasSeen,
      fits: (id) => _fits(id, filter),
      random: _random,
      now: _now,
    );
  }

  void _show(TonightState state) {
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _bag.cancel();
    super.dispose();
  }
}
