// Hook PostToolUse của Claude Code (xem .claude/settings.json).
//
// Chạy `dart format` cho file .dart vừa được Edit/Write, để code Claude viết
// luôn đúng format của repo. Không bao giờ chặn: lỗi format (thường do code
// chưa biên dịch được) để `flutter analyze` báo sau.
import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final input = await stdin.transform(utf8.decoder).join();
  final Object? json;
  try {
    json = jsonDecode(input);
  } on FormatException {
    return;
  }
  if (json is! Map<String, dynamic>) return;
  final toolInput = json['tool_input'];
  if (toolInput is! Map<String, dynamic>) return;
  final path = toolInput['file_path'];
  if (path is! String || !path.endsWith('.dart')) return;
  if (!File(path).existsSync()) return;

  await Process.run('dart', ['format', path], runInShell: true);
}
