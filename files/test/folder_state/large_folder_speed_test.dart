import 'package:test/test.dart';
import 'package:truce_files/truce_files.dart';
import 'package:truce_folders/truce_folders.dart';
import 'package:truce_test_support/truce_test_support.dart';

import '../support/fake_shown_type.dart';

/// How many files a big photo folder holds, well past a normal one: a
/// camera folder of years of photos.
const _files = 50000;

/// The budget for what each listing of such a folder costs the screens:
/// the files shown, newest first. It took about 12 ms here; CI runners
/// are about three times slower, so this leaves a wide margin.
const _listBudget = Duration(milliseconds: 100);

final _types = ShownFileTypes([const FakeShownType()]);

final _folder = Folder(
  id: folderId('camera'),
  name: 'Camera',
  color: 'teal',
  location: 'fake:camera',
);

void main() {
  final state = bigListing(_folder.id, files: _files);
  FolderFiles listed() => FolderFiles(state, folders: [_folder], types: _types);

  test('a folder of $_files files is listed for the screens within budget', () {
    expect(listed().files, hasLength(_files));

    final took = fastestOf(() => listed().files);

    expect(took, lessThan(_listBudget));
  });
}
