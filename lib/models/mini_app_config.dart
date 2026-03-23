class MiniAppConfig {
  final String id;
  final String displayName;
  final String entrypoint;
  final String library;

  const MiniAppConfig({
    required this.id,
    required this.displayName,
    required this.entrypoint,
    required this.library,
  });

  factory MiniAppConfig.fromYaml(Map<String, dynamic> yaml) {
    return MiniAppConfig(
      id: yaml['id'] as String,
      displayName: yaml['displayName'] as String,
      entrypoint: yaml['entrypoint'] as String,
      library: yaml['library'] as String,
    );
  }

  Map<String, dynamic> toYaml() {
    return {
      'id': id,
      'displayName': displayName,
      'entrypoint': entrypoint,
      'library': library,
    };
  }

  List<String> validate() {
    final errors = <String>[];

    if (id.isEmpty) {
      errors.add('id cannot be empty');
    }
    if (!RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(id)) {
      errors.add('id must be lowercase alphanumeric with underscores: $id');
    }
    if (displayName.isEmpty) {
      errors.add('displayName cannot be empty');
    }
    if (entrypoint.isEmpty) {
      errors.add('entrypoint cannot be empty');
    }
    if (!RegExp(r'^[a-zA-Z_][a-zA-Z0-9_]*$').hasMatch(entrypoint)) {
      errors.add('entrypoint must be valid Dart identifier: $entrypoint');
    }
    if (library.isEmpty) {
      errors.add('library cannot be empty');
    }
    if (!library.startsWith('package:')) {
      errors.add('library must start with "package:": $library');
    }
    if (!library.endsWith('.dart')) {
      errors.add('library must end with ".dart": $library');
    }

    return errors;
  }

  @override
  String toString() {
    return 'MiniAppConfig(id: $id, displayName: $displayName, '
        'entrypoint: $entrypoint, library: $library)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MiniAppConfig && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
