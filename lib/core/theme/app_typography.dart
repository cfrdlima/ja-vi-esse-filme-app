import 'package:flutter/material.dart';

/// Escala tipográfica da seção 3 do `MASTER.md`: Inter em tudo, em
/// negrito nos títulos. A família é empacotada em `assets/fonts/` e declarada
/// no `pubspec.yaml`.
abstract final class AppTypography {
  static const bodyFamily = 'Inter';

  /// Só para o botão "Entrar com o Google": Google Sans Medium 14/20, como
  /// pedem as diretrizes de marca do Google (override `perfil.md`). O arquivo
  /// é um recorte Latin com `wght=500` fixo.
  static const googleButton = TextStyle(
    fontFamily: 'GoogleSans',
    fontWeight: FontWeight.w500,
    fontSize: 14,
    height: 20 / 14,
  );

  // O MASTER.md não herda o letterSpacing do M3 (0,25–0,5), que deixa a
  // Inter aberta demais; só os labels ganham um leve respiro.
  static const _labelLetterSpacing = 0.1;

  static final textTheme = TextTheme(
    displayLarge: _heading(size: 57, lineHeight: 64),
    displayMedium: _heading(size: 45, lineHeight: 52),
    displaySmall: _heading(size: 36, lineHeight: 44),
    headlineLarge: _heading(size: 32, lineHeight: 40),
    headlineMedium: _heading(size: 28, lineHeight: 36),
    headlineSmall: _heading(size: 24, lineHeight: 32),
    titleLarge: _heading(size: 22, lineHeight: 28),
    titleMedium: _body(FontWeight.w600, size: 16, lineHeight: 24),
    titleSmall: _body(FontWeight.w600, size: 14, lineHeight: 20),
    bodyLarge: _body(FontWeight.w400, size: 16, lineHeight: 24),
    bodyMedium: _body(FontWeight.w400, size: 14, lineHeight: 20),
    bodySmall: _body(FontWeight.w400, size: 12, lineHeight: 16),
    labelLarge: _label(size: 14, lineHeight: 20),
    labelMedium: _label(size: 12, lineHeight: 16),
    labelSmall: _label(size: 11, lineHeight: 16),
  );

  static TextStyle _heading({
    required double size,
    required double lineHeight,
  }) => _style(FontWeight.w700, size, lineHeight);

  static TextStyle _body(
    FontWeight weight, {
    required double size,
    required double lineHeight,
  }) => _style(weight, size, lineHeight);

  static TextStyle _label({required double size, required double lineHeight}) =>
      _style(
        FontWeight.w500,
        size,
        lineHeight,
      ).copyWith(letterSpacing: _labelLetterSpacing);

  // O MASTER.md dá a altura de linha em dp; o TextStyle espera um
  // multiplicador do tamanho da fonte.
  static TextStyle _style(FontWeight weight, double size, double lineHeight) =>
      TextStyle(
        fontFamily: bodyFamily,
        fontWeight: weight,
        fontSize: size,
        height: lineHeight / size,
        letterSpacing: 0,
      );
}
