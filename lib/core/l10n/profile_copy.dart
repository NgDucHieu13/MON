import 'package:flutter/widgets.dart';

enum ProfileCopy {
  edit('Chỉnh sửa hồ sơ', 'Edit profile'),
  account('Quản lý tài khoản', 'Manage account'),
  verified('Đã xác minh email', 'Email verified'),
  pick('Chọn ảnh từ thư viện', 'Choose photo'),
  icons('Hoặc chọn một biểu tượng', 'Or pick an icon'),
  photoError(
    'Không đọc được ảnh. Hãy thử chọn ảnh khác.',
    'Cannot read this photo. Try a different one.',
  ),
  available(
    'Sau khi đổi, người khác có thể dùng tên người dùng cũ của bạn.',
    'Once changed, your old username becomes available to others.',
  ),
  saved('Đã cập nhật hồ sơ', 'Profile updated'),
  password('Đổi mật khẩu', 'Change password'),
  current('Mật khẩu hiện tại', 'Current password'),
  replacement('Mật khẩu mới', 'New password'),
  repeat('Nhập lại mật khẩu mới', 'Confirm new password'),
  mismatch('Mật khẩu nhập lại chưa khớp.', 'The passwords do not match.'),
  same(
    'Hãy chọn mật khẩu khác mật khẩu hiện tại.',
    'Use a different password.',
  ),
  changed('Đã đổi mật khẩu', 'Password changed'),
  delete('Yêu cầu xóa tài khoản', 'Request account deletion'),
  explanation(
    'MON sẽ lưu yêu cầu để chờ xử lý. Tài khoản và dữ liệu vẫn còn cho đến khi yêu cầu được xử lý. Bạn có thể hủy yêu cầu trong thời gian chờ.',
    'MON will record your request for review. Your account and data remain available until it is processed. You can cancel while the request is pending.',
  ),
  confirm(
    'Tôi muốn gửi yêu cầu xóa tài khoản này.',
    'I want to request deletion of this account.',
  ),
  submit('Gửi yêu cầu', 'Submit request'),
  pending('Đang chờ xử lý', 'Request pending'),
  cancel('Hủy yêu cầu xóa', 'Cancel deletion request'),
  cancelled('Đã hủy yêu cầu xóa tài khoản', 'Deletion request cancelled'),
  privacy('Quyền riêng tư', 'Privacy'),
  privacyBody(
    'Bạn bè có thể xem tên và ảnh đại diện của bạn. Người đã xác minh email có thể tra đúng tên người dùng để biết mã tài khoản, trừ khi một trong hai đã chặn người kia.',
    'Friends can see your name and avatar. Verified users can look up your ID by exact username unless either of you has blocked the other.',
  ),
  discard('Bỏ thay đổi?', 'Discard changes?'),
  leave('Bỏ thay đổi', 'Discard'),
  stay('Tiếp tục sửa', 'Keep editing');

  const ProfileCopy(this.vi, this.en);
  final String vi;
  final String en;
}

extension ProfileLabels on BuildContext {
  String p(ProfileCopy copy) =>
      Localizations.localeOf(this).languageCode == 'vi' ? copy.vi : copy.en;
}
