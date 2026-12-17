# Làm việc với Claude Code

Repo có sẵn cấu hình để Claude Code viết code theo đúng kiến trúc và quy ước của dự án.

| Thành phần | Vị trí | Tác dụng |
| --- | --- | --- |
| Bộ nhớ dự án | `CLAUDE.md` | Lệnh, cú pháp Dart 3.13, quy tắc kiến trúc, những điều cấm. Claude đọc mỗi phiên |
| Rule theo thư mục | `.claude/rules/*.md` | Chỉ nạp khi làm việc với file khớp `paths` (domain, data, presentation, test, l10n, database, comment) |
| Skill | `.claude/skills/*/SKILL.md` | Quy trình nhiều bước, gọi bằng `/tên` hoặc Claude tự dùng khi phù hợp |
| Subagent | `.claude/agents/*.md` | Agent chuyên trách, chạy trong context riêng |
| Output style | `.claude/output-styles/*.md` | Đổi cách Claude trình bày (`/output-style`) |
| Hook + quyền | `.claude/settings.json` | Chặn sửa file sinh tự động/secret, tự `dart format`, cho phép sẵn lệnh an toàn |
| MCP | `.mcp.json` | Dart MCP server (`dart mcp-server`): analyzer, chạy test, tìm package pub.dev |

## Skill
| Lệnh | Khi nào |
| --- | --- |
| `/verify [build]` | Sau khi sửa code: codegen → l10n → format → analyze → test (→ build APK) |
| `/new-feature <tên>` | Tạo feature đủ 3 layer, route, l10n, test |
| `/add-endpoint <feature> <METHOD /path>` | Thêm API vào feature có sẵn |
| `/add-translation <key> <nội dung>` | Thêm chuỗi en + vi |
| `/db-migration <mô tả>` | Đổi schema Drift có migration và test |
| `/add-notification-type <type> <màn>` | Deep link mới từ notification |
| `/finish-task` | Chốt thay đổi: verify → review → docs → commit message (chỉ chạy khi gọi) |

## Subagent
- `architecture-reviewer`: review thay đổi theo kiến trúc. Chỉ đọc, không sửa.
- `test-writer`: viết test theo quy ước của repo và chạy tới khi pass.
- `build-doctor`: chẩn đoán lỗi build_runner/Gradle/pub, có bảng các lỗi đã gặp ở repo.

Gọi bằng câu như: "dùng architecture-reviewer review feature orders".

## Output style
- **Báo cáo phase**: làm theo phase, cuối mỗi phase báo cáo và chờ xác nhận.
- **Mentor Flutter**: vừa làm vừa giải thích, dành cho người mới.

Chọn bằng `/output-style`.

## Hook
- `tool/claude/protect_files.dart` (PreToolUse): chặn Edit/Write vào `*.g.dart`,
  `*.freezed.dart`, `lib/l10n/gen/`, `drift_schemas/`, `.env.*` (trừ `.env.example`), keystore.
- `tool/claude/format_dart.dart` (PostToolUse): `dart format` file `.dart` vừa sửa.
- `tool/claude/guard_shell.dart` (PreToolUse, Bash/PowerShell): chặn lệnh đọc `.env.*`/keystore,
  `rm -rf`, `Remove-Item -Recurse`, `git push --force`, `git reset --hard`, `git clean -f`,
  `--no-verify`. Bổ sung cho `permissions.deny` (deny không chặn `cat .env.prod` qua shell).

Hook viết bằng Dart nên chạy được trên cả Windows và macOS. Cần `dart` có trong `PATH`.

## Cấu hình cá nhân
`CLAUDE.local.md` và `.claude/settings.local.json` đã có trong `.gitignore`. Dùng cho sở thích
riêng (ngôn ngữ trả lời, quyền thêm), không ảnh hưởng tới team.

## Sửa cấu hình
Quy ước đổi thì cập nhật `CLAUDE.md` hoặc rule tương ứng trong cùng PR với code. Giữ `CLAUDE.md`
ngắn: chi tiết đặt vào rule có `paths` hoặc vào `docs/`.
