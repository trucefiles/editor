# Development

Truce is a Dart pub workspace. Sync tools live in `plugins/` and file
types in `types/`, each in a folder of its own. A package only uses the
ones below it:

```
app → document_editor, calendar_editor, image_view
    → file_page and the file types → text_editing → files → folders → core
```

Each sync tool's package sits beside core and only the app's sync-tool
wiring uses it. The coding standards are in [CLAUDE.md](../CLAUDE.md).

## Packages

Pure Dart, no UI:

- `core`: files, sync-tool interfaces and conflict handling; nothing
  specific to one sync tool or file type.
- `folders`: the folders the user adds, their files through each sync
  tool, and how their changes are followed.
- `files`: the files in those folders, as bytes, with their settings,
  drafts, backups and conflicts.
- `text_editing`: what every file type whose files are text shares: the
  open text file's owner, editing, undo and saving.
- `images`: pictures made ready to keep (their kind found, location
  data taken out, large ones made smaller), and what a picture's header
  and EXIF data tell.
- `types/markdown/markdown`: Markdown documents, read into a doc tree,
  edited and written back block by block.
- `types/markdown/markdown_images`: the pictures Markdown documents
  show, kept in each folder's `document-images` folder.
- `types/plain_text/plain_text`: plain text files.
- `types/calendar/calendar`: calendars (`.ics`) of events and tasks,
  written back block by block, merged item by item, with repeats, time
  zones and alerts.
- `types/calendar/calendar_alerts`: which calendar alerts ring when.
- `types/image/image_file`: pictures as files of their own.
- `plugins/syncthing/syncthing`, `plugins/local_folder/local_folder`:
  each sync tool's conventions behind core's interfaces.

Flutter:

- `file_page`: what a file type's view gets from the file's page.
- `common_ui`: UI parts with no app logic (the card grid, the page
  width, the picture viewer).
- `types/document_editor`: editing text documents on super_editor.
- `types/calendar/calendar_editor`: the calendar views and forms.
- `types/image/image_view`: how pictures show, and adding one.
- `plugins/syncthing/syncthing_ui`, `plugins/local_folder/local_folder_ui`:
  each sync tool's page for adding folders.
- `app`: screens, view models, platform code, and the wiring that picks
  the file types and sync tools.

For tests only: `test_support` (a fake sync tool, an in-memory file
store), `editor_test_support` (the editor's test helpers). `lints` holds
the analyzer settings of every package.

## Checks

Needs Flutter 3.47.7. From the repository root:

```sh
flutter pub get --enforce-lockfile
dart format .
flutter analyze --fatal-infos
for p in core folders files text_editing images \
    types/markdown/markdown types/markdown/markdown_images \
    types/plain_text/plain_text types/calendar/calendar \
    types/calendar/calendar_alerts types/image/image_file \
    plugins/syncthing/syncthing plugins/local_folder/local_folder; do
  (cd "$p" && dart test) || { echo "Failed: $p"; break; }
done
# Alert times across a summer time change.
(cd types/calendar/calendar && TZ=Europe/Berlin dart test test/alerts_test.dart)
for p in common_ui types/document_editor types/calendar/calendar_editor \
    types/image/image_view plugins/syncthing/syncthing_ui \
    plugins/local_folder/local_folder_ui app; do
  (cd "$p" && flutter test) || { echo "Failed: $p"; break; }
done
```

The app's UI tests run on Linux, each file on its own (CI joins them
into one file, so the app is built once). The tray test needs a session
bus, hence `dbus-run-session`:

```sh
cd app && dbus-run-session -- xvfb-run --auto-servernum \
    flutter test integration_test -d linux
```

The Android tests (`app/integration_test/android`) need an Android
device or emulator; a Linux run starts the app for them once more but
runs none. CI runs them only when
started by hand, in the Android tests workflow:

```sh
cd app && flutter test integration_test/android -d <device>
```
