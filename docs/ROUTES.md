# Điều hướng · Module 04

| Mã | Trạng thái | Điều kiện chuyển |
|---|---|---|
| AUTH-01 | splash | Khởi tạo Firebase, nhận phiên và kiểm tra hồ sơ |
| AUTH-02 | intro | Ba trang giới thiệu. Có thể bỏ qua, lưu cờ đã xem trên thiết bị |
| AUTH-03 | welcome | Chọn VI/EN, đăng nhập hoặc tạo tài khoản |
| AUTH-04 | login | Email và mật khẩu. Có thể sang bước đặt lại mật khẩu |
| AUTH-05 | register | Kiểm tra email, mật khẩu, đồng ý nội dung thử nghiệm |
| AUTH-06 | verify | Gửi thư, chờ 60 giây để gửi lại, kiểm tra khi quay lại ứng dụng |
| AUTH-07 | reset | Gửi yêu cầu và hiển thị thông báo chung |
| AUTH-08 | setup | Lưu tên, username và biểu tượng. Bắt buộc trước Home |
| AUTH-09 | friends | Tra username chính xác hoặc bỏ qua |
| AUTH-10 | widget | Đọc hướng dẫn hoặc để sau, vào Home |
| HOME-01, CIR-01, MEM-01, PRO-01 | home | Bốn tab cũ và hồ sơ đang đăng nhập |
| CAM-01 | /camera | Mở camera sau cổng xác thực. Chụp ảnh, bật tắt flash camera sau, đổi trước/sau, xem trước hoặc chụp lại |
| CAM-02 | /camera → Thư viện | Bộ chọn ảnh hệ thống, xem trước, đổi ảnh hoặc hủy |
| HOME-01 | / → Trang chủ → Ảnh nháp | Xem lại qua /camera với đối số PhotoDraft. Không khởi tạo camera khi chỉ xem lại. Xác nhận khi xóa hoặc thay ảnh |
| PRO-08, PRO-12 | /settings | Cài đặt giao diện và ngôn ngữ lưu trên máy |
| PRO-02 | /profile/edit | Sửa tên, username, ảnh hoặc biểu tượng, hỏi trước khi bỏ thay đổi |
| PRO-13 | /profile/account | Email đã xác minh, quyền riêng tư, đổi mật khẩu, yêu cầu xóa, đăng xuất |

Các bước xác thực ở route gốc. Khi phiên thay đổi, ứng dụng thay Navigator để loại bỏ các route riêng tư. Nếu xác minh hoặc đọc hồ sơ lúc khôi phục thất bại, ứng dụng cho thử lại hoặc đăng xuất. Khi đã có hồ sơ, lần đăng nhập tiếp theo đi thẳng vào Home. Hai màn hình tùy chọn chỉ xuất hiện sau khi tạo hồ sơ.
