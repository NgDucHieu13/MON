import 'package:flutter/widgets.dart';

import '../../features/camera/photo_source.dart';

enum CameraCopy {
  gallery('Thư viện', 'Gallery'),
  replaceTitle('Thay ảnh nháp hiện tại?', 'Replace current draft?'),
  replace('Dùng ảnh mới', 'Use new photo'),
  keepOld('Giữ ảnh cũ', 'Keep old photo'),
  flashOn('Bật đèn flash', 'Turn flash on'),
  flashOff('Tắt đèn flash', 'Turn flash off'),
  flip('Đổi camera', 'Switch camera'),
  capture('Chụp ảnh', 'Take photo'),
  review('Xem trước', 'Preview'),
  retake('Chụp lại', 'Retake'),
  other('Chọn ảnh khác', 'Choose another'),
  use('Giữ bản nháp', 'Keep draft'),
  stored('Đã giữ ảnh nháp ở Trang chủ', 'Draft saved on Home'),
  draft('Ảnh nháp', 'Photo draft'),
  temporary(
    'Chỉ lưu trong phiên này. Ảnh chưa được gửi.',
    'Kept for this session only. This photo has not been sent.',
  ),
  remove('Bỏ ảnh nháp', 'Discard draft'),
  confirm('Bỏ ảnh nháp này?', 'Discard this draft?'),
  keep('Giữ lại', 'Keep'),
  retry('Thử lại', 'Retry'),
  settings('Mở cài đặt', 'Open settings'),
  noCamera('Không có camera', 'No camera found'),
  noPermission('Chưa có quyền camera', 'Camera permission needed'),
  error('Chưa mở được camera', 'Camera unavailable'),
  denied(
    'Cho phép MON dùng camera trong cài đặt hoặc chọn ảnh từ thư viện.',
    'Allow camera access in settings or choose a photo from your gallery.',
  ),
  restricted(
    'Thiết bị đang hạn chế camera. Bạn vẫn có thể chọn ảnh từ thư viện.',
    'Camera use is restricted on this device. You can still choose a photo.',
  ),
  unavailable(
    'Bạn có thể chọn một ảnh có sẵn từ thư viện.',
    'You can choose an existing photo from your gallery.',
  ),
  camera(
    'Hãy đóng ứng dụng khác đang dùng camera và thử lại.',
    'Close other apps using the camera and try again.',
  ),
  failedShot(
    'Chụp ảnh chưa thành công. Hãy thử lại.',
    'Could not take a photo. Try again.',
  ),
  flash(
    'Không thể đổi chế độ flash trên camera này.',
    'Flash mode could not be changed on this camera.',
  ),
  failedPick(
    'Không mở được thư viện. Hãy thử lại.',
    'Cannot open the gallery. Try again.',
  ),
  galleryDenied(
    'Hãy cho phép MON chọn ảnh trong cài đặt thiết bị.',
    'Allow photo access in device settings.',
  ),
  invalid(
    'Không đọc được ảnh này. Hãy chọn ảnh khác.',
    'Cannot read this image. Choose another.',
  ),
  tooLarge(
    'Ảnh vượt quá 24 MB hoặc 64 megapixel. Hãy chọn ảnh nhỏ hơn.',
    'Photo exceeds 24 MB or 64 megapixels. Choose a smaller photo.',
  ),
  failedSettings(
    'Hãy mở cài đặt thiết bị và kiểm tra quyền của MON.',
    'Open device settings to review MON permissions.',
  );

  const CameraCopy(this.vi, this.en);
  final String vi;
  final String en;
}

extension CameraLabels on BuildContext {
  String cam(CameraCopy key) =>
      Localizations.localeOf(this).languageCode == 'vi' ? key.vi : key.en;

  String photoError(PhotoIssue issue) => cam(switch (issue) {
    PhotoIssue.denied => CameraCopy.denied,
    PhotoIssue.restricted => CameraCopy.restricted,
    PhotoIssue.unavailable => CameraCopy.unavailable,
    PhotoIssue.camera => CameraCopy.camera,
    PhotoIssue.capture => CameraCopy.failedShot,
    PhotoIssue.flash => CameraCopy.flash,
    PhotoIssue.gallery => CameraCopy.failedPick,
    PhotoIssue.galleryDenied => CameraCopy.galleryDenied,
    PhotoIssue.invalid => CameraCopy.invalid,
    PhotoIssue.tooLarge => CameraCopy.tooLarge,
    PhotoIssue.settings => CameraCopy.failedSettings,
  });
}
