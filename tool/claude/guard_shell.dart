// Hook PreToolUse của Claude Code cho Bash/PowerShell (xem .claude/settings.json).
//
// Chặn lệnh shell đọc secret, xoá đệ quy, phá lịch sử git hoặc bỏ qua git
// hook. Bổ sung cho `permissions.deny`: deny chỉ chặn tool Read, còn
// `cat .env.prod` qua Bash thì phải chặn ở đây. Regex chỉ bắt cách viết phổ
// biến, không chống được lách có chủ đích; đây là một lớp bảo vệ, không phải
// lớp duy nhất.
import 'dart:convert';
import 'dart:io';

final _rules = <(RegExp, String)>[
  (
    RegExp(r'\.env(\.(dev|staging|prod))?\b'),
    'file .env chứa secret. Chỉ dùng .env.example.',
  ),
  (
    RegExp(r'key\.properties|\.(jks|keystore)\b'),
    'thông tin ký release, không được đọc.',
  ),
  (
    RegExp(r'\brm\s+-[a-z]*(r[a-z]*f|f[a-z]*r)', caseSensitive: false),
    'xoá đệ quy. Xoá từng file cụ thể hoặc hỏi user.',
  ),
  (
    RegExp(r'Remove-Item\b.*-Recurse', caseSensitive: false),
    'xoá đệ quy. Xoá từng file cụ thể hoặc hỏi user.',
  ),
  (
    RegExp(r'git\s+push\b.*(--force\b|--force-with-lease\b|\s-f\b)'),
    'force push ghi đè lịch sử remote. Hỏi user trước.',
  ),
  (
    RegExp(r'git\s+reset\s+.*--hard'),
    'reset --hard làm mất thay đổi chưa commit. Hỏi user trước.',
  ),
  (
    RegExp(r'git\s+clean\s+-[a-z]*f'),
    'git clean -f xoá file chưa track. Hỏi user trước.',
  ),
  (RegExp(r'--no-verify\b'), 'không được bỏ qua git hook.'),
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
  final rawCommand = toolInput['command'];
  if (rawCommand is! String || rawCommand.isEmpty) return;

  // .env.example là file mẫu, được phép đọc: bỏ ra trước khi so khớp.
  final command = rawCommand.replaceAll('.env.example', '');
  for (final (pattern, reason) in _rules) {
    if (pattern.hasMatch(command)) {
      stderr.writeln('Chặn lệnh "$rawCommand": $reason');
      exit(2);
    }
  }
}
