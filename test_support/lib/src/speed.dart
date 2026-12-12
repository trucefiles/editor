import 'package:truce_core/truce_core.dart';

import 'test_helpers.dart';

/// A listing of the folder [id] with [files] files across 50 subfolders,
/// a minute apart: a camera folder of years of photos, for speed tests.
FolderState bigListing(FolderId id, {required int files}) {
  final start = DateTime(2020);
  final entries = [
    for (var index = 0; index < files; index++)
      FileEntry(
        path('${index % 50}/IMG_$index.md'),
        version: FileVersion(index),
        modified: start.add(Duration(minutes: index)),
        size: 0,
      ),
  ];
  return FolderState({
    id: Listed(
      FolderFound(
        files: {for (final entry in entries) entry.path: entry},
        conflicts: const {},
        subfolders: {for (var index = 0; index < 50; index++) path('$index')},
        unreadable: const [],
        marks: MarksFiles.none,
      ),
      listedAt: Moment.now(),
    ),
  });
}

/// How long the fastest of five runs of [run] took: the least disturbed
/// by other work on the machine.
Duration fastestOf(void Function() run) => [
  for (var round = 0; round < 5; round++)
    () {
      final watch = Stopwatch()..start();
      run();
      return watch.elapsed;
    }(),
].reduce((a, b) => a < b ? a : b);
