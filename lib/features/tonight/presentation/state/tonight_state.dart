import '../../../../core/error/failures.dart';
import '../../domain/entities/suggestion.dart';

sealed class TonightState {
  const TonightState();
}

final class TonightLoading extends TonightState {
  const TonightLoading();
}

final class TonightDrawn extends TonightState {
  const TonightDrawn(this.suggestion);

  final Suggestion suggestion;
}

/// Nenhum título com estas escolhas que a pessoa ainda não tenha visto.
final class TonightEmpty extends TonightState {
  const TonightEmpty();
}

final class TonightError extends TonightState {
  const TonightError(this.failure);

  final Failure failure;
}
