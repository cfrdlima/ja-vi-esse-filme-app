import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/network/tmdb_image_url.dart';

void main() {
  test('deve montar a URL do pôster em w342', () {
    final url = TmdbImageUrl.poster('/abc.jpg');

    expect(url.toString(), 'https://image.tmdb.org/t/p/w342/abc.jpg');
  });

  test('deve montar a URL da foto de perfil em w185', () {
    final url = TmdbImageUrl.profile('/pessoa.jpg');

    expect(url.toString(), 'https://image.tmdb.org/t/p/w185/pessoa.jpg');
  });

  test('deve montar a URL da foto da página da pessoa em h632', () {
    final url = TmdbImageUrl.largeProfile('/pessoa.jpg');

    expect(url.toString(), 'https://image.tmdb.org/t/p/h632/pessoa.jpg');
  });

  test('deve recusar caminho de foto de perfil fora do formato', () {
    expect(
      () => TmdbImageUrl.profile('//outro.host/x.jpg'),
      throwsArgumentError,
    );
  });

  test('deve montar a URL do logo do serviço em w92', () {
    final url = TmdbImageUrl.providerLogo('/netflix.jpg');

    expect(url.toString(), 'https://image.tmdb.org/t/p/w92/netflix.jpg');
  });

  test('deve recusar caminho de logo fora do formato', () {
    expect(
      () => TmdbImageUrl.providerLogo('//outro.host/x.jpg'),
      throwsArgumentError,
    );
  });

  test('deve recusar caminho que não começa com barra', () {
    expect(
      () => TmdbImageUrl.poster('https://outro.host/x.jpg'),
      throwsArgumentError,
    );
  });

  test('deve recusar caminho com subida de pasta', () {
    expect(() => TmdbImageUrl.poster('/../x.jpg'), throwsArgumentError);
  });

  test('deve aceitar caminho de imagem do TMDB como válido', () {
    expect(TmdbImageUrl.isValidPath('/abc.jpg'), isTrue);
  });

  test('não deve aceitar caminho de outro host como válido', () {
    expect(TmdbImageUrl.isValidPath('//outro.host/x.jpg'), isFalse);
  });

  // Regressão: hoje o `Uri.https` fixa o host e codifica o caminho. Se um
  // refactor trocar isso por concatenação de texto, estes testes quebram.
  group('host fixo', () {
    for (final path in [
      '/%2F%2Foutro.host/x.jpg',
      r'/\outro.host/x.jpg',
      '/@outro.host/x.jpg',
      '/a\nb.jpg',
    ]) {
      test('deve manter image.tmdb.org com o caminho $path', () {
        final url = Uri.parse(TmdbImageUrl.poster(path).toString());

        expect(url.host, 'image.tmdb.org');
      });
    }
  });
}
