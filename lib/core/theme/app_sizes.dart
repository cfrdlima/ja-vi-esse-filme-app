/// Tamanhos de layout em dp que não são espaçamento nem raio.
abstract final class AppSizes {
  /// Largura máxima da célula da grade de pôsteres (override `descobrir.md`).
  static const posterGridMaxExtent = 180.0;

  /// Ícone ilustrativo dos estados de tela (inicial da Buscar).
  static const stateIcon = 64.0;

  /// Largura do pôster no cabeçalho dos detalhes (override `detalhes.md`).
  static const detailsPosterWidth = 120.0;

  /// Largura do pôster sorteado (override `sortear.md`).
  static const drawnPosterWidth = 180.0;

  /// O que um botão flutuante cobre no fim de uma grade: os 56dp dele e a
  /// margem de 16dp acima e abaixo.
  static const floatingButtonSpace = 88.0;

  /// Largura da foto de cada pessoa do elenco (override `detalhes.md`).
  static const castPhotoWidth = 96.0;

  /// Largura do pôster em "Recomendados". Deixa sempre um cortado na borda nas
  /// larguras comuns de celular, para a fileira parecer rolável (override
  /// `detalhes.md`).
  static const recommendedPosterWidth = 132.0;

  /// Foto na faixa dos detalhes, na proporção das imagens do TMDB. Deixa
  /// sempre uma cortada na borda (override `detalhes.md`).
  static const photoWidth = 220.0;
  static const photoAspectRatio = 16 / 9;

  /// Logo de serviço em "Onde assistir" (override `detalhes.md`).
  static const providerLogo = 32.0;

  /// Largura máxima do texto corrido, para a linha não passar de ~75
  /// caracteres no tablet (override `detalhes.md`).
  static const readableWidth = 640.0;

  /// Largura do logo do TMDB, menor que o nome do app como pedem os termos
  /// do TMDB (override `sobre.md`).
  static const tmdbLogoWidth = 120.0;

  /// Proporção do SVG oficial do logo (273,42 × 35,52), para reservar a
  /// altura antes de a imagem carregar.
  static const tmdbLogoAspectRatio = 273.42 / 35.52;

  /// Avatar da conta no Perfil (override `perfil.md`).
  static const profileAvatar = 72.0;

  /// Altura mínima de um alvo de toque (Material e `MASTER.md`).
  static const minTouchTarget = 48.0;

  /// Bloco de uma marca no skeleton dos Detalhes, no tamanho de um chip com
  /// ícone e texto curto (override `detalhes.md`, "Marcas").
  static const markSkeletonWidth = 112.0;
  static const markSkeletonHeight = 32.0;

  /// Indicador no lugar do ícone de um botão com texto, como o "Saindo".
  static const buttonProgress = 18.0;
  static const buttonProgressStroke = 2.0;
}
