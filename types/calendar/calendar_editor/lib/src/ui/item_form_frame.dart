import 'package:flutter/material.dart';
import 'package:truce_calendar/truce_calendar.dart';
import 'package:truce_common_ui/truce_common_ui.dart';

import 'color_choice.dart';

/// The frame the event and task forms share: titled [title], with Save
/// that closes the form with [drafted], off while not [canSave]; it asks
/// before dropping changes ([changed]). In one column: the item's title
/// field [summary] (focused for a [newItem]), the kind's own [rows], its
/// [color] (changed by [onColor]), any [details] (e.g. a place), then
/// the [notes].
class ItemFormFrame<T> extends StatelessWidget {
  const ItemFormFrame({
    required this.title,
    required this.drafted,
    required this.changed,
    required this.summary,
    required this.newItem,
    required this.rows,
    required this.color,
    required this.onColor,
    required this.notes,
    this.canSave = true,
    this.details = const [],
    super.key,
  });

  final String title;
  final T Function() drafted;
  final bool Function() changed;
  final TextEditingController summary;
  final bool newItem;
  final List<Widget> rows;
  final EventColor? color;
  final void Function(EventColor? color) onColor;
  final TextEditingController notes;
  final bool canSave;
  final List<Widget> details;

  @override
  Widget build(BuildContext context) => LeaveCheck(
    changed: changed,
    child: Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          TextButton(
            onPressed: canSave ? () => Navigator.pop(context, drafted()) : null,
            child: const Text('Save'),
          ),
        ],
      ),
      body: PageWidth(
        builder: (_, padding) => ListView(
          padding: padding + const EdgeInsets.all(16),
          children: [
            TextField(
              controller: summary,
              autofocus: newItem,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            ...rows,
            const SizedBox(height: 16),
            ColorChoice(color: color, onColor: onColor),
            for (final detail in details) ...[
              const SizedBox(height: 8),
              detail,
            ],
            const SizedBox(height: 8),
            TextField(
              controller: notes,
              minLines: 2,
              maxLines: null,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
          ],
        ),
      ),
    ),
  );
}
