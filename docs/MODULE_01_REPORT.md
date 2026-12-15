# Báo cáo bàn giao — MODULE 01

**MON – Moments of Mine · Foundation & Navigation**  
Phiên bản 0.1.0+1 · Phạm vi phát triển P0

## Kết quả

| Hạng mục | Trạng thái |
|---|---|
| Design tokens theo màu PRD | Có mã nguồn |
| Theme sáng/tối/hệ thống | Có mã nguồn |
| Thanh điều hướng 5 mục, Camera riêng | Có mã nguồn |
| Home/Circles/Memories/Profile empty state | Có mã nguồn (chưa dữ liệu) |
| Bộ lọc Home giữ trạng thái khi chuyển tab | Có mã nguồn |
| Locale Việt/Anh và Settings trong phiên | Có mã nguồn |
| Route registry, component chung, setup native | Có mã nguồn/tài liệu |
| Kiểm thử tự động | Đã viết; chưa chạy |
| APK / native runtime / kiểm thử thiết bị | Chưa có |

## Ca kiểm thử dự kiến

| ID | Kịch bản | Kỳ vọng |
|---|---|---|
| M01-T01 | Mở app | Home tiếng Việt và empty state |
| M01-T02 | Chuyển tab, mở/đóng Camera | Trở về đúng tab trước |
| M01-T03 | Chọn bộ lọc rồi đổi tab | Lựa chọn được giữ |
| M01-T04 | Chuyển ngôn ngữ và theme | UI cập nhật; điều hướng giữ nguyên |
| M01-T05 | Màn hình 320dp, text scale 1.3 | Không lỗi overflow |
| M01-T06 | Settings state | Chỉ phát notification khi có thay đổi, từ chối locale ngoài VI/EN |
| M01-T07 | Localization keys | Hai bảng dịch đủ tất cả key |

## Kiểm chứng

SDK Flutter/Dart không khả dụng; mạng tới nơi phân phối SDK không phân
giải được. Do đó, chưa thể xác nhận compile, widget test, kiểm thử thiết bị,
hiệu năng hoặc accessibility thực tế. Chỉ kiểm tra cấu trúc file, tham chiếu
import nội bộ, đầy đủ khóa localization và tính toàn vẹn gói ZIP.

Tiêu chí hoàn tất nghiệm thu: chạy thành công `flutter analyze`,
`flutter test` và smoke test Android trên thiết bị. Nếu bất kỳ lệnh nào lỗi,
sửa trong M01 trước khi phát triển thêm module.

## Điểm dừng

Dừng tại M01; không triển khai tiếp Authentication trong lần bàn giao này.
M02 dự kiến xử lý AUTH-01 đến AUTH-08, auth gate, Firebase Auth và
kiểm thử xác thực, sau khi các cấu hình cần thiết được cung cấp/duyệt.
