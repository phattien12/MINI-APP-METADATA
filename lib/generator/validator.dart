import '../models/mini_app_config.dart';

class ConfigValidator {
  ValidationResult validateConfigs(List<MiniAppConfig> configs) {
    final errors = <String>[];
    final warnings = <String>[];

    final ids = <String>{};
    final entrypoints = <String>{};
    final libraries = <String>{};

    for (final config in configs) {
      final configErrors = config.validate();
      if (configErrors.isNotEmpty) {
        errors.add('Config ${config.id}:');
        errors.addAll(configErrors.map((e) => '  - $e'));
      }

      if (ids.contains(config.id)) {
        errors.add('Duplicate ID found: ${config.id}');
      }
      ids.add(config.id);

      if (entrypoints.contains(config.entrypoint)) {
        warnings.add(
            'Duplicate entrypoint found: ${config.entrypoint} (used by ${config.id})');
      }
      entrypoints.add(config.entrypoint);

      if (libraries.contains(config.library)) {
        warnings.add(
            'Duplicate library found: ${config.library} (used by ${config.id})');
      }
      libraries.add(config.library);
    }

    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
    );
  }

  Future<ValidationResult> validateShellAppConfig(
    Map<String, dynamic> shellConfig,
    List<MiniAppConfig> availableConfigs,
  ) async {
    final errors = <String>[];
    final warnings = <String>[];

    if (!shellConfig.containsKey('mini_apps')) {
      errors.add('Missing "mini_apps" key in config');
      return ValidationResult(
          isValid: false, errors: errors, warnings: warnings);
    }

    final miniAppIds = (shellConfig['mini_apps'] as List).cast<String>();
    if (miniAppIds.isEmpty) {
      warnings.add('No mini apps configured');
    }

    final availableIds = availableConfigs.map((c) => c.id).toSet();
    for (final id in miniAppIds) {
      if (!availableIds.contains(id)) {
        errors.add('Mini app not found in registry: $id');
      }
    }

    final seen = <String>{};
    for (final id in miniAppIds) {
      if (seen.contains(id)) {
        errors.add('Duplicate mini app in shell config: $id');
      }
      seen.add(id);
    }

    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
    );
  }
}

class ValidationResult {
  final bool isValid;
  final List<String> errors;
  final List<String> warnings;

  ValidationResult({
    required this.isValid,
    required this.errors,
    required this.warnings,
  });

  void printResult() {
    if (errors.isNotEmpty) {
      print('\n❌ ERRORS:');
      for (final error in errors) {
        print('  $error');
      }
    }

    if (warnings.isNotEmpty) {
      print('\n⚠️  WARNINGS:');
      for (final warning in warnings) {
        print('  $warning');
      }
    }

    if (isValid && errors.isEmpty && warnings.isEmpty) {
      print('\n✅ All validations passed!');
    }
  }
}
