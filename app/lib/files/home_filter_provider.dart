import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../folders/folder_selection.dart';
import 'file_type_selection.dart';
import 'home/home_filter.dart';

/// Which files home and All show: the folders and the file types picked.
final homeFilterProvider = Provider<HomeFilter>(
  (ref) => HomeFilter(
    folders: ref.watch(pickedFoldersProvider),
    types: ref.watch(pickedFileTypesProvider),
  ),
);
