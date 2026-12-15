# MON — Moments of Mine

**Module 01 · Foundation & Navigation · 0.1.0+1**

> Gần nhau hơn qua từng khoảnh khắc.

Mã nguồn Flutter cho iOS/Android, dựa trên đặc tả MON v0.1 ngày 15/12/2026.
Đây là **development preview**, không phải ứng dụng đã đăng nhập hay gửi ảnh.
Không cần Firebase, API key hoặc dữ liệu người dùng để mở module này.

## Bắt đầu (Windows / Android)

Yêu cầu Flutter 3.27 trở lên (Dart 3.6 trở lên), Android SDK, thiết bị Android hoặc emulator. Cài Flutter theo tài liệu chính thức và kiểm tra `flutter doctor`.

Giải nén ZIP, mở PowerShell trong thư mục `MON_module_01` rồi chạy:

```powershell
flutter doctor
powershell -ExecutionPolicy Bypass -File .\scripts\setup_native.ps1
flutter analyze
flutter test
flutter devices
flutter run
```

`setup_native.ps1` tạo Android/iOS scaffold trong thư mục tạm bằng SDK của máy,
chỉ chép các thư mục native còn thiếu và `.metadata`, không ghi đè `lib`,
`test` hay `pubspec.yaml`. Script sẽ gọi `flutter pub get`.

## Linux / macOS

```bash
bash scripts/setup_native.sh
flutter analyze
flutter test
flutter devices
flutter run
```

Muốn chạy iOS trên thiết bị/simulator cần macOS và Xcode; cấu hình signing
cho thiết bị thật nếu cần. `app.momentsmine.mon` là định danh kỹ thuật tạm,
chưa đăng ký hoặc dùng để phát hành.

## Nội dung module

- Design tokens + Material 3 light/dark theme, màu kem/tím/mint từ PRD.
- App shell gồm Home, Circles, Camera (mở route riêng), Memories, Profile.
- Home filter và trạng thái rỗng thật; không giả dữ liệu người dùng.
- Profile mở Settings, cho phép đổi tiếng Việt/English và sáng/tối/hệ thống.
- Điều hướng camera trả về đúng tab trước đó; không xin quyền camera.
- Cấu trúc feature-first, route constants, component tái sử dụng.
- 7 ca kiểm thử Dart/Flutter đã viết, chưa thực thi trong sandbox.

## Cấu trúc

```text
lib/
  main.dart
  app/                    # app, route, session settings
  core/
    design/               # tokens và theme
    l10n/                 # VI/EN
    widgets/              # page, card
  features/
    shell/
    home/
    circles/
    camera/
    memories/
    profile/
    settings/
test/
scripts/
docs/
```

## Hạn chế và điểm dừng

- Flutter/Dart SDK và Android SDK không có trong môi trường tạo mã; không
  thể chạy `flutter analyze`, `flutter test`, `flutter run`, build APK.
- Native scaffold sinh khi chạy setup trên máy có SDK; ZIP chưa phải APK.
- Chưa có font Be Vietnam Pro được cấp phép/đóng gói, dùng font hệ thống.
- Settings có hiệu lực trong phiên; chưa lưu lâu dài.
- Các module Authentication, Friends/Circles, Camera, gửi ảnh, Widget,
  Firebase, quyền riêng tư backend và V2/V3 chưa được triển khai.
- App shell đang mở trực tiếp để xem nền tảng. Module Authentication phải
  bổ sung auth gate trước khi có bất kỳ nội dung thật nào.

Xem `docs/MODULE_01_REPORT.md`, `docs/DECISIONS.md`, `docs/ROUTES.md`.
Không bắt đầu Module 02 cho đến khi có chỉ đạo tiếp theo của Product Owner.
