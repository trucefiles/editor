import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:truce_core/truce_core.dart';
import 'package:truce_editor/document_images/images_wiring.dart';
import 'package:truce_editor/file_page/page_services.dart';
import 'package:truce_editor/file_types/file_types.dart';
import 'package:truce_editor/folders/folders_controller.dart';
import 'package:truce_editor/platform/platform_wiring.dart';
import 'package:truce_editor/plugins/plugins_wiring.dart';
import 'package:truce_file_page/truce_file_page.dart';
import 'package:truce_files/truce_files.dart';
import 'package:truce_folders/truce_folders.dart';
import 'package:truce_markdown_images/truce_markdown_images.dart';
import 'package:truce_syncthing/truce_syncthing.dart';
import 'package:truce_test_support/truce_test_support.dart'
    show ResultUnwrap, path, tempFolder;
import 'package:truce_text_editing/truce_text_editing.dart';

export 'package:truce_test_support/truce_test_support.dart'
    show
        ResultUnwrap,
        WriteCreatingFolders,
        bytesOf,
        folderId,
        path,
        tempFolder;

/// Waits until [holds], for work whose end the test cannot see (files
/// written after a timer); fails once [timeout] has passed. Fixed waits
/// fail on a busy machine.
Future<void> eventually(
  FutureOr<bool> Function() holds, {
  Duration timeout = const Duration(seconds: 10),
}) async {
  final end = DateTime.now().add(timeout);
  while (!await holds()) {
    if (DateTime.now().isAfter(end)) fail('Not reached within $timeout');
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

/// The id of the Syncthing folder [folderAt] makes with [id].
FolderId folderId(String id) => FolderId('syncthing', id);

/// A Syncthing folder at [dir], its own Syncthing folder, with the
/// plugin id [id], as the app would show it once added; [saveFolders]
/// adds it, and [servicesFor] opens it.
Folder folderAt(Directory dir, {String id = 'f1'}) {
  final folder = Folder(
    id: folderId(id),
    name: 'Documents',
    color: 'teal',
    location:
        '${dir.path} (Syncthing folder ${Uri.file(dir.path).pathSegments.last})',
  );
  _directories[folder.id] = dir;
  return folder;
}

/// The directory of each folder [folderAt] made, by id; the last made.
final _directories = <FolderId, Directory>{};

/// Saves [folders], made by [folderAt], as the app's folder list, as if
/// the user had added them; done once [container]'s folder list has
/// loaded them.
Future<void> saveFolders(
  ProviderContainer container,
  List<Folder> folders,
) async {
  String rootOf(Folder folder) => 'r${folder.id.folder}';
  final state = SyncthingState(
    roots: {
      for (final folder in folders)
        rootOf(folder): SyncthingRoot(
          id: rootOf(folder),
          address: _addressOf(folder),
          host: _addressOf(folder),
        ),
    },
    folders: {
      for (final folder in folders)
        folder.id.folder: SyncthingDirectory(
          id: folder.id.folder,
          root: rootOf(folder),
          path: null,
        ),
    },
  );
  await container.read(folderListStoreProvider).save((
    folders: [
      for (final folder in folders)
        (id: folder.id, name: folder.name, color: folder.color),
    ],
    blobs: {'syncthing': state.toJson()},
  ));
  await container.read(foldersProvider.future);
}

Uri _addressOf(Folder folder) => Uri.file(_directories[folder.id]!.path);

/// No folder open for the editors' images: for tests that show or list
/// file types without opening folders. An image added fails.
final noImageFolders = documentImageStoresProvider.overrideWithValue(
  (folder) => throw StateError('No folder is open: $folder'),
);

/// The file types the app handles, with no folder open for their images.
ShownFileTypes<FilePageType> appFileTypes() {
  final container = ProviderContainer(overrides: [noImageFolders]);
  try {
    return container.read(fileTypesProvider);
  } finally {
    container.dispose();
  }
}

/// The app's type for a plain new document, with its editor.
EditableType appNewTextType() => appTextType(appFileTypes().forNew);

/// [type] as the text editing page opens it; a test asks only for a
/// text type.
EditableType appTextType(FilePageType type) => switch (type) {
  final EditableType type => type,
  ViewType() => throw StateError('$type opens on the view page.'),
};

/// A file as listed, of no file on disk.
ListedFile listedFile(
  Folder folder, {
  String name = 'a.md',
  int version = 0,
  DateTime? modified,
}) => ListedFile(
  folder: folder,
  path: path(name),
  type: appFileTypes().of(path(name))!.support,
  version: FileVersion(version),
  modified: modified ?? DateTime(2000),
  size: 0,
);

/// A file as if read, holding [text]; never read from a file.
FileText fileTextOf(
  Folder folder,
  String text, {
  String name = 'a.md',
  int version = 0,
  DateTime? modified,
}) => FileText(
  listedFile(folder, name: name, version: version, modified: modified),
  const TextFile.empty().withText(text),
);

/// Services for [folder], made by [folderAt], with backups at
/// [backupsPath], by default in their own temp folder. [wrote] hears the
/// paths of each write that landed.
FolderServices servicesFor(
  Folder folder, {
  String? backupsPath,
  void Function(Set<RelPath> paths)? wrote,
}) {
  final raw = syncthingFolderAt(_directories[folder.id]!);
  return folderServices(
    raw,
    reach: folderReach(raw.files),
    bounds: FileBounds(
      handles: appFileTypes().handles,
      keptApart: ImageNames.isKept,
    ),
    checkEvery: () => const Duration(seconds: 1),
    backupsPath: backupsPath ?? tempFolder().path,
    deviceId: '0123456789abcdef',
    wrote: wrote ?? (_) {},
  );
}

/// The directory [dir] as Syncthing's raw folder on this device, its own
/// Syncthing folder.
RawFolder syncthingFolderAt(Directory dir) {
  final disk = hostDisk();
  final address = Uri.file(dir.path);
  return SyncthingFolder(
    disk.open(address, tempName: SyncthingFolder.rules.tempFileName),
    disk.markersAt(address),
  );
}

/// The local-disk service, as the platform the tests run on has it.
LocalDisk hostDisk() {
  final container = ProviderContainer();
  try {
    return container.read(localDiskProvider);
  } finally {
    container.dispose();
  }
}

/// Drafts in their own temp folder.
FileDrafts tempDrafts() => FileDrafts(tempFolder());

/// What the folders hold, listed now (or [listedAt]) with [files]:
/// [folders] (by default those of [files] and [failed]); those of
/// [failed] could not be listed, and the folders [unreadable] inside
/// them (by folder) could not be read.
FolderContents contentsFinding(
  List<ListedFile> files, {
  List<Folder>? folders,
  Map<FolderId, List<RelPath>> unreadable = const {},
  Map<Folder, StoreError> failed = const {},
  Moment? listedAt,
}) {
  final shown =
      folders ??
      {for (final file in files) file.folder, ...failed.keys}.toList();
  final at = listedAt ?? Moment.now();
  return FolderContents(
    FolderState({
      for (final folder in shown)
        folder.id: switch (failed[folder]) {
          final error? => ListingFailed(error),
          null => Listed(
            FolderFound(
              files: {
                for (final file in files)
                  if (file.folder.id == folder.id)
                    file.path: FileEntry(
                      file.path,
                      version: file.version,
                      modified: file.modified,
                      size: file.size,
                    ),
              },
              conflicts: const {},
              subfolders: const {},
              unreadable: unreadable[folder.id] ?? const [],
              marks: MarksFiles.none,
            ),
            listedAt: at,
          ),
        },
    }),
    folders: shown,
    types: appFileTypes(),
  );
}

/// Adds the folder [inside] the directory [root] (all of it if `null`), as
/// a Syncthing folder with [root] as its Syncthing folder, through the
/// folder list of [container]; the folder added.
Future<Folder> addSyncthingFolder(
  ProviderContainer container,
  Directory root, {
  RelPath? inside,
}) async {
  final plugin =
      container.read(folderPluginsProvider).of('syncthing') as SyncthingPlugin;
  final address = Uri.file(root.path);
  return addFolderOf(
    container,
    plugin,
    plugin.candidate(address, address, inside),
  );
}

/// Adds the folder [candidate] names, of [plugin], through the folder list
/// of [container]; the folder added.
Future<Folder> addFolderOf(
  ProviderContainer container,
  FolderPlugin plugin,
  PluginFolderCandidate candidate,
) async {
  await container.read(foldersProvider.future);
  final added = await container.read(foldersProvider.notifier).add(plugin, [
    (candidate: candidate, name: 'Documents', color: 'teal'),
  ]);
  return added.value.single;
}

/// No file type does anything as its files move or are restored.
FileArrivals noArrivals() => FileArrivals(appFileTypes().detector);

/// The edit that makes [after] of [before], as an editor sends it.
TextEdit editTo(String before, String after) =>
    TextEdit(before, textChange(before, after));

/// What a file page gets, for tests: every folder reachable, nothing
/// deleted, default settings; pages kept in [openEdits], [fileClosed]
/// told as each closes.
PageServices testPageServices({
  OpenEdits? openEdits,
  void Function()? fileClosed,
}) => PageServices(
  delete: (_, _) async => const Err(DeleteNotDone(StoreError.notFound)),
  settingsOf: (_) => FileSettings.defaults,
  editSettings: (_, _) async {},
  reachOf: (_) => Reach.reachable,
  reachSettled: (_) async => Reach.reachable,
  openEdits: openEdits ?? OpenEdits(),
  endWait: const Duration(seconds: 1),
  fileClosed: fileClosed ?? () {},
);
