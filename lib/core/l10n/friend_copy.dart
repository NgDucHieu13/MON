import 'package:flutter/widgets.dart';

import '../../features/friends/friends.dart';

enum Social {
  friends('Bạn bè', 'Friends'),
  incoming('Lời mời đến', 'Received'),
  outgoing('Đã gửi', 'Sent'),
  blocked('Đã chặn', 'Blocked'),
  find('Tìm bạn', 'Find people'),
  query('Tên người dùng hoặc liên kết MON', 'Username or MON link'),
  empty(
    'Chưa có bạn bè. Tìm bằng tên người dùng hoặc quét mã QR để kết nối.',
    'No friends yet. Find people by username or scan a QR code.',
  ),
  noRequests('Chưa có lời mời ở đây.', 'No requests here yet.'),
  noBlocks('Bạn chưa chặn ai.', 'You have not blocked anyone.'),
  send('Gửi lời mời', 'Send request'),
  cancel('Hủy lời mời', 'Cancel request'),
  accept('Chấp nhận', 'Accept'),
  decline('Từ chối', 'Decline'),
  remove('Hủy kết bạn', 'Unfriend'),
  block('Chặn', 'Block'),
  unblock('Bỏ chặn', 'Unblock'),
  report('Báo cáo', 'Report'),
  spam('Thư rác', 'Spam'),
  abuse('Quấy rối', 'Harassment'),
  impersonation('Giả mạo', 'Impersonation'),
  other('Lý do khác', 'Other'),
  reported(
    'Đã ghi nhận báo cáo trong bản demo.',
    'Report recorded in this demo session.',
  ),
  reportError(
    'Không thể gửi báo cáo. Bạn có thể đã báo cáo tài khoản này.',
    'Could not submit. You may have already reported this account.',
  ),
  sent('Đã gửi lời mời kết bạn.', 'Friend request sent.'),
  accepted('Hai bạn đã trở thành bạn bè.', 'You are now friends.'),
  done('Đã cập nhật.', 'Updated.'),
  more('Tùy chọn', 'More'),
  back('Quay lại', 'Back'),
  hidden('Không tìm thấy tài khoản khả dụng.', 'Account unavailable.'),
  self('Đây là tài khoản của bạn.', 'This is your account.'),
  changed(
    'Thông tin đã thay đổi. Hãy tìm lại theo tên mới nhất.',
    'Details changed. Look up the current username again.',
  ),
  invalid(
    'Nhập đúng tên người dùng hoặc liên kết mời MON.',
    'Enter a valid username or MON invite.',
  ),
  offline(
    'Không kết nối được máy chủ. Vui lòng thử lại.',
    'Cannot reach the server. Please retry.',
  ),
  qr('Mã QR của tôi', 'My QR code'),
  share('Chia sẻ', 'Share'),
  copy('Sao chép liên kết', 'Copy link'),
  copied('Đã sao chép liên kết.', 'Link copied.'),
  scan('Quét mã QR', 'Scan QR code'),
  cameraError(
    'Không mở được camera. Bạn cũng có thể dán liên kết mời vào ô tìm kiếm.',
    'Camera unavailable. You can paste an invite into the search box.',
  ),
  inviteHint(
    'Bạn bè có thể quét mã bằng MON. Liên kết cần ứng dụng MON và sẽ hết hiệu lực khi bạn đổi tên người dùng.',
    'Friends can scan this code in MON. Links need the MON app and expire if you change your username.',
  ),
  privacy(
    'Khi kết bạn, hai người có thể xem tên, tên người dùng và ảnh đại diện của nhau.',
    'Friends can see each other’s name, username and profile picture.',
  ),
  blockInfo(
    'Thao tác này hủy kết bạn và lời mời giữa hai người. Bỏ chặn sẽ không khôi phục kết bạn.',
    'This removes the friendship and requests. Unblocking will not restore them.',
  ),
  retry('Thử lại', 'Retry'),
  clear('Xóa tìm kiếm', 'Clear search');

  const Social(this.vi, this.en);
  final String vi;
  final String en;
}

extension FriendLabels on BuildContext {
  String social(Social label) =>
      Localizations.localeOf(this).languageCode == 'vi' ? label.vi : label.en;
  String socialError(Object? error) => social(switch (error) {
    SocialFailure.invalid => Social.invalid,
    SocialFailure.self => Social.self,
    SocialFailure.unavailable => Social.hidden,
    SocialFailure.changed => Social.changed,
    SocialFailure.report => Social.reportError,
    _ => Social.offline,
  });
}
