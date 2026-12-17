import 'package:flutter/widgets.dart';

import '../theme/app_motion.dart';

/// Entrada de um estado da tela (carregando, vazio, erro ou sucesso), para
/// que a troca não seja instantânea (`MASTER.md` §7): fade com uma subida
/// curta, ao montar. O estado anterior sai na hora, sem ficar na tela junto,
/// porque os dois teriam o mesmo cabeçalho ou a mesma `GlobalKey`.
///
/// Com o movimento reduzido, o estado aparece inteiro e no lugar. O leitor
/// de tela lê o conteúdo desde o primeiro quadro.
class StateFadeIn extends StatefulWidget {
  const StateFadeIn({required Widget this.child, super.key}) : sliver = null;

  /// A grade de uma `CustomScrollView`: só o fade, porque um sliver não
  /// desloca sem mexer na rolagem.
  const StateFadeIn.sliver({required Widget this.sliver, super.key})
    : child = null;

  final Widget? child;
  final Widget? sliver;

  @override
  State<StateFadeIn> createState() => _StateFadeInState();
}

class _StateFadeInState extends State<StateFadeIn>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.medium,
  );
  late final _entrance = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.curve,
  );
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ligado no meio da entrada, o movimento reduzido a termina na hora.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (!_started) {
      _controller.forward();
    }
    _started = true;
  }

  @override
  void dispose() {
    _entrance.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.sliver case final sliver?) {
      return SliverFadeTransition(
        opacity: _entrance,
        alwaysIncludeSemantics: true,
        sliver: sliver,
      );
    }
    return FadeTransition(
      opacity: _entrance,
      alwaysIncludeSemantics: true,
      child: AnimatedBuilder(
        animation: _entrance,
        builder: (_, child) => Transform.translate(
          offset: Offset(0, AppMotion.stateShift * (1 - _entrance.value)),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}
