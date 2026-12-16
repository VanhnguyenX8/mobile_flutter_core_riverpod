// Hook PreToolUse của Claude Code (xem .claude/settings.json).
//
// Chặn Edit/Write vào file sinh tự động hoặc chứa secret. Claude Code gửi
// JSON của lời gọi tool qua stdin; exit code 2 chặn lời gọi và đưa stderr
// lại cho Claude để nó sửa đúng chỗ (file nguồn, ARB, .env.example...).
import 'dart:convert';
import 'dart:io';

const _generatedSuffixes = [
  '.g.dart',
  '.freezed.dart',
  '.gr.dart',
  '.mocks.dart',
  '.steps.dart',
];

Future<void> main() async {
  final input = await stdin.transform(utf8.decoder).join();
  final Object? json;
  try {
    json = jsonDecode(input);
  } on FormatException {
    return; // Không đọc được input thì không chặn.
  }
  if (json is! Map<String, dynamic>) return;
  final toolInput = json['tool_input'];
  if (toolInput is! Map<String, dynamic>) return;
  final rawPath = toolInput['file_path'];
  if (rawPath is! String || rawPath.isEmpty) return;

  final path = rawPath.replaceAll(r'\', '/');
  final name = path.split('/').last;
  final reason = _blockReason(path, name);
  if (reason == null) return;

  stderr.writeln('Không sửa trực tiếp "$rawPath": $reason');
  exit(2);
}

String? _blockReason(String path, String name) {
  if (_generatedSuffixes.any(name.endsWith)) {
    return 'file sinh bởi build_runner/drift. Sửa file nguồn rồi chạy '
        '`dart run build_runner build`.';
  }
  if (path.contains('/lib/l10n/gen/')) {
    return 'file sinh bởi gen-l10n. Sửa lib/l10n/arb/app_*.arb rồi chạy '
        '`flutter gen-l10n`.';
  }
  if (path.contains('/drift_schemas/')) {
    return 'schema snapshot của drift. Chạy '
        '`dart run drift_dev make-migrations` để sinh lại.';
  }
  if (name.startsWith('.env') && name != '.env.example') {
    return 'file chứa secret (gitignored). Chỉ sửa .env.example; giá trị '
        'thật do người dùng tự điền.';
  }
  if (name == 'key.properties' ||
      name.endsWith('.jks') ||
      name.endsWith('.keystore')) {
    return 'thông tin ký release, không được sửa hoặc tạo.';
  }
  return null;
}
