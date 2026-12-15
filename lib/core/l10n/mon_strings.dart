import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

enum Copy {
  home, circles, camera, memories, profile, settings,
  homeTitle, homeSubtitle, circlesTitle, circlesSubtitle,
  memoriesTitle, memoriesSubtitle, profileTitle, profileSubtitle,
  all, friends, circlesFilter, emptyHome, emptyHomeBody,
  emptyCircles, emptyCirclesBody, emptyMemories, emptyMemoriesBody,
  cameraAction, cameraTitle, cameraBody, back,
  preview, previewBody, profileGuest, profileGuestBody,
  appearance, language, system, light, dark, vietnamese, english,
  settingsNote, privateLabel, openSettings,
}

class MonStrings {
  const MonStrings(this.locale);

  final Locale locale;

  static const delegate = _MonStringsDelegate();

  static MonStrings of(BuildContext context) {
    return Localizations.of<MonStrings>(context, MonStrings)!;
  }

  String text(Copy key) {
    final table = locale.languageCode == 'vi' ? _vi : _en;
    return table[key]!;
  }

  static const Map<Copy, String> _vi = {
    Copy.home: 'Trang chủ',
    Copy.circles: 'Nhóm',
    Copy.camera: 'Camera',
    Copy.memories: 'Kỷ niệm',
    Copy.profile: 'Cá nhân',
    Copy.settings: 'Cài đặt',
    Copy.homeTitle: 'Một chút hôm nay',
    Copy.homeSubtitle: 'Những khoảnh khắc từ người thân thiết.',
    Copy.circlesTitle: 'Circles',
    Copy.circlesSubtitle: 'Những người quan trọng với bạn.',
    Copy.memoriesTitle: 'Memories',
    Copy.memoriesSubtitle: 'Những điều đáng nhớ, theo thời gian.',
    Copy.profileTitle: 'Hồ sơ',
    Copy.profileSubtitle: 'Không gian nhỏ dành riêng cho bạn.',
    Copy.all: 'Tất cả',
    Copy.friends: 'Bạn bè',
    Copy.circlesFilter: 'Circles',
    Copy.emptyHome: 'Chưa có khoảnh khắc',
    Copy.emptyHomeBody: 'Những ảnh bạn được chia sẻ sẽ xuất hiện ở đây.',
    Copy.emptyCircles: 'Chưa có Circle',
    Copy.emptyCirclesBody: 'Tạo không gian riêng cho bạn bè hoặc gia đình khi module Circles được kết nối.',
    Copy.emptyMemories: 'Chưa có kỷ niệm',
    Copy.emptyMemoriesBody: 'Những khoảnh khắc được phép lưu và xem lại sẽ xuất hiện ở đây.',
    Copy.cameraAction: 'Mở camera',
    Copy.cameraTitle: 'Ghi lại một khoảnh khắc',
    Copy.cameraBody: 'Khung điều hướng đã sẵn sàng. Chụp ảnh, thư viện và quyền truy cập sẽ được triển khai trong module Camera.',
    Copy.back: 'Quay lại',
    Copy.preview: 'M01 · Bản phát triển',
    Copy.previewBody: 'Đây là bản xem thử nền tảng, chưa kết nối dữ liệu hoặc đăng nhập.',
    Copy.profileGuest: 'Chưa đăng nhập',
    Copy.profileGuestBody: 'Hồ sơ và tài khoản sẽ hoạt động sau module Authentication.',
    Copy.appearance: 'Giao diện',
    Copy.language: 'Ngôn ngữ',
    Copy.system: 'Theo hệ thống',
    Copy.light: 'Sáng',
    Copy.dark: 'Tối',
    Copy.vietnamese: 'Tiếng Việt',
    Copy.english: 'English',
    Copy.settingsNote: 'Cài đặt có hiệu lực ngay trong phiên này. Lưu lâu dài sẽ được bổ sung sau.',
    Copy.privateLabel: 'Riêng tư',
    Copy.openSettings: 'Mở cài đặt',
  };

  static const Map<Copy, String> _en = {
    Copy.home: 'Home',
    Copy.circles: 'Circles',
    Copy.camera: 'Camera',
    Copy.memories: 'Memories',
    Copy.profile: 'Profile',
    Copy.settings: 'Settings',
    Copy.homeTitle: 'A little of today',
    Copy.homeSubtitle: 'Moments from the people close to you.',
    Copy.circlesTitle: 'Circles',
    Copy.circlesSubtitle: 'The people who matter to you.',
    Copy.memoriesTitle: 'Memories',
    Copy.memoriesSubtitle: 'Little things worth remembering.',
    Copy.profileTitle: 'Profile',
    Copy.profileSubtitle: 'A little space of your own.',
    Copy.all: 'All',
    Copy.friends: 'Friends',
    Copy.circlesFilter: 'Circles',
    Copy.emptyHome: 'No moments yet',
    Copy.emptyHomeBody: 'Photos shared with you will appear here.',
    Copy.emptyCircles: 'No circles yet',
    Copy.emptyCirclesBody: 'Create a private space for friends or family when the Circles module is connected.',
    Copy.emptyMemories: 'No memories yet',
    Copy.emptyMemoriesBody: 'Moments you are allowed to save and revisit will appear here.',
    Copy.cameraAction: 'Open camera',
    Copy.cameraTitle: 'Capture a moment',
    Copy.cameraBody: 'Navigation is ready. Capture, gallery and permissions will be implemented in the Camera module.',
    Copy.back: 'Go back',
    Copy.preview: 'M01 · Developer preview',
    Copy.previewBody: 'This foundation preview is not connected to accounts or data.',
    Copy.profileGuest: 'Not signed in',
    Copy.profileGuestBody: 'Your profile and account will be available after the Authentication module.',
    Copy.appearance: 'Appearance',
    Copy.language: 'Language',
    Copy.system: 'System',
    Copy.light: 'Light',
    Copy.dark: 'Dark',
    Copy.vietnamese: 'Tiếng Việt',
    Copy.english: 'English',
    Copy.settingsNote: 'Changes apply to this session. Persistent preferences will be added later.',
    Copy.privateLabel: 'Private',
    Copy.openSettings: 'Open settings',
  };
}

class _MonStringsDelegate extends LocalizationsDelegate<MonStrings> {
  const _MonStringsDelegate();

  @override
  bool isSupported(Locale locale) => ['vi', 'en'].contains(locale.languageCode);

  @override
  Future<MonStrings> load(Locale locale) =>
      SynchronousFuture<MonStrings>(MonStrings(locale));

  @override
  bool shouldReload(covariant _MonStringsDelegate old) => false;
}

extension MonContextCopy on BuildContext {
  String t(Copy key) => MonStrings.of(this).text(key);
}
