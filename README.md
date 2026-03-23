# mini_app_metadata

Metadata registry for mini apps - Single source of truth.

## Structure

```
mini_app_metadata/
├── configs/          # YAML config for each mini app
├── lib/              # Models and generator code
└── bin/              # CLI tool
```

## Config Format

Each mini app must have a YAML file in `configs/`:

```yaml
id: payment                              # Unique ID (lowercase, underscores)
displayName: Payment App                 # Display name
entrypoint: payment                      # Entry point function name
library: package:payment_app/entry.dart  # Package path
```

## CLI Commands

### Generate code for shell app
```bash
dart run mini_app_metadata:generator generate <shell_app_path>
```

### Validate all configs
```bash
dart run mini_app_metadata:generator validate
```

### List all mini apps
```bash
dart run mini_app_metadata:generator list
```

### Create new config template
```bash
dart run mini_app_metadata:generator create <id>
```

## Usage in Shell App

1. Create `mini_apps.yaml`:
```yaml
mini_apps:
  - payment
  - fintech
  - loan
```

2. Run generator:
```bash
dart run mini_app_metadata:generator generate .
```

3. Import generated files:
```dart
import 'generated/mini_app_imports.g.dart';
import 'generated/mini_app_registry.g.dart';

void main() {
  assert(() {
    ensureMiniAppsNotTreeShaken();
    return true;
  }());
  
  runApp(MyApp());
}
```
