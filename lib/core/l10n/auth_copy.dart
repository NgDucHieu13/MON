import 'package:flutter/widgets.dart';

import '../../features/auth/account.dart';

enum AuthCopy {
  changed(
    'Hồ sơ đã thay đổi trên thiết bị khác. Hãy mở lại hồ sơ để chỉnh sửa.',
    'Profile changed on another device. Reopen the profile to edit it.',
  ),
  next("Tiếp tục", "Continue"),
  skip("Bỏ qua", "Skip"),
  introWidget("Một góc nhỏ trên màn hình", "A window into their day"),
  bodyWidget(
    "Xem ảnh mới từ người thân ngay trên màn hình chính với widget MON.",
    "See fresh photos from your loved ones on your home screen with the MON widget.",
  ),
  introDual("Hai góc nhìn, một kỷ niệm", "Two views, one memory"),
  bodyDual(
    "Với Dual Moment, bạn và một người bạn có thể ghép hai bức ảnh thành một khoảnh khắc chung.",
    "With Dual Moment, pair your photo with a friend's to share a moment together.",
  ),
  introCircle("Chỉ những người bạn chọn", "Only the people you choose"),
  bodyCircle(
    "Tạo Circle riêng cho gia đình hay nhóm bạn để chia sẻ ảnh đúng người.",
    "Create a private Circle for family or friends and choose who sees each photo.",
  ),
  tagline("Gần nhau hơn qua từng khoảnh khắc.", "Closer with every moment."),
  login("Đăng nhập", "Sign in"),
  register("Tạo tài khoản", "Create account"),
  loginBody(
    "Đăng nhập bằng địa chỉ email của bạn.",
    "Use your email to sign in to MON.",
  ),
  email("Email", "Email"),
  password("Mật khẩu", "Password"),
  reveal("Hiện mật khẩu", "Show password"),
  hide("Ẩn mật khẩu", "Hide password"),
  registerBody(
    "Dùng email bạn có thể mở để xác minh tài khoản.",
    "Use an email address you can access for verification.",
  ),
  accept(
    "Tôi đồng ý với điều khoản và chính sách quyền riêng tư của bản thử nghiệm.",
    "I agree to the test terms and privacy policy.",
  ),
  policy("Đọc điều khoản và quyền riêng tư", "Read terms and privacy policy"),
  notice(
    "Bản thử nghiệm chỉ dành cho kiểm thử. Hãy dùng dữ liệu thử. Firebase Auth quản lý email và mật khẩu. Firestore lưu tên hiển thị, username ảnh đại diện, quan hệ bạn bè, danh sách chặn và báo cáo. Bạn bè có thể xem hồ sơ của bạn. Tài khoản đã xác minh có thể tra username chính xác và nhận mã tài khoản tương ứng. Không đăng thông tin nhạy cảm.",
    "Use this build for testing with test data only. Firebase Auth manages your email and password. Firestore stores your name, username, avatar, contacts, blocks and reports. Friends can view your profile. Verified accounts can look up an exact username and its associated account ID. Avoid sensitive information.",
  ),
  forgot("Quên mật khẩu?", "Forgot password?"),
  resetTitle("Đặt lại mật khẩu", "Reset password"),
  resetBody(
    "Nhập email đã đăng ký để nhận liên kết đặt lại mật khẩu.",
    "Enter your email to request a password reset link.",
  ),
  sendReset("Gửi liên kết", "Send link"),
  sentReset(
    "Nếu email này đã đăng ký, bạn sẽ nhận được liên kết đặt lại mật khẩu. Hãy kiểm tra cả thư rác.",
    "If this email is registered, a reset link will arrive. Check your spam folder too.",
  ),
  verify("Xác minh email", "Verify your email"),
  verifyBody(
    "Mở liên kết xác minh trong email rồi quay lại MON. Bạn có thể yêu cầu gửi lại nếu chưa nhận được thư.",
    "Open the verification link in your email, then return to MON. You can request another email if needed.",
  ),
  check("Tôi đã xác minh", "Check verification"),
  resend("Gửi lại email", "Resend email"),
  sent("Đã gửi thư. Gửi lại sau", "Email sent. Resend in"),
  setupTitle("Bạn tên gì?", "What should we call you?"),
  setupBody(
    "Chọn tên để bạn bè nhận ra bạn.",
    "Choose a name your friends will recognize.",
  ),
  name("Tên hiển thị", "Display name"),
  username("Tên người dùng", "Username"),
  avatar("Biểu tượng hồ sơ (tùy chọn)", "Profile icon (optional)"),
  save("Lưu hồ sơ", "Save profile"),
  nameError(
    "Nhập tên từ 1 đến 40 ký tự.",
    "Enter a name with 1 to 40 characters.",
  ),
  usernameError(
    "Dùng 3–20 chữ cái a–z, số hoặc dấu gạch dưới.",
    "Use 3–20 letters a–z, numbers or underscores.",
  ),
  friends("Tìm bạn bè", "Find friends"),
  friendsBody(
    "Nhập chính xác tên người dùng để kiểm tra xem bạn của bạn đã có mặt trên MON chưa.",
    "Enter an exact username to see if your friend is on MON.",
  ),
  search("Tìm kiếm", "Search"),
  found("Đã tìm thấy", "Found"),
  missing("Không tìm thấy người dùng này.", "No matching user found."),
  own("Đây là tên người dùng của bạn.", "This is your own username."),
  widget("Widget trên màn hình chính", "Home screen widget"),
  guide(
    "Khi có widget MON, hãy nhấn giữ vùng trống trên màn hình chính, mở danh sách tiện ích, tìm MON rồi chọn kích thước và thêm. Bản thử nghiệm này chưa có widget gốc.",
    "When the MON widget is available, touch and hold an empty area on the home screen, open the widget picker, find MON, then choose a size and add it. This build does not include a native widget.",
  ),
  later("Để sau", "Maybe later"),
  home("Vào trang chủ", "Go to Home"),
  logout("Đăng xuất", "Sign out"),
  retry("Thử lại", "Retry"),
  blocked("Chưa thể mở MON", "Cannot open MON yet"),
  required("Vui lòng nhập mật khẩu.", "Enter your password."),
  credentials(
    "Email hoặc mật khẩu không đúng.",
    "Incorrect email or password.",
  ),
  invalidEmail("Kiểm tra lại địa chỉ email.", "Enter a valid email address."),
  weak(
    "Dùng ít nhất 8 ký tự và đáp ứng yêu cầu mật khẩu của dự án.",
    "Use at least 8 characters and meet the project password requirements.",
  ),
  registered(
    "Không thể đăng ký email này. Hãy thử đăng nhập hoặc đặt lại mật khẩu.",
    "Cannot register this email. Try signing in or resetting your password.",
  ),
  taken("Tên người dùng đã có người chọn.", "That username is already taken."),
  limited(
    "Bạn đã thử quá nhiều lần. Vui lòng chờ rồi thử lại.",
    "Too many attempts. Please wait and try again.",
  ),
  offline(
    "Không kết nối được máy chủ. Hãy kiểm tra mạng rồi thử lại.",
    "Cannot reach the server. Check your connection and retry.",
  ),
  unverified(
    "Email chưa được xác minh. Hãy mở liên kết trong thư trước.",
    "Email not verified yet. Open the link in your inbox first.",
  ),
  expired(
    "Phiên đã hết hạn. Hãy đăng xuất rồi đăng nhập lại.",
    "Session expired. Sign out and sign back in.",
  ),
  setup(
    "Kiểm tra cấu hình Firebase, quyền truy cập hoặc chạy với MON_EMULATOR_HOST.",
    "Check the Firebase configuration and permissions or run with MON_EMULATOR_HOST.",
  ),
  unknown(
    "Thao tác chưa thành công. Vui lòng thử lại.",
    "Something went wrong. Please try again.",
  );

  const AuthCopy(this.vi, this.en);
  final String vi;
  final String en;
}

extension AccountCopy on BuildContext {
  String label(AuthCopy key) =>
      Localizations.localeOf(this).languageCode == 'vi' ? key.vi : key.en;

  String failure(AuthFailure error) => label(switch (error) {
    AuthFailure.credentials => AuthCopy.credentials,
    AuthFailure.invalidEmail => AuthCopy.invalidEmail,
    AuthFailure.weak => AuthCopy.weak,
    AuthFailure.registered => AuthCopy.registered,
    AuthFailure.taken => AuthCopy.taken,
    AuthFailure.limited => AuthCopy.limited,
    AuthFailure.offline => AuthCopy.offline,
    AuthFailure.unverified => AuthCopy.unverified,
    AuthFailure.expired => AuthCopy.expired,
    AuthFailure.setup => AuthCopy.setup,
    AuthFailure.changed => AuthCopy.changed,
    AuthFailure.unknown => AuthCopy.unknown,
  });
}
