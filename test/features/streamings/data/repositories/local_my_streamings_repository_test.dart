import 'package:flutter_test/flutter_test.dart';
import 'package:ja_vi_esse_filme/features/streamings/data/repositories/local_my_streamings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('sem nada guardado, a escolha deve ser vazia', () async {
    SharedPreferences.setMockInitialValues({});

    expect(await const LocalMyStreamingsRepository().load(), isEmpty);
  });

  test('deve devolver o que guardou', () async {
    SharedPreferences.setMockInitialValues({});
    const repository = LocalMyStreamingsRepository();

    await repository.save({8, 119});

    expect(await repository.load(), {8, 119});
  });

  test('deve pular o que não é número', () async {
    SharedPreferences.setMockInitialValues({
      LocalMyStreamingsRepository.key: ['8', 'x'],
    });

    expect(await const LocalMyStreamingsRepository().load(), {8});
  });
}
