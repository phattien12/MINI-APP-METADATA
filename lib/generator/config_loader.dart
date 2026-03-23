import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:yaml/yaml.dart';
import '../models/mini_app_config.dart';

class ConfigLoader {
  final String configsDir;

  ConfigLoader(this.configsDir);

  Future<List<MiniAppConfig>> loadAllConfigs() async {
    final configsDirectory = Directory(configsDir);

    if (!await configsDirectory.exists()) {
      throw Exception('Configs directory not found: $configsDir');
    }

    final configs = <MiniAppConfig>[];
    final yamlFiles = configsDirectory
        .listSync()
        .where((file) => file.path.endsWith('.yaml'))
        .toList();

    if (yamlFiles.isEmpty) {
      throw Exception('No .yaml files found in $configsDir');
    }

    for (final file in yamlFiles) {
      try {
        final config = await loadConfig(file.path);
        configs.add(config);
      } catch (e) {
        print('❌ Error loading ${path.basename(file.path)}: $e');
        rethrow;
      }
    }

    print('✅ Loaded ${configs.length} configs');
    return configs;
  }

  Future<MiniAppConfig> loadConfig(String filePath) async {
    final file = File(filePath);

    if (!await file.exists()) {
      throw Exception('Config file not found: $filePath');
    }

    final content = await file.readAsString();
    final yamlMap = loadYaml(content) as Map;

    return MiniAppConfig.fromYaml(yamlMap.cast<String, dynamic>());
  }

  Future<List<MiniAppConfig>> loadConfigsByIds(List<String> ids) async {
    final configs = <MiniAppConfig>[];

    for (final id in ids) {
      final filePath = path.join(configsDir, '$id.yaml');
      try {
        final config = await loadConfig(filePath);
        configs.add(config);
      } catch (e) {
        throw Exception('Config not found for mini app: $id');
      }
    }

    return configs;
  }

  Future<bool> configExists(String id) async {
    final filePath = path.join(configsDir, '$id.yaml');
    return File(filePath).exists();
  }
}
