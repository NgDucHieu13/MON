# MON Demo cho iPhone · 0.6.0+6

Đây là mã nguồn Flutter chạy cục bộ. Gói này chưa chứa IPA. Bản Demo có tên **MON Demo**, định danh `app.momentsmine.mon.demo`, mục tiêu iOS 15.0 trở lên. Ứng dụng dùng dữ liệu mẫu trong bộ nhớ và không kết nối Firebase. GitHub Actions tạo IPA chưa ký khi nhánh demo cập nhật mã nguồn. Có thể tải tệp trong phần Artifacts của lần chạy thành công.

## Tạo IPA trên máy Mac

Cần Xcode đầy đủ với bộ công cụ iOS và Flutter. Mã Dart đã được kiểm tra với Flutter 3.50.3 và Dart 3.14.3 trên Windows. Tham khảo [cài đặt Flutter cho iOS](https://docs.flutter.dev/platform-integration/ios/setup) và [hướng dẫn build iOS](https://docs.flutter.dev/deployment/ios). Lần đầu chạy có thể cần Internet để tải thư viện.

Giải nén và mở Terminal trong thư mục `MON_Demo_iOS` chứa `pubspec.yaml`. Chạy hai lệnh sau.

```sh
flutter doctor -v
bash scripts/build_demo_ios.sh
```

Script chạy phân tích và kiểm thử, biên dịch bản release cho iPhone, kiểm tra kiến trúc arm64 và đóng gói thư mục Payload. Khi thành công, kết quả nằm ở `build/demo/MON_Demo_v0.6.0.ipa` và tệp đối chiếu SHA-256 bên cạnh. Script không đăng mã hoặc tải IPA lên dịch vụ nào. Nếu gặp lỗi, xem bước đầu tiên báo lỗi trong Terminal.

**IPA chưa ký cần được ký cho thiết bị trước khi cài.** Chức năng đóng gói và cài trên iPhone chưa được kiểm thử bằng Xcode.

## Chạy thử trực tiếp bằng Xcode

Nếu chỉ cần thử trên iPhone cá nhân, có thể chạy trực tiếp với Xcode. Trong thư mục dự án, chạy `flutter pub get`, kết nối iPhone, mở `ios/Runner.xcworkspace` và chọn target **Runner → Signing & Capabilities**. Chọn Team của bạn và bật ký tự động. Nếu định danh đã được đăng ký, chọn một định danh riêng. Chọn thiết bị và bấm Run. Dùng tài khoản miễn phí cần ký lại sau 7 ngày theo [hướng dẫn Apple](https://developer.apple.com/help/account/basics/about-your-developer-account).

## Trải nghiệm Demo

- Chọn **Vào bản demo**. Ứng dụng mở hồ sơ mẫu Minh Anh. Không cần email hoặc mật khẩu.
- Nhấn nút camera để chụp hoặc chọn ảnh trên máy. Chọn **Chỉnh sửa** để cắt, xoay, vẽ, thêm chữ và nhãn dán. Ảnh nháp chỉ tồn tại trong phiên.
- Vào **Cá nhân → Bạn bè**. Thử nhận lời mời từ Khánh Linh, hủy lời mời đã gửi cho Thu Hà hoặc tìm `@an_mon` để gửi lời mời mới.
- Kết bạn, chặn và báo cáo chỉ thay đổi dữ liệu mô phỏng. Không có đồng bộ giữa hai máy. Khi chọn chia sẻ liên kết, điện thoại mở giao diện chia sẻ của hệ thống.
- Đăng xuất hoặc đóng hẳn ứng dụng để đặt lại hồ sơ mẫu và danh sách bạn bè. Ngôn ngữ và chế độ sáng/tối được lưu trên thiết bị.
