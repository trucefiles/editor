/// The system's job that runs the alerts' background check
/// (`alert_check.dart`) with the app closed, where there is one.
abstract interface class AlertCheckJob {
  /// Asks the system to run the check from now on, now and then; a job
  /// asked before takes the new terms.
  Future<void> schedule();

  /// Asks the system to run the check no more.
  Future<void> cancel();
}
