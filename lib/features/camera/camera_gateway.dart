import 'package:material_ui/material_ui.dart';

import '../../core/design/mon_tokens.dart';
import '../../core/l10n/mon_strings.dart';

/// CAM-01 navigation gateway. No camera permission or media capture in M01.
class CameraGateway extends StatelessWidget {
  const CameraGateway({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MonColors.cameraBackground,
      appBar: AppBar(
        backgroundColor: MonColors.cameraBackground,
        foregroundColor: Colors.white,
        leading: const CloseButton(key: ValueKey('camera-close')),
        title: const Text('MON.'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(MonSpace.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: MonSpace.maxContentWidth,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(MonSpace.xl),
                    decoration: BoxDecoration(
                      color: const Color(0xFF353439),
                      borderRadius: BorderRadius.circular(MonRadius.lg),
                    ),
                    child: const Icon(
                      Icons.photo_camera_outlined,
                      color: MonColors.primary,
                      size: 72,
                    ),
                  ),
                  const SizedBox(height: MonSpace.lg),
                  Text(
                    context.t(Copy.cameraTitle),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: MonSpace.md),
                  Text(
                    context.t(Copy.cameraBody),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFE2DCE7),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: MonSpace.xl),
                  FilledButton(
                    key: const ValueKey('camera-back'),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(context.t(Copy.back)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
