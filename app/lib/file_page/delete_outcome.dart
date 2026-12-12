import 'package:truce_files/truce_files.dart';

/// How deleting the open file ended.
sealed class DeleteOutcome {
  const DeleteOutcome();
}

/// A new file, without a file yet: dropped.
final class NewDropped extends DeleteOutcome {
  const NewDropped();
}

/// The file was deleted; [deleted] can write it back.
final class DeletedForUndo extends DeleteOutcome {
  const DeletedForUndo(this.deleted);

  final UndoableDelete deleted;
}

/// The file is gone already: nothing was deleted.
final class AlreadyGone extends DeleteOutcome {
  const AlreadyGone();
}

/// The file stopped taking edits (a bug); it is not deleted.
final class FileStopped extends DeleteOutcome {
  const FileStopped();
}

/// The file is still there, for [failure].
final class DeleteRefused extends DeleteOutcome {
  const DeleteRefused(this.failure);

  final DeleteFailure failure;
}
