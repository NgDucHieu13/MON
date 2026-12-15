# MON · Module 04 · Camera & Gallery

**0.4.0+4 · 15/12/2026 · Checkpoint 04**

## Luồng sử dụng

Mở Camera từ thanh điều hướng hoặc Trang chủ. Trên thiết bị có camera, cho phép MON dùng camera. Chụp ảnh bằng nút tròn, đổi camera bằng nút bên phải, bật hoặc tắt flash ở phía trên khi có hỗ trợ. Để chọn ảnh có sẵn, dùng nút thư viện bên trái. Nếu không có camera hoặc quyền bị từ chối, ứng dụng cung cấp lựa chọn thư viện riêng.

Ở màn hình xem trước, dùng hai ngón tay để phóng to. Có thể chụp lại, chọn ảnh khác, đóng để quay về tab trước hoặc giữ ảnh nháp. Trang chủ hiển thị một ảnh riêng trong phiên. Khi có ảnh mới, MON hỏi trước khi thay bản nháp. Xóa ảnh nháp cần xác nhận và không xóa ảnh gốc từ thư viện.

## Kiểm tra đã chạy

| Nội dung | Kết quả |
|---|---|
| Flutter 3.50.3, Dart 3.14.3, Windows | Đã lấy được gói và khóa phụ thuộc |
| flutter analyze --no-pub | Không phát hiện vấn đề |
| flutter test --no-pub -r expanded | 46/46 đạt, gồm 32 ca trước và 14 ca Module 04 |
| Chụp, quyền, flash, đổi ống kính, thư viện | Kiểm thử giao diện và trạng thái bằng thiết bị giả lập trong mã kiểm thử |
| Xử lý ảnh | Kiểm tra bằng bộ giải mã ảnh của Flutter, ảnh PNG tạo trong test và dữ liệu lỗi |
| Flutter bundle và APK debug | Đã thử, cả hai dừng do thiếu Android SDK |

Các ca mới kiểm tra thao tác chụp liên tiếp, rời màn hình khi camera đang khởi tạo, mất quyền, chuyển nền, chuyển tài khoản, hủy chọn ảnh, thay hoặc bỏ bản nháp, màn hình ngang và cỡ chữ lớn. Tệp test/camera_test.dart có thể chạy riêng bằng lệnh `flutter test test/camera_test.dart`.

## Cần nghiệm thu trên thiết bị

1. Chạy trên Android và iOS với dự án Firebase thử nghiệm hoặc Firebase Emulator theo README. Xác minh quyền camera chỉ được hỏi khi mở chức năng này, không yêu cầu ghi âm.
2. Thử cấp quyền, từ chối, quay lại từ cài đặt và chọn ảnh khi quyền camera bị từ chối. Thử camera trước, sau, xoay máy, thiết bị chỉ có một camera và đèn flash thực tế.
3. Kiểm tra ảnh dọc, ngang, ảnh từ thư viện, ảnh dung lượng lớn, ảnh HEIC trên thiết bị hỗ trợ, hủy chọn và thử lại.
4. Mở camera từ tab Nhóm, giữ ảnh nháp, kiểm tra tab Nhóm vẫn được chọn. Về Trang chủ xem ảnh, thử thay thế, xóa, đưa ứng dụng ra nền và đăng xuất.

## Điểm dừng

Chưa xác nhận trên phần cứng thật. Bản nháp nằm trong bộ nhớ và có thể mất khi đóng ứng dụng, mất phiên hoặc hệ điều hành dừng tiến trình. Giới hạn thử nghiệm là 24 MiB và 64 megapixel cho ảnh đầu vào, cạnh dài bản nháp tối đa 1.920 px. Chưa triển khai chỉnh sửa ảnh Module 05, gửi ảnh, tải lên Firebase hay lưu vào Memories.
