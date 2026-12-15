# Screen ID / route registry — M01

| Screen ID theo đặc tả | Điểm vào | Mức triển khai |
|---|---|---|
| HOME-01 | `/`, tab Home | Giao diện nền, empty state, bộ lọc UI |
| CIR-01 | `/`, tab Circles | Empty state, không truy vấn nhóm |
| CAM-01 | `/camera` | Full-screen gateway; chưa chụp ảnh |
| MEM-01 | `/`, tab Memories | Empty state; chưa đọc lưu trữ |
| PRO-01 | `/`, tab Profile | Hồ sơ khách; chưa đăng nhập |
| PRO-08 | `/settings` | Theme sáng/tối/hệ thống trong phiên |
| PRO-12 | `/settings` | Locale VI/EN trong phiên |

Luồng hiện tại: mở app → Home → chuyển 4 tab → Camera (route độc lập)
→ quay lại tab trước. Profile → Settings → đổi theme/locale → quay lại.

Deep link của notification và native widget, điều hướng auth và các màn
hình chi tiết chưa được đăng ký. Chỉ triển khai khi module tương ứng có
kiểm tra phiên đăng nhập/quyền; không tạo route giả làm như đã hoàn chỉnh.
