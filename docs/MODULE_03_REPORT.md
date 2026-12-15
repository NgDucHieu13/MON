# MON · Module 03 · Hồ sơ và tài khoản

**0.3.0+3 · 15/12/2026 · Checkpoint 03**

Module 03 bổ sung chức năng vào dự án Flutter đã gộp Module 01 và 02. Mở tab Cá nhân sau khi đăng nhập và tạo hồ sơ.

| Mục | Chức năng đã triển khai |
|---|---|
| PRO-01/02 · Hồ sơ | Xem và sửa tên, username, ảnh hoặc biểu tượng. Kiểm tra tên trùng, giữ tab khi lưu, hỏi trước khi bỏ thay đổi |
| PRO-08/12 · Cài đặt | Lưu tiếng Việt hoặc English và giao diện sáng, tối hoặc theo hệ thống trên máy |
| PRO-13 · Quản lý tài khoản | Xem email đã xác minh, đổi mật khẩu, đăng xuất, gửi hoặc hủy yêu cầu xóa |
| Firestore | Từ chối đọc hồ sơ người khác, cập nhật chỉ mục tên đồng thời với hồ sơ, giới hạn truy cập yêu cầu xóa |

## Kết quả kiểm thử

- Flutter 3.50.3 và Dart 3.14.3 trên Windows. Phân tích tĩnh không phát hiện vấn đề.
- 32/32 kiểm thử Flutter đạt, gồm 19 ca hồi quy và 13 ca Module 03. Kiểm tra cả cắt ảnh, tên trùng, xung đột cập nhật, mất mạng, xác thực lại, hủy yêu cầu xóa, khôi phục tùy chọn và màn hình nhỏ với chữ lớn.
- 59/59 phản hồi HTTP từ Firebase Auth và Firestore Emulator đúng kỳ vọng. Có kiểm tra cả thao tác được phép và bị từ chối. Flutter dùng FakeAccounts trong test. Script HTTP chạy độc lập với plugin native.
- Xem README để chạy lại các lệnh và cấu hình Firebase. Cần dùng firestore.rules của phiên bản này.

## Giới hạn trước khi phát hành

Yêu cầu xóa được ghi ở trạng thái chờ xử lý, chưa có tác vụ quản trị xóa dữ liệu hay tài khoản. Khi đổi username, tên cũ được giải phóng ngay. Ảnh hồ sơ chỉ lưu bản PNG thu nhỏ 160 × 160 trong hồ sơ riêng tư. Nên thử thêm chọn ảnh từ thư viện hệ điều hành, từ chối quyền, đổi mật khẩu và đăng nhập lại trên Android và iOS với một dự án Firebase phát triển.

Chưa có Android SDK trên máy để build APK, chưa chạy trên thiết bị hoặc Firebase thật. Chưa triển khai chức năng kết bạn, Circles hoặc Module 04.
