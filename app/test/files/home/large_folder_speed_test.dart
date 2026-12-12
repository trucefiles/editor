import 'package:flutter_test/flutter_test.dart';
import 'package:truce_editor/files/home/home_filter.dart';
import 'package:truce_editor/files/home/home_lists.dart';
import 'package:truce_files/truce_files.dart';
import 'package:truce_folders/truce_folders.dart';
import 'package:truce_test_support/truce_test_support.dart';

import '../../support.dart' show appFileTypes;

/// How many files a big photo folder holds, well past a normal one: a
/// camera folder of years of photos.
const _files = 50000;

/// The budget for Home's lists of those files: the filter, Recently
/// edited and All files by name. It took about 60 ms here, with the
/// app's other tests running beside it; CI runners are about three times
/// slower, so this leaves a wide margin.
const _homeBudget = Duration(milliseconds: 400);

final _types = appFileTypes();

final _folder = Folder(
  id: folderId('camera'),
  name: 'Camera',
  color: 'teal',
  location: 'fake:camera',
);

void main() {
  final state = bigListing(_folder.id, files: _files);
  FolderFiles listed() => FolderFiles(state, folders: [_folder], types: _types);

  test("Home's lists of $_files files come within budget", () {
    final shown = listed();
    final files = shown.files;
    late Recent recent;
    late List<FileSection> sections;

    final took = fastestOf(() {
      final filtered = HomeFilter(folders: {_folder.id}).of(files);
      recent = recentOf(
        filtered,
        isPinned: (file) => false,
        counts: (file) => true,
        count: 20,
      );
      sections = sectionsByName(filtered, folders: [_folder]);
      shown.findFile(files.last.key);
    });

    expect(recent.newest, hasLength(20));
    expect(sections, hasLength(50));
    expect(took, lessThan(_homeBudget));
  });
}
