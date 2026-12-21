// Guarda contra regressão da política de privacidade, que é texto e não tem
// código Dart para testar. A cópia publicada no Pages sai deste arquivo
// (decisão 006), então o que for barrado aqui não chega ao público.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/core/config/app_config.dart';

void main() {
  late String policy;

  setUpAll(() {
    policy = File('docs/PRIVACIDADE.md').readAsStringSync();
  });

  test('não deve ter marcador A REVISAR', () {
    expect(policy, isNot(contains('A REVISAR')));
  });

  // O que o TMDB recebe com os recursos da decisão 027.
  for (final disclosed in [
    'gêneros que você toca na Buscar',
    'filtros** (país, nota, década, duração, classificação, tema, estúdio e emissora)',
    'pedido de sugestões que sai ao abrir "O que ver hoje?"',
    'serviços de streaming** que você marcou',
    'pessoas do elenco que você abre',
    'temporadas das séries que você abre',
    'atores em alta na semana',
    'coleção do filme',
    'logos dos serviços de streaming',
    'as primeiras fotos',
    'filmes que o app confere no sorteio',
    'com o gênero e os filtros que você escolher nele',
    'quando você escolhe uma duração ou uma classificação',
  ]) {
    test('deve declarar ao TMDB: $disclosed', () {
      expect(policy, contains(disclosed));
    });
  }

  test('deve declarar que as séries marcadas viram registro', () {
    expect(policy, contains('cada filme e cada série que você marca'));
  });

  test('deve declarar o comentário entre os dados guardados na conta', () {
    expect(policy, contains('um **comentário** curto'));
  });

  test('deve dizer que o comentário some se o TMDB tirar o título', () {
    expect(policy, contains('com as marcas, a nota, o dia e o comentário'));
  });

  test(
    'deve declarar no cabeçalho a versão e a vigência com data explícita',
    () {
      expect(
        policy,
        matches(
          RegExp(
            r'^\*\*Versão:\*\* \d+\.\d+ · \*\*Vigência:\*\* a partir de '
            r'\d{1,2} de (janeiro|fevereiro|março|abril|maio|junho|julho|'
            r'agosto|setembro|outubro|novembro|dezembro) de \d{4}\r?$',
            multiLine: true,
          ),
        ),
      );
    },
  );

  // Confere só a versão citada no comentário dos números do cache (30 dias,
  // cerca de 200): quando o pacote sobe, o teste quebra e obriga a reconferir
  // os números no código da versão nova.
  test(
    'deve citar a versão do flutter_cache_manager que está no pubspec.lock',
    () {
      final lock = File('pubspec.lock').readAsStringSync();
      final match = RegExp(
        r'^  flutter_cache_manager:\r?\n(?:    .*\r?\n)*?    version: "([^"]+)"',
        multiLine: true,
      ).firstMatch(lock);
      expect(match, isNotNull, reason: 'flutter_cache_manager sumiu do lock');

      expect(
        policy,
        matches(
          RegExp(
            'flutter_cache_manager ${RegExp.escape(match![1]!)}(?![\\d.])',
          ),
        ),
      );
    },
  );

  // Sem conta, a política diz que o app só fala com o TMDB (prova de rede da
  // sessão 033). O App Check e um proxy mudam isso já na abertura do app.
  test('deve citar o App Check quando o pacote dele entrar no pubspec', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final usesAppCheck = RegExp(
      r'^\s+firebase_app_check:',
      multiLine: true,
    ).hasMatch(pubspec);

    expect(!usesAppCheck || policy.contains('App Check'), isTrue);
  });

  test('deve citar o proxy quando a API sair de um host além do TMDB', () {
    final usesProxy = AppConfig.allowedHosts.any(
      (host) => host != 'api.themoviedb.org',
    );

    expect(!usesProxy || policy.contains('proxy'), isTrue);
  });
}
