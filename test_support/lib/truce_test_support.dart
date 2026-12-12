/// Test doubles and helpers for tests of code built on `truce_core`.
///
/// The fake plugin ([FakePlugin] with folders in memory, its rules
/// [FakeSyncRules], [FakeConflictSource]) lets generic code be tested
/// without any real sync tool or files on disk; the fake file
/// type ([FakeFileType]) without any real file type.
library;

export 'src/fake_conflict_source.dart';
export 'src/fake_copy_names.dart';
export 'src/fake_file_type.dart';
export 'src/fake_folder_markers.dart';
export 'src/fake_live_changes.dart';
export 'src/fake_picking.dart';
export 'src/fake_plugin.dart';
export 'src/fake_sync_rules.dart';
export 'src/machine_run.dart';
export 'src/manual_timers.dart';
export 'src/memory_file_store.dart';
export 'src/speed.dart';
export 'src/spy_file_store.dart';
export 'src/test_helpers.dart';
