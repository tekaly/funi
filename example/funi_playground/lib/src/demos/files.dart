import 'dart:convert';
import 'dart:typed_data';

import 'package:funi_ui/desktop_drop.dart';
import 'package:funi_ui/file_selector.dart';
import 'package:funi_ui/funi_ui_material.dart';

import '../kit.dart';
import '../l10n.dart';

/// The images openFile offers.
const playgroundImageTypes = XTypeGroup(
  label: 'images',
  extensions: ['png', 'jpg', 'jpeg', 'webp', 'gif', 'bmp'],
  mimeTypes: ['image/png', 'image/jpeg', 'image/webp', 'image/gif'],
  uniformTypeIdentifiers: ['public.image'],
  webWildCards: ['image/*'],
);

/// openFile, saveFile, DropTarget: files from and to the user, an image
/// opened shown by Image.memory.
class FilesDemo extends StatefulWidget {
  /// Creates the demo.
  const FilesDemo({super.key});

  @override
  State<FilesDemo> createState() => _FilesDemoState();
}

/// What is known of a file once read.
class _FileFacts {
  _FileFacts(this.name, this.mimeType, this.bytes);

  final String name;
  final String? mimeType;
  final Uint8List bytes;

  bool get isImage =>
      mimeType?.startsWith('image/') ??
      RegExp(
        r'\.(png|jpe?g|webp|gif|bmp)$',
        caseSensitive: false,
      ).hasMatch(name);

  static Future<_FileFacts> read(XFile file) async =>
      _FileFacts(file.name, file.mimeType, await file.readAsBytes());
}

class _FilesDemoState extends State<FilesDemo> {
  _FileFacts? _opened;
  String? _openStatus;
  String? _saveStatus;
  var _dragging = false;
  List<_FileFacts> _dropped = const [];

  Future<void> _open() async {
    final l10n = context.l10n;
    final file = await openFile(
      acceptedTypeGroups: const [playgroundImageTypes],
    );
    final facts = file == null ? null : await _FileFacts.read(file);
    if (!mounted) {
      return;
    }
    setState(() {
      _opened = facts ?? _opened;
      _openStatus = facts == null ? l10n.filesNoneChosen : null;
    });
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final bytes = Uint8List.fromList(utf8.encode(l10n.filesSavedText));
    final saved = await saveFile(
      XFile.fromData(bytes, name: 'funi.txt', mimeType: 'text/plain'),
    );
    if (!mounted) {
      return;
    }
    setState(() => _saveStatus = saved ? l10n.filesSaved : l10n.filesNotSaved);
  }

  Future<void> _drop(DropDoneDetails details) async {
    final dropped = [
      for (final file in details.files) await _FileFacts.read(file),
    ];
    if (mounted) {
      setState(() {
        _dropped = dropped;
        _dragging = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final opened = _opened;
    final openStatus = _openStatus;
    final saveStatus = _saveStatus;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          'openFile, Image.memory',
          note: l10n.filesOpenNote,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FilledButton.icon(
                onPressed: _open,
                icon: const Icon(Icons.upload_file),
                label: Text(l10n.filesOpen),
              ),
              if (openStatus != null) ...[
                const SizedBox(height: 8),
                Text(openStatus, style: theme.textTheme.bodySmall),
              ],
              if (opened != null) ...[
                const SizedBox(height: 12),
                InfoRow(l10n.filesName, opened.name),
                InfoRow(l10n.filesSize, l10n.filesBytes(opened.bytes.length)),
                InfoRow(l10n.filesType, opened.mimeType ?? '?'),
                if (opened.isImage) ...[
                  const SizedBox(height: 8),
                  Image.memory(
                    opened.bytes,
                    mimeType: opened.mimeType,
                    height: 160,
                    fit: BoxFit.contain,
                    semanticLabel: opened.name,
                  ),
                ],
              ],
            ],
          ),
        ),
        DemoSection(
          'saveFile',
          note: l10n.filesSaveNote,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OutlinedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.download),
                label: Text(l10n.filesSave),
              ),
              if (saveStatus != null) ...[
                const SizedBox(height: 8),
                Text(saveStatus, style: theme.textTheme.bodySmall),
              ],
            ],
          ),
        ),
        DemoSection(
          'DropTarget',
          note: l10n.filesDropNote,
          child: DropTarget(
            onDragEntered: (_) => setState(() => _dragging = true),
            onDragExited: (_) => setState(() => _dragging = false),
            onDragDone: _drop,
            child: Container(
              padding: const EdgeInsets.all(16),
              constraints: const BoxConstraints(minHeight: 120),
              decoration: BoxDecoration(
                color: _dragging
                    ? scheme.primaryContainer
                    : demoBackground(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _dragging ? scheme.primary : scheme.outlineVariant,
                  width: 2,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _dragging ? l10n.filesDropNow : l10n.filesDropHere,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleSmall,
                  ),
                  for (final file in _dropped)
                    InfoRow(file.name, l10n.filesBytes(file.bytes.length)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
