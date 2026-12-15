# Quyết định kỹ thuật · Module 02

- Giữ cấu trúc theo tính năng và ChangeNotifier. Session quản lý trạng thái, Accounts tách API xác thực khỏi giao diện. FirebaseAccounts là triển khai thực. FakeAccounts chỉ nằm trong test.
- Dùng email và mật khẩu theo AUTH-04/05. Đăng ký yêu cầu tối thiểu 8 ký tự tại giao diện. Cần đồng bộ chính sách mật khẩu và điều khoản chính thức trên môi trường phát hành.
- Tên hiển thị sau khi cắt khoảng trắng dài 1–40 ký tự. Username chuyển thành chữ thường, gồm 3–20 ký tự a–z, 0–9 hoặc gạch dưới. Biểu tượng mặc định có mã 0, bốn tùy chọn có mã 1–4.
- Mỗi hồ sơ ở profiles/{uid}. Chỉ chủ tài khoản đã xác minh có thể đọc. Chỉ mục usernames/{username} chứa uid và cho phép tài khoản đã xác minh tra cứu đúng tên. Không cho liệt kê, thay đổi hay xóa. Cần đánh giá lại quyền tra cứu và giới hạn tần suất trước khi mở rộng.
- Dùng giao dịch và getAfter để ràng buộc hai bản ghi. Xem [giao dịch Firestore](https://firebase.google.com/docs/firestore/manage-data/transactions) và [điều kiện trong Security Rules](https://firebase.google.com/docs/firestore/security/rules-conditions).
- Firebase Auth quản lý phiên. Khi ứng dụng trở lại foreground, tải lại người dùng, làm mới token và đọc hồ sơ từ máy chủ. Xem [quản lý người dùng FlutterFire](https://firebase.google.com/docs/auth/flutter/manage-users). Tắt lưu Firestore xuống đĩa. SharedPreferences chỉ lưu cờ đã xem giới thiệu. Chưa có dữ liệu widget trên máy.
- Chỉ cho phép trình giả lập ở debug. Các tệp cấu hình live không có trong bản bàn giao. Định danh app.momentsmine.mon là tạm thời.
- Các quyết định về bạn bè, phân quyền Circle, thời hạn lưu ảnh, quyền widget và quản lý tài khoản nâng cao thuộc các module sau.
