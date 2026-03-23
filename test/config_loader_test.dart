import 'package:test/test.dart';
import 'package:mini_app_metadata/generator/config_loader.dart';

void main() {
  group('ConfigLoader', () {
    test('loads valid config files from configs directory', () async {
      final loader = ConfigLoader('configs');
      final configs = await loader.loadAllConfigs();
      expect(configs, isNotEmpty);
      final ids = configs.map((e) => e.id).toSet();
      expect(ids.contains('payment'), isTrue);
    });

    test('throws on missing file', () async {
      final loader = ConfigLoader('configs');
      expect(
        () => loader.loadConfig('configs/not_exist.yaml'),
        throwsA(isA<Exception>()),
      );
    });
  });
}
