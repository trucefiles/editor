import 'package:truce_files/truce_files.dart';

import 'page_services.dart';
import 'view_page_controller.dart';

/// One view page's model, built by [ViewPages]: the [controller] the
/// screen shows.
final class ViewPage {
  ViewPage._(this.controller, this._leaveOpenEdits, this._closed);

  final ViewPageController controller;
  final void Function() _leaveOpenEdits;
  final void Function() _closed;

  /// Closes the page; a new file is written first, as far as it can be.
  /// Completes with the new file this page added, as it is now
  /// ([ViewPageController.written]); `null` if there is none.
  Future<ListedFile?> close() async {
    _closed();
    try {
      await controller.close();
      return controller.written;
    } finally {
      _leaveOpenEdits();
      controller.dispose();
    }
  }
}

/// Builds the model of each view page from the app's parts: the one
/// place that puts one together.
final class ViewPages {
  /// [work] is what a shown file's owner works with; [services]: what
  /// every file page gets.
  ViewPages({required this.work, required this.services});

  final ShownWork work;
  final PageServices services;

  /// The page of [file], as listed just before.
  ViewPage open(ListedFile file) => _page(shownFileOwner(file, work));

  /// The page of [file], a new one the user just added.
  ViewPage openNew(NewShownFile file) => _page(newShownFileOwner(file, work));

  ViewPage _page(ShownFileOwner owner) {
    final controller = ViewPageController(
      owner,
      read: work.reload,
      reachOf: services.reachOf,
      reachSettled: services.reachSettled,
      delete: services.delete,
      settingsOf: services.settingsOf,
      editSettings: services.editSettings,
      endWait: services.endWait,
    );
    final leave = services.openEdits.add(
      folder: () => controller.folder,
      secure: (reason) => controller.keep(reason),
      secureForExit: controller.keepForExit,
    );
    return ViewPage._(controller, leave, services.fileClosed);
  }
}
