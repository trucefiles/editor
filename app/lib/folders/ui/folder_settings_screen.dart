import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:truce_common_ui/truce_common_ui.dart';
import 'package:truce_core/truce_core.dart';
import 'package:truce_folders/truce_folders.dart';

import '../../common/snack.dart';
import '../../document_images/ui/remove_unused_images_tile.dart';
import '../../files/home/ui/recently_edited_tiles.dart';
import '../../plugins/plugins_wiring.dart';
import '../folder_actions.dart';
import 'folder_color_picker.dart';
import 'folder_error_text.dart';
import 'folder_notices_view.dart';

/// A folder's settings: its name and color (leaving with unsaved changes
/// asks first); where it is, its kind (the plugin), and what its plugin
/// tells about it; whether its images show in Recently edited (on
/// change); the cleanup of its unused images.
class FolderSettingsScreen extends ConsumerStatefulWidget {
  const FolderSettingsScreen(this.folder, {super.key});

  final Folder folder;

  @override
  ConsumerState<FolderSettingsScreen> createState() =>
      _FolderSettingsScreenState();
}

class _FolderSettingsScreenState extends ConsumerState<FolderSettingsScreen> {
  late final _name = TextEditingController(text: widget.folder.name);
  late String _color = widget.folder.color;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Saves the name and color, once at a time, if the name is one.
  Future<void> _save() async {
    final name = Folder.nameFrom(_name.text);
    if (name == null || _busy) return;
    setState(() => _busy = true);
    final saved = await ref
        .read(folderActionsProvider)
        .change(widget.folder.copyWith(name: name, color: _color));
    if (!mounted) return;
    setState(() => _busy = false);
    switch (saved) {
      case Ok():
        Navigator.pop(context);
      case Err(:final error):
        showSnack(context, error.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final folder = widget.folder;
    final plugin = ref.watch(folderPluginsProvider).of(folder.id.plugin);
    final small = Theme.of(context).textTheme.bodySmall;
    return LeaveCheck(
      changed: () => _changed,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Folder'),
          actions: [
            ValueListenableBuilder(
              valueListenable: _name,
              builder: (context, typed, _) => TextButton(
                onPressed: _busy || Folder.nameFrom(typed.text) == null
                    ? null
                    : _save,
                child: const Text('Save'),
              ),
            ),
          ],
        ),
        body: PageWidth(
          builder: (_, padding) => ListView(
            padding: padding + const EdgeInsets.all(16),
            children: [
              Text(folder.location, style: small),
              Text('${plugin.name}: ${plugin.helpLine}', style: small),
              FolderNoticesView(folder),
              const SizedBox(height: 12),
              TextField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Name'),
                onSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 16),
              FolderColorPicker(
                selected: _color,
                onPicked: (color) => setState(() => _color = color),
              ),
              const SizedBox(height: 16),
              UneditedInRecentTile(folder.id),
              RemoveUnusedImagesTile(folder.id),
            ],
          ),
        ),
      ),
    );
  }

  /// Whether the name or color differs from the folder's.
  bool get _changed =>
      Folder.nameFrom(_name.text) != widget.folder.name ||
      _color != widget.folder.color;
}
