<p align="center">
  <img src="app/linux/flatpak/io.github.trucefiles.editor.svg" width="96" alt="Truce Editor icon">
</p>

<h1 align="center">Truce Editor</h1>

<p align="center">
  Your documents, shared between your devices and people,<br>
  with no server in the middle.
</p>

<p align="center">
  <img src="docs/images/screenshot.png" width="720" alt="Truce Editor showing a grid of documents">
</p>

<p align="center">
  <a href="docs/features.md"><b>See all features in pictures →</b></a>
</p>

## Why Truce

- **Your files never leave your devices.** Devices sync directly with
  each other, peer to peer, through [Syncthing](https://syncthing.net).
  No account, no cloud, no server in the middle.
- **Works anywhere, even offline.** Each device syncs with whichever
  others it can reach: at home, across the internet, or over a phone's
  hotspot with no internet at all. Edit away; it all comes together
  later.
- **Nothing is lost when two people edit at once.** Truce spots the
  clash, shows both versions side by side and lets you choose. Calendars
  merge with one tap. Backups let you go back up to 7 days.
- **Plain files that are yours.** Documents are ordinary Markdown, text
  and calendar files in your own folders. Truce changes only what you
  edit, so any other app can still open them.
- **Share each folder with whom you like.** One folder just for you,
  one with your family for the shopping list and the calendar, one with
  your team.

## What you can do

- **Write notes, lists and checklists** in Markdown: edit them as you
  see them, with lists, styles, pictures and drag and drop, or as raw
  Markdown. Plain text files too.
- **Keep shared calendars** of events and tasks: month, week, day,
  schedule and task views, repeating events, alerts that ring on your
  phone or desktop, time zones, a health calendar with a cycle estimate,
  and one tab with all your calendars. Import events from other apps.
- **Keep photos and pictures** beside your documents, with location
  data taken out and large ones made smaller if you like.
- **Find things fast**: pin what matters, color files, filter by folder
  or type, search across everything, and see a file's details in File
  info.
- **Undo, redo and go back**: backups of each file are kept for up to 7 days,
  to compare and restore, and a deleted file can come back.
- **On Android and Linux** (Flatpak). Windows, macOS and iOS may
  follow.

Truce is in early development (0.x), so expect changes between versions.
See what's [coming](#whats-coming) and the
[known limitations](docs/known-limitations.md).

## Install

Grab the APK (Android) or the Flatpak (Linux) from the
[latest release](https://github.com/trucefiles/editor/releases/latest).
You need Syncthing running on your devices, with a shared folder for your
documents.

To check a download, compare it with `SHA256SUMS` from the same release.
The APK is signed with the key whose certificate SHA-256 is in
[`app/android/release-certificate-sha256.txt`](app/android/release-certificate-sha256.txt).

```sh
sha256sum --check --ignore-missing SHA256SUMS
flatpak install --user truce-editor-vX.Y.Z.flatpak
```

On Linux, `--background` starts Truce in the tray, e.g. at login, when
"Keep running in tray" is on in Settings:

```sh
flatpak run io.github.trucefiles.editor --background
```

## What's coming

- Merge help for Markdown and text: Truce suggests a merged version of
  a conflict for you to accept.
- More kinds of files, and Windows, macOS and iOS.

## Markdown support

See [docs/markdown.md](docs/markdown.md) for what Truce follows from the
Markdown standard and where it differs.

## Known limitations

See [docs/known-limitations.md](docs/known-limitations.md).

## Development

Truce is a Flutter app in a Dart pub workspace: pure Dart packages for
the files, folders and each file type, Flutter packages for their
screens, and the app that wires them together. Sync tools are plugins,
so others can follow Syncthing.

See [docs/development.md](docs/development.md) for the packages, how
they depend on each other, and how to run the checks.

## Contributing and security

Ideas, bug reports and pull requests are welcome: see
[CONTRIBUTING.md](CONTRIBUTING.md). Found a security issue? Please report
it privately, as described in [SECURITY.md](SECURITY.md).

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).
