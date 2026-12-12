import 'dart:async';

import 'package:truce_core/truce_core.dart';
import 'package:truce_file_page/truce_file_page.dart';
import 'package:truce_files/truce_files.dart';
import 'package:truce_folders/truce_folders.dart';
import 'package:truce_text_editing/truce_text_editing.dart';

import 'page_services.dart';
import 'text_edit_page_controller.dart';

/// Runs an action on the open file, created first for a new
/// file; if there is none, the action doesn't run and the user is told
/// why.
typedef WithFile = Future<void> Function(
  FutureOr<void> Function(ListedFile file) action,
);

/// One open file's page model, built by [FilePages]: its [type],
/// the editor's [part] and [view], the [session] joining its owners, and
/// the [controller] the screen shows.
final class FilePage {
  FilePage._(
    this.type,
    this.part,
    this.view,
    this.session,
    this.controller,
    this._leaveOpenEdits,
    this._closed,
  );

  final EditableType type;
  final EditorPart part;
  final EditorView view;
  final TextEditSession session;
  final TextEditPageController controller;
  final void Function() _leaveOpenEdits;
  final void Function() _closed;

  /// Closes the page; its edits are kept first, as far as they can be.
  /// Tells [FilePages.fileClosed] once securing began, not after: its
  /// last save needs no wait, as every own write is checked on its own.
  Future<void> close() {
    part.dispose();
    controller.dispose();
    // Also after a leave that kept the edits: the screen may also go
    // without one (its route removed), and a second answer is quick. It
    // stays an open file until then, so a folder change waits for it.
    final secured = session.secure(SecureReason.close).whenComplete(() {
      _leaveOpenEdits();
      session.dispose();
    });
    _closed();
    return secured;
  }
}

/// Builds the page model of each open file from the app's parts: the
/// one place that puts a page together.
final class FilePages {
  /// [services]: what every file page gets. [filesOf] and [draftsOf]
  /// give a folder's files and drafts. [create] and [move] create and
  /// move a file's file. [arrivals]: how a file arrives as a past version
  /// is restored into it.
  FilePages({
    required this.services,
    required this.create,
    required this.move,
    required this.filesOf,
    required this.draftsOf,
    required this.arrivals,
  });

  final PageServices services;
  final FileCreator create;
  final FileMover move;
  final TextFiles Function(Folder folder) filesOf;
  final FileDrafts Function(Folder folder) draftsOf;
  final FileArrivals arrivals;

  /// The page of [file], of [type], as read just before; the editor runs
  /// actions on its file through [withFile].
  FilePage open(
    FileText file, {
    required EditableType type,
    required WithFile withFile,
  }) => _open(
    type,
    ExistingFile(file),
    view: services.settingsOf(file.key).view,
    withFile: withFile,
  );

  /// The page of a new file [made], to go into [place].
  FilePage openNew(
    FilePlace place, {
    required NewFileChoice<EditableType> made,
    required WithFile withFile,
  }) {
    final type = made.type;
    return _open(
      type,
      NewFile(place, type: type, start: made.kind.startText),
      view: FileSettings.defaults.view,
      withFile: withFile,
    );
  }

  /// The page of a file of [type] whose [file] is where it starts,
  /// shown as [view] keeps.
  FilePage _open(
    EditableType type,
    PageFile file, {
    required ViewSettings view,
    required WithFile withFile,
  }) {
    final (opened, newFile) = switch (file) {
      ExistingFile(file: final file) => (file, null),
      NewFile() => (null, file),
    };
    // Made below, over the session; the editor tells view changes only
    // once the page is open, so after it is made.
    late final TextEditPageController controller;
    final editor = type.openEditor(
      (
        text: switch (file) {
          ExistingFile(:final file) => file.text,
          NewFile(:final start) => start,
        },
        version: opened?.seen.version,
        view: view,
        // Not yet kept as a conflict copy: only an unreachable folder
        // makes it read only.
        readOnly: services.reachOf(file.folder.id) == Reach.unreachable,
        isNew: opened == null,
      ),
      EditorPage(
        keepView: (change) => controller.keepSettings(
          (settings) => settings.withView(change(settings.view)),
        ),
        withFile: withFile,
      ),
    );
    final session = TextEditSession(
      file,
      TextEditEffects(
        newFile: newFile,
        filesOf: filesOf,
        draftsOf: draftsOf,
        create: create,
        mover: move,
      ),
      editor.part.editor,
      merge: type.textMerge,
      arrivals: arrivals,
    );
    FolderId folder() => session.file.folder.id;
    controller = TextEditPageController(
      session,
      reach: () => services.reachOf(folder()),
      reachSettled: () => services.reachSettled(folder()),
      backUp: (text) async => switch (session.read) {
        final file? => await filesOf(file.folder).backUpCurrent(file, text),
        null => const Err(StoreError.notFound),
      },
      delete: services.delete,
      settingsOf: services.settingsOf,
      editSettings: services.editSettings,
      endWait: services.endWait,
    );
    // Shows the file only to read while it can't be edited.
    controller.addListener(
      () => editor.part.showReadOnly(readOnly: controller.readOnly),
    );
    final leaveOpenEdits = services.openEdits.add(
      folder: folder,
      secure: session.secure,
      secureForExit: session.secureForExit,
    );
    return FilePage._(
      type,
      editor.part,
      editor.view,
      session,
      controller,
      leaveOpenEdits,
      services.fileClosed,
    );
  }
}
