# Quyết định kỹ thuật · Module 04

- CameraGateway dùng CaptureSession để kiểm soát mở, đóng, thay ống kính và khóa thao tác chồng chéo. NativePhotoSource dùng [camera](https://pub.dev/packages/camera) với âm thanh tắt, [image_picker](https://pub.dev/packages/image_picker) để chọn một ảnh và [app_settings](https://pub.dev/packages/app_settings) để mở cài đặt. Ứng dụng giải phóng camera khi rời màn hình, chuyển nền, chọn ảnh hoặc xem trước.
- Chỉ hiển thị nút flash cho camera sau khi thiết lập chế độ tắt thành công. Khả năng phát sáng thực tế tùy phần cứng. Android khai báo camera là tùy chọn, loại quyền ghi âm và ghi bộ nhớ dùng chung của plugin. iOS có mô tả quyền camera và chọn ảnh. Không ghi âm hay quay video.
- Giới hạn thử nghiệm là 24 MiB và 64 megapixel mỗi ảnh. Chỉ lấy khung hình đầu, giữ tỷ lệ, giới hạn cạnh dài 1.920 px và mã hóa lại PNG từ điểm ảnh. Tệp chụp tạm do camera tạo được dọn sau khi đọc. Ứng dụng không xóa ảnh gốc trong thư viện.
- MonShell giữ một bản nháp trong bộ nhớ, không ghi đường dẫn hoặc dữ liệu ảnh vào SharedPreferences, Firestore hay Firebase Storage. Bản nháp mất khi shell bị hủy, ví dụ khi đăng xuất, mất phiên hoặc hệ điều hành dừng tiến trình. Không tự động khôi phục ảnh chọn dở sau khi Android hủy tiến trình để tránh gán ảnh nhầm tài khoản.
- Không thay đổi chức năng của Module 03 hay quy tắc Firestore. Trình chỉnh sửa, gửi ảnh và Memories chưa thuộc Module 04.

# Quyết định kỹ thuật · Module 03

- PRO-01/02 và PRO-13 hoàn thiện phần hồ sơ của Sprint 01. Giữ nguyên điều kiện đăng nhập, xác minh email và quyền đọc của Module 02. Navigator dùng UID để việc đổi username vẫn giữ đúng tab.
- Khi cập nhật, giao dịch so sánh hồ sơ gốc với dữ liệu mới nhất. Nếu người khác dùng tài khoản này trên thiết bị khác vừa lưu, ứng dụng báo xung đột. Tên mới và tên cũ được xử lý trong cùng giao dịch. Quy tắc yêu cầu chỉ mục mới khớp UID và chỉ mục cũ được gỡ. Người dùng khác có thể dùng lại tên đã giải phóng.
- Giữ trường avatar dạng số của M02. Trường photo tùy chọn là PNG 160 × 160 mã hóa Base64, tối đa 150.000 ký tự. Chỉ lưu ảnh thu nhỏ trong hồ sơ riêng tư. Bản xem trước dùng chung một lần đọc Firestore với hồ sơ nên tăng dung lượng mỗi lần tải. Không dùng cách này để lưu ảnh Moment. Chọn biểu tượng sẽ gỡ trường photo khi lưu.
- PRO-13 xác thực lại bằng mật khẩu hiện tại trước khi đổi mật khẩu hoặc yêu cầu xóa. Tài liệu accountDeletionRequests/{uid} lưu trạng thái pending và giờ máy chủ, chỉ chủ sở hữu được đọc và hủy khi chờ xử lý. Quy tắc tạo yêu cầu cần phiên xác thực trong vòng 5 phút. Chưa có tiến trình quản trị xử lý xóa. Không lưu mật khẩu trong Firestore hay trên thiết bị.
- SharedPreferences giữ ngôn ngữ, chế độ sáng/tối/hệ thống và cờ giới thiệu trên thiết bị. Cùng thiết bị dùng chung ba tùy chọn này.
- Tham khảo [quản lý người dùng Firebase](https://firebase.google.com/docs/auth/flutter/manage-users), [điều kiện Firestore](https://firebase.google.com/docs/firestore/security/rules-conditions) và [image_picker](https://pub.dev/packages/image_picker).

## Lịch sử triển khai

### Module 02

- Giữ cấu trúc theo tính năng và ChangeNotifier. Session quản lý trạng thái, Accounts tách API xác thực khỏi giao diện. FirebaseAccounts là triển khai thực. FakeAccounts chỉ nằm trong test.
- Dùng email và mật khẩu theo AUTH-04/05. Đăng ký yêu cầu tối thiểu 8 ký tự tại giao diện. Cần đồng bộ chính sách mật khẩu và điều khoản chính thức trên môi trường phát hành.
- Tên hiển thị sau khi cắt khoảng trắng dài 1–40 ký tự. Username chuyển thành chữ thường, gồm 3–20 ký tự a–z, 0–9 hoặc gạch dưới. Biểu tượng mặc định có mã 0, bốn tùy chọn có mã 1–4.
- Mỗi hồ sơ ở profiles/{uid}. Chỉ chủ tài khoản đã xác minh có thể đọc. Chỉ mục usernames/{username} chứa uid và cho phép tài khoản đã xác minh tra cứu đúng tên. Không cho liệt kê, thay đổi hay xóa. Cần đánh giá lại quyền tra cứu và giới hạn tần suất trước khi mở rộng.
- Dùng giao dịch và getAfter để ràng buộc hai bản ghi. Xem [giao dịch Firestore](https://firebase.google.com/docs/firestore/manage-data/transactions) và [điều kiện trong Security Rules](https://firebase.google.com/docs/firestore/security/rules-conditions).
- Firebase Auth quản lý phiên. Khi ứng dụng trở lại foreground, tải lại người dùng, làm mới token và đọc hồ sơ từ máy chủ. Xem [quản lý người dùng FlutterFire](https://firebase.google.com/docs/auth/flutter/manage-users). Tắt lưu Firestore xuống đĩa. SharedPreferences chỉ lưu cờ đã xem giới thiệu. Chưa có dữ liệu widget trên máy.
- Chỉ cho phép trình giả lập ở debug. Các tệp cấu hình live không có trong bản bàn giao. Định danh app.momentsmine.mon là tạm thời.
- Các quyết định về bạn bè, phân quyền Circle, thời hạn lưu ảnh, quyền widget và quản lý tài khoản nâng cao thuộc các module sau.
