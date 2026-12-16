import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/moment_photo.dart';

const avatarIcons = [
  Icons.person_outline_rounded,
  Icons.wb_sunny_outlined,
  Icons.nightlight_outlined,
  Icons.local_florist_outlined,
  Icons.pets_outlined,
];

Future<String?> pickAvatar() async {
  final file = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 1024,
    maxHeight: 1024,
    requestFullMetadata: false,
  );
  if (file == null) return null;
  if (await file.length() > 12 * 1024 * 1024) throw const FormatException();
  return encodeAvatar(await file.readAsBytes());
}

// Render only a square thumbnail. Original file names and EXIF stay off Firestore.
Future<String> encodeAvatar(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  try {
    final image = (await codec.getNextFrame()).image;
    try {
      final side = math.min(image.width, image.height).toDouble();
      final crop = Rect.fromLTWH(
        (image.width - side) / 2,
        (image.height - side) / 2,
        side,
        side,
      );
      final recorder = ui.PictureRecorder();
      const size = 160;
      Canvas(recorder).drawImageRect(
        image,
        crop,
        const Rect.fromLTWH(0, 0, 160, 160),
        Paint()..filterQuality = FilterQuality.medium,
      );
      final picture = recorder.endRecording();
      try {
        final thumb = await picture.toImage(size, size);
        try {
          final png = await thumb.toByteData(format: ui.ImageByteFormat.png);
          if (png == null) throw const FormatException();
          final encoded = base64Encode(
            png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
          );
          if (encoded.length > 150000) throw const FormatException();
          return encoded;
        } finally {
          thumb.dispose();
        }
      } finally {
        picture.dispose();
      }
    } finally {
      image.dispose();
    }
  } finally {
    codec.dispose();
  }
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar(this.icon, this.photo, {super.key, this.size = 76});
  final int icon;
  final String? photo;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fallback = ColoredBox(
      color: colors.primaryContainer,
      child: Icon(
        avatarIcons[icon],
        size: size * .52,
        color: colors.onPrimaryContainer,
      ),
    );
    Widget child = fallback;
    if (photo == 'demo:avatar') {
      child = const MomentPhoto(Shot.minh);
    } else if (photo != null) {
      try {
        child = Image.memory(
          base64Decode(photo!),
          fit: BoxFit.cover,
          cacheWidth: 160,
          cacheHeight: 160,
          errorBuilder: (_, _, _) => fallback,
        );
      } on FormatException {
        child = fallback;
      }
    }
    return ClipOval(
      child: SizedBox.square(dimension: size, child: child),
    );
  }
}
