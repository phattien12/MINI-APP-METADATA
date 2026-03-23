## 📝 **CREATE FILE: MINI_APP_DEVELOPER_GUIDE.md**

```markdown
# Mini App Developer Guide

> Hướng dẫn dành cho developers đăng ký mini app vào hệ thống

---

## 🎯 Quick Start (5 phút)

### 1️⃣ Tạo config file

```bash
cd mini_app_metadata
dart run :generator create <your_app_id>
```

**Example:**
```bash
dart run :generator create payment
# ✅ Created config: configs/payment.yaml
```

### 2️⃣ Điền thông tin vào config

```yaml
# configs/payment.yaml
id: payment
displayName: Payment App
entrypoint: payment
library: package:payment_app/entry.dart
```

### 3️⃣ Tạo entry point trong mini app

```dart
// packages/payment_app/lib/entry.dart

import 'package:flutter/material.dart';

@pragma('vm:entry-point')  // ← BẮT BUỘC
void payment() {            // ← Tên phải khớp với config
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PaymentApp());
}

class PaymentApp extends StatelessWidget {
  const PaymentApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Payment',
      home: PaymentScreen(),
    );
  }
}
```

### 4️⃣ Validate config

```bash
cd mini_app_metadata
dart run :generator validate

# ✅ All validations passed!
```

---

## 📋 Config Format

### Required Fields

| Field | Description | Example | Rules |
|-------|-------------|---------|-------|
| `id` | Unique identifier | `payment` | Lowercase, alphanumeric, underscores only |
| `displayName` | Name shown to users | `Payment App` | Any readable text |
| `entrypoint` | Entry function name | `payment` | Valid Dart identifier |
| `library` | Package path to entry.dart | `package:payment_app/entry.dart` | Must start with `package:` and end with `.dart` |

### Complete Example

```yaml
id: payment
displayName: Payment App
entrypoint: payment
library: package:payment_app/entry.dart
```

---

## ✅ Checklist - Verify Your Config

Trước khi commit, check list này:

### Config File (`configs/your_app.yaml`)
- [ ] File tên đúng format: `<id>.yaml`
- [ ] `id` là lowercase, không có khoảng trắng
- [ ] `displayName` dễ đọc, có ý nghĩa
- [ ] `entrypoint` khớp với function name trong code
- [ ] `library` path chính xác

### Entry Point File (`packages/your_app/lib/entry.dart`)
- [ ] File `entry.dart` tồn tại
- [ ] Function có `@pragma('vm:entry-point')`
- [ ] Function name khớp với config `entrypoint`
- [ ] Function KHÔNG có parameters
- [ ] Function gọi `WidgetsFlutterBinding.ensureInitialized()`
- [ ] Function gọi `runApp()`

### Package Structure
- [ ] Package nằm trong `packages/` directory
- [ ] `pubspec.yaml` configured correctly
- [ ] Package name khớp với path trong config

### Validation
- [ ] Run `dart run mini_app_metadata:generator validate` - PASSED
- [ ] Run `flutter analyze` trong package - NO ERRORS

---

## 📐 Naming Conventions

### ID (trong config)

**Format:** `lowercase_with_underscores`

✅ **Good:**
- `payment`
- `money_transfer`
- `loan_application`

❌ **Bad:**
- `Payment` (uppercase)
- `payment-app` (dashes)
- `paymentApp` (camelCase)
- `payment_app_v2` (avoid versions)

### Display Name

**Format:** `Human Readable Text`

✅ **Good:**
- `Payment`
- `Money Transfer`
- `Loan Application`

❌ **Bad:**
- `payment` (too technical)
- `PAYMENT` (all caps)
- `Payment App V2` (avoid technical suffixes)

### Entry Point Function

**Format:** `camelCase` or `lowercase`

✅ **Good:**
```dart
@pragma('vm:entry-point')
void payment() { ... }

@pragma('vm:entry-point')
void moneyTransfer() { ... }

@pragma('vm:entry-point')
void loanApplication() { ... }
```

❌ **Bad:**
```dart
void Payment() { ... }           // PascalCase
void money_transfer() { ... }    // snake_case
void payment-app() { ... }       // Invalid Dart
```

### Package Name & Library Path

**Format:** `<id>_app`

✅ **Good:**
```yaml
id: payment
library: package:payment_app/entry.dart

id: money_transfer
library: package:money_transfer_app/entry.dart
```

❌ **Bad:**
```yaml
id: payment
library: package:payment/entry.dart  # Missing _app suffix

id: payment
library: package:paymentapp/entry.dart  # No separator
```

---

## 🎨 Examples

### Example 1: Simple App

```yaml
# configs/profile.yaml
id: profile
displayName: User Profile
entrypoint: profile
library: package:profile_app/entry.dart
```

```dart
// packages/profile_app/lib/entry.dart
import 'package:flutter/material.dart';

@pragma('vm:entry-point')
void profile() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProfileApp());
}

class ProfileApp extends StatelessWidget {
  const ProfileApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: const Center(child: Text('User Profile')),
      ),
    );
  }
}
```

### Example 2: Multi-Word Name

```yaml
# configs/money_transfer.yaml
id: money_transfer
displayName: Money Transfer
entrypoint: moneyTransfer
library: package:money_transfer_app/entry.dart
```

```dart
// packages/money_transfer_app/lib/entry.dart
import 'package:flutter/material.dart';

@pragma('vm:entry-point')
void moneyTransfer() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MoneyTransferApp());
}

class MoneyTransferApp extends StatelessWidget {
  const MoneyTransferApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Money Transfer',
      home: TransferScreen(),
    );
  }
}
```

### Example 3: Complex App

```yaml
# configs/loan_application.yaml
id: loan_application
displayName: Loan Application
entrypoint: loanApplication
library: package:loan_application_app/entry.dart
```

```dart
// packages/loan_application_app/lib/entry.dart
import 'package:flutter/material.dart';
import 'screens/loan_home_screen.dart';

@pragma('vm:entry-point')
void loanApplication() {
  WidgetsFlutterBinding.ensureInitialized();
  
  print('🎯 LOAN APPLICATION ENTRY POINT CALLED');
  
  runApp(const LoanApp());
}

class LoanApp extends StatelessWidget {
  const LoanApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Loan Application',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const LoanHomeScreen(),
    );
  }
}
```

---

## ❌ Common Mistakes

### 1. Missing `@pragma` Annotation

❌ **Wrong:**
```dart
void payment() {  // Sẽ bị tree-shake!
  runApp(PaymentApp());
}
```

✅ **Correct:**
```dart
@pragma('vm:entry-point')
void payment() {
  runApp(PaymentApp());
}
```

### 2. Function Name Mismatch

❌ **Wrong:**
```yaml
# Config
entrypoint: payment
```
```dart
// Code
@pragma('vm:entry-point')
void paymentEntry() {  // ← Tên khác!
  ...
}
```

✅ **Correct:**
```yaml
entrypoint: payment
```
```dart
@pragma('vm:entry-point')
void payment() {  // ← Khớp với config
  ...
}
```

### 3. Entry Point with Parameters

❌ **Wrong:**
```dart
@pragma('vm:entry-point')
void payment(Map<String, dynamic> params) {  // Native không thể call!
  runApp(PaymentApp());
}
```

✅ **Correct:**
```dart
@pragma('vm:entry-point')
void payment() {  // No parameters
  runApp(PaymentApp());
}
```

### 4. Forgot `WidgetsFlutterBinding.ensureInitialized()`

❌ **Wrong:**
```dart
@pragma('vm:entry-point')
void payment() {
  runApp(PaymentApp());  // Có thể crash!
}
```

✅ **Correct:**
```dart
@pragma('vm:entry-point')
void payment() {
  WidgetsFlutterBinding.ensureInitialized();  // ← BẮT BUỘC
  runApp(PaymentApp());
}
```

### 5. Wrong Package Path

❌ **Wrong:**
```yaml
library: package:payment/entry.dart        # Thiếu _app
library: package:payment_app/lib/entry.dart  # Không cần /lib/
library: payment_app/entry.dart             # Thiếu package:
```

✅ **Correct:**
```yaml
library: package:payment_app/entry.dart
```

### 6. Invalid ID Format

❌ **Wrong:**
```yaml
id: Payment          # Uppercase
id: payment-app      # Dashes
id: paymentApp       # camelCase
id: payment app      # Spaces
```

✅ **Correct:**
```yaml
id: payment
id: payment_v2       # OK if really need version
id: money_transfer   # OK for multi-word
```

---

## 🔧 Troubleshooting

### Problem: "Config not found for mini app: xxx"

**Cause:** Config file không tồn tại hoặc tên sai

**Solution:**
```bash
# Check file tồn tại
ls mini_app_metadata/configs/xxx.yaml

# Tên file phải khớp với ID
# ID: payment → File: payment.yaml
```

### Problem: "Duplicate ID found: xxx"

**Cause:** Có 2 config files với cùng ID

**Solution:**
```bash
# Find duplicate
cd mini_app_metadata/configs
grep -r "id: payment" .

# Đổi tên 1 trong 2 files
```

### Problem: "entrypoint must be valid Dart identifier"

**Cause:** Entry point name không hợp lệ

**Solution:**
```yaml
# ❌ Wrong
entrypoint: payment-app
entrypoint: payment.app
entrypoint: 2payment

# ✅ Correct
entrypoint: payment
entrypoint: paymentApp
entrypoint: payment_v2  # OK but not recommended
```

### Problem: "library must start with 'package:'"

**Cause:** Library path format sai

**Solution:**
```yaml
# ❌ Wrong
library: payment_app/entry.dart
library: lib/entry.dart

# ✅ Correct
library: package:payment_app/entry.dart
```

### Problem: Entry point không được gọi

**Possible causes:**

1. Thiếu `@pragma('vm:entry-point')`
2. Function name không khớp config
3. Shell app chưa generate code
4. Shell app chưa add dependency

**Debug steps:**
```bash
# 1. Validate config
cd mini_app_metadata
dart run :generator validate

# 2. Check shell app đã generate chưa
cd ../shell_app
ls lib/generated/

# 3. Check pubspec.yaml có dependency
grep "payment_app" pubspec.yaml

# 4. Re-generate
dart run mini_app_metadata:generator generate .
flutter pub get
```

---

## 🚀 Integration Workflow

### Your Team's Workflow

```
1. Developer tạo mini app package
   └─ packages/your_app/

2. Developer tạo entry.dart với @pragma
   └─ packages/your_app/lib/entry.dart

3. Developer tạo config
   └─ mini_app_metadata/configs/your_app.yaml

4. Developer validate
   └─ dart run mini_app_metadata:generator validate

5. Developer commit & push
   └─ git add . && git commit && git push

6. Platform team review & merge

7. Shell app teams update
   └─ Add "your_app" to mini_apps.yaml
   └─ Run generator
   └─ Build app
```

---

## 📞 Support

### Need Help?

1. **Validation errors:** Run `dart run mini_app_metadata:generator validate --verbose`
2. **Config questions:** Check this guide first
3. **Technical issues:** Contact Platform Team
4. **Slack:** #mini-apps-support (if available)

### Useful Commands

```bash
# Create new config template
dart run mini_app_metadata:generator create <id>

# Validate all configs
dart run mini_app_metadata:generator validate

# List all registered mini apps
dart run mini_app_metadata:generator list

# Test in shell app
cd shell_app
dart run mini_app_metadata:generator generate .
flutter run
```

---

## 📚 Additional Resources

- **Main README:** [../README.md](../README.md)
- **Shell App Integration:** Contact platform team
- **Architecture Overview:** [Link to architecture docs]

---

## ✨ Best Practices

### DO ✅

- ✅ Keep config simple (only 4 required fields)
- ✅ Use descriptive display names
- ✅ Follow naming conventions
- ✅ Test entry point works: `flutter run` trong package
- ✅ Run validator before commit
- ✅ Keep entry.dart file small (bootstrap only)
- ✅ Add logging to debug: `print('🎯 ENTRY POINT CALLED')`

### DON'T ❌

- ❌ Add extra fields to config (chỉ 4 fields thôi)
- ❌ Use uppercase in ID
- ❌ Forget `@pragma('vm:entry-point')`
- ❌ Add parameters to entry function
- ❌ Put business logic in entry point
- ❌ Commit without running validator
- ❌ Use special characters in IDs

---

## 📝 Template

Copy-paste template này để tạo mini app mới:

### Config Template
```yaml
id: your_app_id
displayName: Your App Name
entrypoint: yourAppId
library: package:your_app_id_app/entry.dart
```

### Entry Point Template
```dart
// packages/your_app_id_app/lib/entry.dart

import 'package:flutter/material.dart';

@pragma('vm:entry-point')
void yourAppId() {
  WidgetsFlutterBinding.ensureInitialized();
  
  print('═══════════════════════════════════════');
  print('🎯 YOUR APP ENTRY POINT CALLED');
  print('═══════════════════════════════════════');
  
  runApp(const YourApp());
}

class YourApp extends StatelessWidget {
  const YourApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Your App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: YourHomeScreen(),
    );
  }
}

class YourHomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your App'),
      ),
      body: Center(
        child: Text('Your App Content'),
      ),
    );
  }
}
```