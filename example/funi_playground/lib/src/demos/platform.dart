import 'package:funi_demo_fonts/funi_demo_fonts.dart'
    show jetBrainsMonoFontFamily;
import 'package:funi_markdown/funi_markdown.dart';
import 'package:funi_ui/funi_ui_material.dart';
import 'package:funi_ui/funi_ui_web.dart';
import 'package:funi_ui/link.dart';
import 'package:funi_ui/services.dart';
import 'package:funi_ui/url_launcher.dart';

import '../kit.dart';
import '../l10n.dart';

/// The page the link demos open: the funi repository.
final playgroundRepositoryUri = Uri.parse('https://github.com/tekaly/funi');

/// The page launchUrl opens: the funi landing page.
final playgroundSiteUri = Uri.parse('https://funi.wannahub.net/');

/// Link and launchUrl: a link the browser follows (and search engines
/// see), a page opened from code.
class LinkDemo extends StatefulWidget {
  /// Creates the demo.
  const LinkDemo({super.key});

  @override
  State<LinkDemo> createState() => _LinkDemoState();
}

class _LinkDemoState extends State<LinkDemo> {
  bool? _launched;

  Future<void> _launch() async {
    final launched = await launchUrl(playgroundSiteUri);
    if (mounted) {
      setState(() => _launched = launched);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final launched = _launched;
    Widget link(String label, LinkTarget target) => Link(
      uri: playgroundRepositoryUri,
      target: target,
      builder: (context, followLink) {
        final text = Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            label,
            style: theme.textTheme.bodyLarge.copyWith(
              color: scheme.primary,
              decoration: TextDecoration.underline,
              decorationColor: scheme.primary,
            ),
          ),
        );
        // html: an <a href> around the text, followLink null.
        return followLink == null
            ? text
            : InkWell(onTap: followLink, child: text);
      },
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          'Link',
          note: l10n.linkNote,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              link(l10n.linkDefault, LinkTarget.defaultTarget),
              link(l10n.linkBlank, LinkTarget.blank),
            ],
          ),
        ),
        DemoSection(
          'launchUrl',
          note: l10n.launchUrlNote,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FilledButton.icon(
                onPressed: _launch,
                icon: const Icon(Icons.share),
                label: Text(l10n.launchSite),
              ),
              if (launched != null) ...[
                const SizedBox(height: 8),
                InfoRow('launchUrl(...)', '$launched'),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Clipboard: a text copied from a tap, the clipboard read back.
class ClipboardDemo extends StatefulWidget {
  /// Creates the demo.
  const ClipboardDemo({super.key});

  @override
  State<ClipboardDemo> createState() => _ClipboardDemoState();
}

class _ClipboardDemoState extends State<ClipboardDemo> {
  String? _copyStatus;
  String? _read;

  Future<void> _copy(String text) async {
    final l10n = context.l10n;
    String status;
    try {
      await Clipboard.setData(ClipboardData(text: text));
      status = l10n.clipboardCopied;
    } catch (_) {
      // A browser refuses a copy it does not allow.
      status = l10n.clipboardRefused;
    }
    if (mounted) {
      setState(() => _copyStatus = status);
    }
  }

  Future<void> _paste() async {
    final l10n = context.l10n;
    String read;
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      read = data?.text ?? l10n.clipboardEmpty;
    } catch (_) {
      read = l10n.clipboardRefused;
    }
    if (mounted) {
      setState(() => _read = read);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final copyStatus = _copyStatus;
    final read = _read;
    const sample = 'funiUiJaspr.runApp(const MyApp());';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          'Clipboard.setData',
          note: l10n.clipboardCopyNote,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.only(left: 12),
                decoration: BoxDecoration(
                  color: demoBackground(context),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(sample, style: theme.textTheme.bodyMedium),
                    ),
                    IconButton(
                      tooltip: l10n.clipboardCopy,
                      icon: const Icon(Icons.content_copy),
                      onPressed: () => _copy(sample),
                    ),
                  ],
                ),
              ),
              if (copyStatus != null) ...[
                const SizedBox(height: 8),
                Text(
                  copyStatus,
                  style: theme.textTheme.bodySmall.copyWith(
                    color: scheme.primary,
                  ),
                ),
              ],
            ],
          ),
        ),
        DemoSection(
          'Clipboard.getData',
          note: l10n.clipboardReadNote,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OutlinedButton(
                onPressed: _paste,
                child: Text(l10n.clipboardRead),
              ),
              if (read != null) ...[const SizedBox(height: 8), Text(read)],
            ],
          ),
        ),
      ],
    );
  }
}

/// The html id of the identified part of the semantics demo.
const playgroundSemanticsIdentifier = 'semantics-target';

/// Semantics, ExcludeSemantics, DocumentHead: headings, a picture made of
/// widgets, a live region, an identifier, the title of the page.
class SemanticsDemo extends StatefulWidget {
  /// Creates the demo.
  const SemanticsDemo({super.key});

  @override
  State<SemanticsDemo> createState() => _SemanticsDemoState();
}

class _SemanticsDemoState extends State<SemanticsDemo> {
  var _count = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DocumentHead(
      title: l10n.semanticsPageTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DemoSection(
            l10n.semanticsHeadings,
            note: 'Semantics(headingLevel: 2, child: Text(...))',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  headingLevel: 2,
                  child: Text(
                    l10n.semanticsHeading2,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 4),
                Semantics(
                  headingLevel: 3,
                  child: Text(
                    l10n.semanticsHeading3,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
          DemoSection(
            'ExcludeSemantics',
            note: l10n.semanticsImageNote,
            child: Semantics(
              container: true,
              image: true,
              label: l10n.semanticsImageLabel,
              child: ExcludeSemantics(
                child: Row(
                  children: [
                    for (final color in [
                      scheme.primary,
                      scheme.secondary,
                      scheme.tertiary,
                    ]) ...[ColorDot(color, size: 32), const SizedBox(width: 8)],
                  ],
                ),
              ),
            ),
          ),
          DemoSection(
            l10n.semanticsLive,
            note: 'Semantics(container: true, liveRegion: true, child: ...)',
            child: Row(
              children: [
                FilledButton(
                  onPressed: () => setState(() => _count++),
                  child: Text(l10n.tapMe),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Semantics(
                    container: true,
                    liveRegion: true,
                    child: Text(l10n.effectTaps(_count)),
                  ),
                ),
              ],
            ),
          ),
          DemoSection(
            'Semantics(identifier:)',
            note: l10n.semanticsIdentifierNote(playgroundSemanticsIdentifier),
            child: Semantics(
              identifier: playgroundSemanticsIdentifier,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '#$playgroundSemanticsIdentifier',
                  style: TextStyle(color: scheme.onSecondaryContainer),
                ),
              ),
            ),
          ),
          DemoSection(
            'DocumentHead',
            note: l10n.documentHeadNote,
            child: InfoRow('DocumentHead(title:)', l10n.semanticsPageTitle),
          ),
        ],
      ),
    );
  }
}

/// The styles of the theme, the code in the font of the playground's code
/// (JetBrains Mono, loaded by the app) rather than `monospace`, which a
/// Flutter web app does not have.
MarkdownStyleSheet _markdownStyleSheet(ThemeData theme) {
  final sheet = MarkdownStyleSheet.fromTheme(theme);
  return sheet.copyWith(
    code: (sheet.code ?? const TextStyle()).copyWith(
      fontFamily: jetBrainsMonoFontFamily,
    ),
  );
}

/// MarkdownBody (package:funi_markdown): a markdown text drawn by funi
/// widgets, its links opened by launchUrl.
class MarkdownDemo extends StatelessWidget {
  /// Creates the demo.
  const MarkdownDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DemoSection(
      'MarkdownBody',
      note: l10n.markdownNote,
      child: MarkdownBody(
        data: l10n.markdownSample,
        styleSheet: _markdownStyleSheet(Theme.of(context)),
        onTapLink: (text, href, title) {
          final uri = markdownLinkUri(href);
          if (uri != null) {
            launchUrl(uri);
          }
        },
      ),
    );
  }
}
