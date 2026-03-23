import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:yaml/yaml.dart';
import 'package:mini_app_metadata/generator/config_loader.dart';
import 'package:mini_app_metadata/generator/validator.dart';
import 'package:mini_app_metadata/generator/code_generator.dart';

void main(List<String> arguments) async {
  print('═══════════════════════════════════════');
  print('🚀 Mini App Metadata Generator');
  print('═══════════════════════════════════════\n');

  if (arguments.isEmpty) {
    printUsage();
    exit(1);
  }

  final command = arguments[0];

  try {
    switch (command) {
      case 'generate':
        await handleGenerate(arguments);
        break;
      case 'validate':
        await handleValidate(arguments);
        break;
      case 'list':
        await handleList();
        break;
      case 'create':
        await handleCreate(arguments);
        break;
      default:
        print('❌ Unknown command: $command\n');
        printUsage();
        exit(1);
    }
  } catch (e, stackTrace) {
    print('\n❌ Error: $e');
    if (arguments.contains('--verbose')) {
      print('\nStack trace:');
      print(stackTrace);
    }
    exit(1);
  }
}

void printUsage() {
  print('''
Usage: dart run mini_app_metadata:generator <command> [arguments]

Commands:
  generate <shell_app_path>    Generate code for a shell app
  validate                     Validate all configs in registry
  list                         List all registered mini apps
  create <id>                  Create a new mini app config template

Examples:
  dart run mini_app_metadata:generator generate ../shell_app_banking
  dart run mini_app_metadata:generator validate
  dart run mini_app_metadata:generator list
  dart run mini_app_metadata:generator create payment

Options:
  --verbose    Show detailed output
  ''');
}

Future<void> handleGenerate(List<String> arguments) async {
  if (arguments.length < 2) {
    print('❌ Missing shell app path');
    print('Usage: generator generate <shell_app_path>');
    exit(1);
  }

  final shellAppPath = arguments[1];
  final shellAppDir = Directory(shellAppPath);

  if (!await shellAppDir.exists()) {
    print('❌ Shell app directory not found: $shellAppPath');
    exit(1);
  }

  print('📂 Shell app: $shellAppPath\n');

  final configFile = File(path.join(shellAppPath, 'mini_apps.yaml'));
  if (!await configFile.exists()) {
    print('❌ mini_apps.yaml not found in shell app directory');
    print('   Create this file with mini app IDs to use');
    exit(1);
  }

  final shellConfigContent = await configFile.readAsString();
  final shellConfig = loadYaml(shellConfigContent) as Map;

  if (!shellConfig.containsKey('mini_apps')) {
    print('❌ mini_apps.yaml must contain "mini_apps" key');
    exit(1);
  }

  final miniAppIds = (shellConfig['mini_apps'] as List).cast<String>();
  print('📋 Requested mini apps: ${miniAppIds.length}');
  for (final id in miniAppIds) {
    print('   - $id');
  }
  print('');

  final configsDir = path.join(Directory.current.path, 'configs');
  final loader = ConfigLoader(configsDir);
  final configs = await loader.loadConfigsByIds(miniAppIds);

  final validator = ConfigValidator();
  final validationResult = validator.validateConfigs(configs);
  final shellValidation = await validator.validateShellAppConfig(
    shellConfig.cast<String, dynamic>(),
    configs,
  );

  validationResult.printResult();
  shellValidation.printResult();

  if (!validationResult.isValid || !shellValidation.isValid) {
    print('\n❌ Validation failed. Fix errors and try again.');
    exit(1);
  }

  final outputDir = path.join(shellAppPath, 'lib', 'generated');
  final generator = CodeGenerator(outputDir);
  await generator.generate(configs);

  print('\n✅ Success!');
  print('   Next steps:');
  print('   1. Run: cd $shellAppPath && flutter pub get');
  print('   2. Import generated files in your main.dart');
  print('   3. Call ensureMiniAppsNotTreeShaken() in assert block');
}

Future<void> handleValidate(List<String> arguments) async {
  print('🔍 Validating all configs...\n');

  final configsDir = path.join(Directory.current.path, 'configs');
  final loader = ConfigLoader(configsDir);
  final configs = await loader.loadAllConfigs();

  final validator = ConfigValidator();
  final result = validator.validateConfigs(configs);

  result.printResult();

  if (!result.isValid) {
    exit(1);
  }
}

Future<void> handleList() async {
  print('📋 Registered mini apps:\n');

  final configsDir = path.join(Directory.current.path, 'configs');
  final loader = ConfigLoader(configsDir);
  final configs = await loader.loadAllConfigs();

  configs.sort((a, b) => a.id.compareTo(b.id));

  for (final config in configs) {
    print('• ${config.id}');
    print('  Name: ${config.displayName}');
    print('  Entry: ${config.entrypoint}');
    print('  Library: ${config.library}');
    print('');
  }

  print('Total: ${configs.length} mini apps');
}

Future<void> handleCreate(List<String> arguments) async {
  if (arguments.length < 2) {
    print('❌ Missing mini app ID');
    print('Usage: generator create <id>');
    exit(1);
  }

  final id = arguments[1];

  if (!RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(id)) {
    print('❌ Invalid ID format. Use lowercase alphanumeric with underscores');
    exit(1);
  }

  final configsDir = path.join(Directory.current.path, 'configs');
  final configFile = File(path.join(configsDir, '$id.yaml'));

  if (await configFile.exists()) {
    print('❌ Config already exists: $id.yaml');
    exit(1);
  }

  final template = '''
id: $id
displayName: ${_toDisplayName(id)}
entrypoint: ${_toEntrypoint(id)}
library: package:${id}_app/entry.dart
''';

  await configFile.writeAsString(template);

  print('✅ Created config: configs/$id.yaml');
  print('\nNext steps:');
  print('1. Edit configs/$id.yaml with correct values');
  print('2. Create the mini app package: packages/${id}_app/');
  print('3. Create entry point: packages/${id}_app/lib/entry.dart');
  print('4. Add @pragma(\'vm:entry-point\') to entry function');
}

String _toDisplayName(String id) {
  return id
      .split('_')
      .map((word) => word[0].toUpperCase() + word.substring(1))
      .join(' ');
}

String _toEntrypoint(String id) {
  final parts = id.split('_');
  if (parts.length == 1) return id;
  return parts.first +
      parts.skip(1).map((p) => p[0].toUpperCase() + p.substring(1)).join('');
}
