# Quyết định triển khai và vấn đề còn mở

Nguồn yêu cầu: MON — Đặc tả sản phẩm & hệ thống màn hình, v0.1,
15/12/2026, đặc biệt trang 2–3, 7, 11–13.

## Quyết định tạm cho M01

- Tách Sprint 01 thành M01 Foundation, M02 Authentication/Onboarding,
  và phần hồ sơ tiếp theo để có điểm dừng báo cáo rõ.
- Dùng Flutter Material 3, không thêm framework state management ngoài
  SDK; `ChangeNotifier` chỉ điều phối theme và locale ở mức app.
- Default tiếng Việt, giao diện theo hệ thống; cài đặt chỉ trong phiên.
- Định danh native dự kiến `app.momentsmine.mon` chưa được duyệt.
- Không gắn backend giả, tài khoản mẫu hay ảnh riêng tư mẫu.
- Dùng font hệ thống cho nguồn code; Be Vietnam Pro còn chờ tài nguyên
  đúng giấy phép.
- Không đưa V2/V3 hoặc ý tưởng tùy chọn vào MVP.

## Chưa quyết định trước khi đi vào module liên quan

| Vấn đề | Cần chốt tại |
|---|---|
| Firebase project và môi trường dev/staging/prod | M02 |
| Định danh đăng nhập, xác minh email, Google/Apple | M02 |
| Quy tắc username, điều khoản, xóa tài khoản | M02 / Profile |
| Kết bạn, vai trò nhóm, giới hạn Circle, lịch sử thành viên mới/cũ | Friends/Circles |
| Chính sách giữ/xóa ảnh, kích thước media, retry, kiểm soát đối tượng nhận | Camera/Moments |
| Hạn lời mời Dual và quy tắc chia sẻ ảnh ghép | Dual |
| Cache khi logout/chặn/thu hồi quyền, tần suất widget | Widget/Security |
| Quy tắc xuất dữ liệu Wrapped, Wish List, On This Day | V2 (không làm trong MVP) |

Không có thông tin xác thực, secret, hoặc cấu hình Firebase được tạo.
Không dùng app preview để lưu dữ liệu thật.
