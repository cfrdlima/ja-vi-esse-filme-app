import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/widgets/state_fade_in.dart';

/// A opacidade da entrada animada (`StateFadeIn`) mais próxima de [content].
/// Menor que 1 logo depois de uma troca de estado mostra que o estado novo
/// entrou animado, e não reaproveitou a entrada já terminada do anterior.
double entranceOpacity(WidgetTester tester, Finder content) => tester
    .widget<FadeTransition>(
      find
          .descendant(
            of: find
                .ancestor(of: content, matching: find.byType(StateFadeIn))
                .first,
            matching: find.byType(FadeTransition),
          )
          .first,
    )
    .opacity
    .value;
