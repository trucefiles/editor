import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/choice_tile.dart';
import '../../platform/platform_wiring.dart';
import '../../settings/device_settings_controller.dart';
import '../alert_style.dart';

/// Whether alerts may show now; asked again when the settings open.
final _mayNotifyProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(alertPermissionsProvider).mayNotify(),
);

/// Settings rows with how calendar alerts ring on this device, or that
/// they are off, and a line to let them show while notifications are
/// off.
class AlertStyleTile extends ConsumerWidget {
  const AlertStyleTile({super.key});

  static String _label(AlertStyle style) => switch (style) {
    AlertStyle.notification => 'Notification',
    AlertStyle.alarm => 'Alarm',
    AlertStyle.off => 'Off',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = ref.watch(
      deviceSettingsProvider.select((s) => s.requireValue.alertStyle),
    );
    final styles = ref.watch(alertStylesProvider);
    final permissions = ref.watch(alertPermissionsProvider);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ChoiceTile(
          title: 'Calendar alerts',
          subtitle: _label(style),
          choices: styles,
          labelOf: _label,
          current: style,
          note: styles.contains(AlertStyle.alarm)
              ? 'An alarm rings full screen until you stop it.'
              : null,
          onChosen: (style) async {
            await ref
                .read(deviceSettingsProvider.notifier)
                .change((settings) => settings.copyWith(alertStyle: style));
            if (style == AlertStyle.alarm) {
              await permissions.askForFullScreen();
            }
          },
        ),
        if (style.rings && ref.watch(_mayNotifyProvider).value == false)
          ListTile(
            title: const Text('Alerts are silent'),
            subtitle: const Text(
              'Notifications are off for this app. Tap to allow them.',
            ),
            onTap: () async {
              await permissions.askToNotify();
              ref.invalidate(_mayNotifyProvider);
            },
          ),
      ],
    );
  }
}
