# MON · Báo cáo triển khai Module 02

**Authentication & Onboarding · 0.2.0+2 · 15/12/2026**

Đã hoàn thành mã nguồn và kiểm thử tự động trong phạm vi Module 02. Còn chờ kiểm thử trên thiết bị và dự án Firebase phát triển riêng. Dừng tại Checkpoint 02.

## Kết quả

- AUTH-01 đến AUTH-03 gồm kiểm tra phiên, ba trang giới thiệu có thể bỏ qua và lựa chọn tiếng Việt hoặc tiếng Anh.
- AUTH-04 đến AUTH-07 gồm đăng nhập, đăng ký, xem và đồng ý điều khoản thử nghiệm, gửi lại email xác minh sau 60 giây và yêu cầu đặt lại mật khẩu.
- AUTH-08 tạo tên hiển thị, username duy nhất và biểu tượng hồ sơ. Firestore ghi hồ sơ và chỉ mục username trong cùng giao dịch. Quy tắc máy chủ yêu cầu xác minh email và cấm ghi đè tên đã có.
- AUTH-09 tra cứu chính xác username. AUTH-10 hướng dẫn thêm widget và cho phép để sau. Cả hai bước đều có thể bỏ qua.
- Đăng nhập lại với hồ sơ hợp lệ vào thẳng Home. Tab Cá nhân hiển thị hồ sơ thật của phiên. Đăng xuất hủy trạng thái phiên và ngăn quay lại các màn hình riêng tư.
- Đã tạo cấu trúc Android/iOS, cập nhật Material UI, Cupertino UI, khóa phụ thuộc và bổ sung hướng dẫn chạy trong README.

## Kiểm tra ngày bàn giao

| Nội dung | Kết quả |
|---|---|
| Flutter 3.50.3, Dart 3.14.3 | Đã chạy bằng SDK tạm trên Windows |
| flutter pub get và flutter analyze | Lấy được các gói, không có vấn đề phân tích |
| flutter test | 19/19 đạt. Gồm 7 ca kế thừa và 12 ca mới |
| Firebase CLI 13.35.1, Auth và Firestore Emulator | 32/32 phản hồi HTTP đúng kỳ vọng, kể cả các yêu cầu phải bị từ chối |
| Build APK debug | Đã thử, dừng do thiếu Android SDK |
| Thiết bị Android, iOS và Firebase thật | Chưa kiểm thử |

Kiểm thử Flutter dùng lớp FakeAccounts chỉ có trong test. Kiểm tra Firebase dùng script HTTP độc lập với hai tài khoản thử cục bộ. Hai bộ này chưa kiểm tra toàn bộ đường đi từ ứng dụng Flutter qua plugin native đến Firebase trên thiết bị.

## Giới hạn nghiệm thu

Chưa có cấu hình dự án Firebase thật hoặc nội dung điều khoản chính thức. Chỉ dùng dữ liệu thử. Phương thức đăng nhập là email và mật khẩu. Không tích hợp Google hay Apple. Avatar dùng biểu tượng có sẵn. Chưa có tải ảnh, QR, lời mời kết bạn, widget gốc, chỉnh sửa hồ sơ hay luồng xóa tài khoản. Font hệ thống và cài đặt giao diện theo phiên được giữ như Module 01. Màn hình camera và dữ liệu ảnh vẫn ở mức giao diện nền.

## Kiểm tra thủ công còn lại

1. Chạy app trên Android Emulator theo README. Kiểm tra bàn phím, phóng to chữ, giao diện sáng/tối và chuyển ngôn ngữ.
2. Đăng ký bằng email thử, mở liên kết xác minh, quay lại ứng dụng. Kiểm tra tạo hồ sơ, tra username và bỏ qua bước widget.
3. Đóng hẳn rồi mở lại, kiểm tra khôi phục phiên. Đăng xuất và kiểm tra nút Back. Đăng nhập bằng tài khoản khác và thử lấy lại username đã dùng.
4. Thử đặt lại mật khẩu qua liên kết. Kiểm tra lại các bước với dự án Firebase phát triển đã cấu hình, sau đó kiểm tra trên iOS.

Chưa triển khai Module 03.
