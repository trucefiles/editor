import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workmanager/workmanager.dart';

import '../../alerts/alert_check_job.dart';
import '../../alerts/alert_check_wiring.dart';
import '../../storage/app_start.dart';

const _check = 'io.github.trucefiles.editor.alert_check';

/// How often the background check runs, about.
const alertCheckEvery = Duration(hours: 2);

/// The alerts' background check ([alertCheckOf]) as a periodic job of
/// Android's WorkManager: it runs about every [alertCheckEvery], with the
/// app closed too (the system batches it with other work, and may run it
/// later to save battery).
final class AndroidAlertCheckJob implements AlertCheckJob {
  late final Future<void> _ready = Workmanager().initialize(runAlertCheck);

  @override
  Future<void> schedule() async {
    await _ready;
    await Workmanager().registerPeriodicTask(
      _check,
      _check,
      frequency: alertCheckEvery,
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
    );
  }

  @override
  Future<void> cancel() async {
    await _ready;
    await Workmanager().cancelByUniqueName(_check);
  }
}

/// Where the system starts the background check, on an isolate of its
/// own with the app's wiring and no screens.
@pragma('vm:entry-point')
void runAlertCheck() => Workmanager().executeTask((_, _) async {
  final container = ProviderContainer(overrides: await loadAppStart());
  try {
    await alertCheckOf(container).run();
  } finally {
    container.dispose();
  }
  return true;
});
