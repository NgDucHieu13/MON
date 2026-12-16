import 'package:flutter/widgets.dart';

enum EditorCopy {
  edit('Chỉnh sửa', 'Edit'),
  apply('Áp dụng', 'Apply'),
  draw('Vẽ', 'Draw'),
  text('Chữ', 'Text'),
  stickers('Nhãn dán', 'Stickers'),
  crop('Cắt', 'Crop'),
  rotate('Xoay 90°', 'Rotate 90°'),
  cancel('Hủy', 'Cancel'),
  undo('Hoàn tác', 'Undo'),
  redo('Làm lại', 'Redo'),
  size('Độ dày nét vẽ', 'Brush width'),
  add('Thêm chữ', 'Add text'),
  move(
    'Kéo chữ hoặc nhãn dán để di chuyển',
    'Drag text or a sticker to move it',
  ),
  cropHint(
    'Kéo góc để đổi kích thước, kéo giữa để di chuyển',
    'Drag a corner to resize or drag the center to move',
  ),
  discard('Bỏ các thay đổi trên ảnh?', 'Discard photo edits?'),
  leave('Bỏ thay đổi', 'Discard'),
  stay('Tiếp tục sửa', 'Keep editing'),
  failure(
    'Không thể xử lý ảnh. Hãy thử lại.',
    'Cannot process this image. Please try again.',
  ),
  white('Trắng', 'White'),
  black('Đen', 'Black'),
  violet('Tím', 'Violet'),
  mint('Xanh bạc hà', 'Mint'),
  yellow('Vàng', 'Yellow'),
  red('Đỏ', 'Red'),
  blue('Xanh dương', 'Blue'),
  heart('Trái tim', 'Heart'),
  star('Ngôi sao', 'Star'),
  flower('Hoa', 'Flower'),
  smile('Mặt cười', 'Smile'),
  sun('Mặt trời', 'Sun'),
  moon('Trăng', 'Moon');

  const EditorCopy(this.vi, this.en);
  final String vi;
  final String en;
}

extension EditorLabels on BuildContext {
  String ed(EditorCopy key) =>
      Localizations.localeOf(this).languageCode == 'vi' ? key.vi : key.en;
}
