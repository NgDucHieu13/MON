# MON · Moments of Mine

**Flutter · Android và iOS · 0.4.0+4**

Dự án gồm bốn module dùng chung một ứng dụng Flutter.

| Module | Chức năng | Báo cáo |
| --- | --- | --- |
| 01 · Foundation & Navigation | Giao diện sáng/tối, tiếng Việt/English, điều hướng 5 mục và cài đặt | [Module 01](docs/MODULE_01_REPORT.md) |
| 02 · Authentication & Onboarding | Giới thiệu, đăng ký, xác minh email, đăng nhập, khôi phục mật khẩu, tạo hồ sơ và quản lý phiên Firebase | [Module 02](docs/MODULE_02_REPORT.md) |
| 03 · Profile & Account | Chỉnh tên, username, avatar, đổi mật khẩu, gửi hoặc hủy yêu cầu xóa, lưu giao diện và ngôn ngữ | [Module 03](docs/MODULE_03_REPORT.md) |
| 04 · Camera & Gallery | Chụp ảnh, đổi camera, flash, chọn ảnh thư viện, xem trước và giữ bản nháp | [Module 04](docs/MODULE_04_REPORT.md) |

Sau khi xác minh email và tạo hồ sơ, chọn **Mở camera** ở Trang chủ hoặc chạm nút giữa thanh điều hướng. Dùng nút tròn ở giữa để chụp, nút trái để chọn ảnh, nút phải để đổi camera khi có cả hai ống kính. Có thể chọn ảnh từ thư viện khi từ chối quyền camera.

Chọn **Giữ bản nháp** để xem ảnh tại Trang chủ trong phiên hiện tại. Ảnh có thể được phóng to, chụp lại, thay thế hoặc bỏ. Mỗi phiên giữ tối đa một ảnh. Nếu muốn giữ ảnh lâu dài, lưu riêng bằng ứng dụng camera của thiết bị. Module 04 chưa hỗ trợ gửi ảnh hay lưu vào Memories.

## Kiểm tra trên máy phát triển

Từ tab **Cá nhân**, chọn **Chỉnh sửa hồ sơ** để đổi thông tin, hoặc **Quản lý tài khoản** để đổi mật khẩu và quản lý yêu cầu xóa. Chọn một biểu tượng để thay ảnh đã lưu. Khi đổi username, tên cũ được giải phóng ngay. Cần dùng bộ quy tắc Firestore của Module 03 để lưu thay đổi. Yêu cầu xóa chỉ ghi nhận nguyện vọng và vẫn có thể hủy trong khi chờ xử lý.

Mở PowerShell ở thư mục chứa `pubspec.yaml`. Bản kiểm thử dùng Flutter 3.50.3 và Dart 3.14.3. Phiên bản tối thiểu là Flutter 3.47 và Dart 3.13.
```powershell
flutter doctor
flutter pub get
flutter analyze
flutter test -r expanded
```

Bộ kiểm thử Flutter sử dụng tài khoản giả lập trong thư mục test. Không cần dự án Firebase để chạy các lệnh trên.

## Chạy thử Firebase cục bộ

Cần Node.js có fetch, Firebase CLI và Java tương thích. Lần kiểm tra này dùng CLI 13.35.1 và Java 17.

Chạy bộ kiểm tra HTTP độc lập. CLI tự khởi động rồi tắt trình giả lập. Dùng riêng project demo-mon, cổng 9099 và 8080. Script tạo hai tài khoản thử ngẫu nhiên.

```powershell
firebase.cmd emulators:exec --only auth,firestore --project demo-mon "node scripts/check_emulators.mjs"
```

Để thử giao diện với trình giả lập Firebase, chạy máy chủ trong cửa sổ thứ nhất.

```powershell
firebase.cmd emulators:start --only auth,firestore --project demo-mon
```

Trong cửa sổ thứ hai, sau khi cài Android SDK và mở Android Emulator, chạy ứng dụng debug. Dùng 10.0.2.2 cho Android Emulator hoặc 127.0.0.1 cho iOS Simulator trên macOS có Xcode. Khi thử xác minh hoặc quên mật khẩu, mở liên kết mà Auth Emulator in ra trên máy phát triển. Không có email thật nào được gửi trong chế độ này.

```powershell
flutter devices
flutter run --debug --dart-define=MON_EMULATOR_HOST=10.0.2.2
```

## Dùng dự án Firebase phát triển riêng

1. Dùng một dự án thử nghiệm riêng. Kiểm tra định danh tạm `app.momentsmine.mon` và bật Email/Password trong Firebase Authentication. Tạo cơ sở dữ liệu Cloud Firestore mặc định.
2. Theo [hướng dẫn cài đặt FlutterFire](https://firebase.google.com/docs/flutter/setup), chạy `flutterfire configure` cho Android/iOS. Cho phép tạo lại `lib/firebase_options.dart` thay tệp giữ chỗ. Không đưa khóa tài khoản dịch vụ vào ứng dụng.
3. Đối chiếu và hợp nhất `firestore.rules` với các quy tắc hiện có trước khi triển khai lên đúng dự án thử nghiệm. Bộ quy tắc này chỉ cấp quyền theo phạm vi hồ sơ, username và yêu cầu xóa của M03. Không ghi đè quy tắc của các tính năng khác.
4. Chạy `flutter run` không kèm biến trình giả lập. Nếu thiếu cấu hình, ứng dụng dừng ở thông báo cấu hình và không mở nội dung tài khoản.

Xem [báo cáo nghiệm thu](docs/MODULE_04_REPORT.md), [điều hướng](docs/ROUTES.md) và [quyết định kỹ thuật](docs/DECISIONS.md). Tài liệu Module 01 được giữ để tham chiếu lịch sử.
