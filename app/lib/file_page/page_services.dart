import 'dart:typed_data';

import 'package:truce_core/truce_core.dart';
import 'package:truce_files/truce_files.dart';

/// Deletes a file holding [bytes], so it can be undone.
typedef DeleteForUndo = Future<Result<UndoableDelete, DeleteFailure>> Function(
  ListedFile file,
  Uint8List bytes,
);

/// Changes the settings of a file on this device.
typedef EditSettings = Future<void> Function(
  FileKey file,
  FileSettings Function(FileSettings settings) change,
);

/// What every file page gets from the app, whatever page shows the file.
final class PageServices {
  /// [delete] deletes a file; [settingsOf] gives a file's settings,
  /// [editSettings] changes them. [reachOf] tells a folder's reach now,
  /// [reachSettled] once a running check of it is over. [openEdits]
  /// keeps a page's content as a folder goes or the app ends, waiting at
  /// most [endWait]. [fileClosed] is told as each page closes, e.g. so
  /// what shows next can be listed again.
  const PageServices({
    required this.delete,
    required this.settingsOf,
    required this.editSettings,
    required this.reachOf,
    required this.reachSettled,
    required this.openEdits,
    required this.endWait,
    required this.fileClosed,
  });

  final DeleteForUndo delete;
  final FileSettings Function(FileKey file) settingsOf;
  final EditSettings editSettings;
  final Reach Function(FolderId folder) reachOf;
  final Future<Reach> Function(FolderId folder) reachSettled;
  final OpenEdits openEdits;
  final Duration endWait;
  final void Function() fileClosed;
}
