import 'dart:ui' show AppExitResponse;

import 'package:flutter/widgets.dart';
import 'package:truce_folders/truce_folders.dart';

import 'discard_dialog.dart';
import 'page_close.dart';

/// What the question to drop a page's content says: its [title] and
/// [message], and [discard], the choice that drops it.
typedef DiscardTexts = ({String title, String message, String discard});

/// How a file page leaves and lets the app quit: once its content is
/// kept, or the user drops what can be kept nowhere.
mixin PageLeaving<T extends StatefulWidget> on State<T> {
  /// Whether the user may go for [reason]: once the content is kept, or
  /// the user drops it when [askToDiscard].
  Future<bool> mayGo(SecureReason reason, Future<bool> Function() askToDiscard);

  /// What the question to drop the content says.
  DiscardTexts get discardTexts;

  /// Leaves once the content is kept (see [mayGo]).
  Future<void> leave() async {
    if (await mayGo(SecureReason.close, _askToDiscard) && mounted) {
      closeIfOnTop(context);
    }
  }

  /// On desktop: quits once the content is kept, or the user drops it.
  Future<AppExitResponse> onExitRequested() async =>
      await mayGo(SecureReason.exit, _askToDiscard)
      ? AppExitResponse.exit
      : AppExitResponse.cancel;

  Future<bool> _askToDiscard() async {
    final texts = discardTexts;
    return mounted &&
        await askToDiscard(
          context,
          title: texts.title,
          message: texts.message,
          discard: texts.discard,
        );
  }
}
