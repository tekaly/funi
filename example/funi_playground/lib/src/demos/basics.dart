import 'package:funi_ui/funi_ui_material.dart';

import '../kit.dart';
import '../l10n.dart';
import '../themes.dart';

/// The package of the assets of the playground.
const playgroundPackage = 'funi_playground';

/// The sample image, in `lib/assets` of [playgroundPackage].
const playgroundSampleAsset = 'assets/sample.webp';

/// An image on the network: the banner of the Sylvora demo.
const playgroundNetworkImage =
    'https://tkhostelio-dev.web.app/exp/funi_sylvora_media/banner.webp';

/// Text: styles, alignment, overflow, rich text with a link.
class TextDemo extends StatelessWidget {
  /// Creates the demo.
  const TextDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          l10n.textStyles,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.sampleSentence),
              const SizedBox(height: 8),
              Text(
                l10n.styleBold,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                l10n.styleItalic,
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
              Text(
                l10n.styleUnderline,
                style: TextStyle(
                  decoration: TextDecoration.underline,
                  decorationColor: scheme.primary,
                ),
              ),
              Text(l10n.styleColor, style: TextStyle(color: scheme.primary)),
              Text(
                l10n.styleBackground,
                style: TextStyle(
                  backgroundColor: scheme.secondaryContainer,
                  color: scheme.onSecondaryContainer,
                ),
              ),
              Text(l10n.styleSpacing, style: const TextStyle(letterSpacing: 3)),
              const SizedBox(height: 4),
              Text(l10n.styleHeight, style: const TextStyle(height: 2)),
            ],
          ),
        ),
        DemoSection(
          l10n.textAlignment,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final align in [
                TextAlign.start,
                TextAlign.center,
                TextAlign.end,
              ]) ...[
                Container(
                  padding: const EdgeInsets.all(8),
                  color: demoBackground(context),
                  child: Text('TextAlign.${align.name}', textAlign: align),
                ),
                const SizedBox(height: 6),
              ],
            ],
          ),
        ),
        DemoSection(
          l10n.textOverflow,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.longSentence,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              Text(
                l10n.longSentence,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        DemoSection(l10n.textRich, child: const _RichTextSample()),
      ],
    );
  }
}

class _RichTextSample extends StatefulWidget {
  const _RichTextSample();

  @override
  State<_RichTextSample> createState() => _RichTextSampleState();
}

class _RichTextSampleState extends State<_RichTextSample> {
  late final _link = TapGestureRecognizer()
    ..onTap = () => setState(() => _taps++);
  var _taps = 0;

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: l10n.richBefore),
              TextSpan(
                text: l10n.richBold,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: l10n.richMiddle),
              TextSpan(
                text: l10n.richItalic,
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
              TextSpan(text: l10n.richAnd),
              TextSpan(
                text: l10n.richLink,
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  decoration: TextDecoration.underline,
                ),
                recognizer: _link,
              ),
              TextSpan(text: l10n.richAfter),
            ],
          ),
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.linkTaps(_taps),
          style: theme.textTheme.bodySmall.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// The icons of funi, by their Flutter names.
const playgroundIcons = <String, IconData>{
  'add': Icons.add,
  'remove': Icons.remove,
  'refresh': Icons.refresh,
  'menu': Icons.menu,
  'arrow_back': Icons.arrow_back,
  'arrow_forward': Icons.arrow_forward,
  'chevron_right': Icons.chevron_right,
  'home_outlined': Icons.home_outlined,
  'article_outlined': Icons.article_outlined,
  'calendar_today_outlined': Icons.calendar_today_outlined,
  'build_outlined': Icons.build_outlined,
  'call_outlined': Icons.call_outlined,
  'info_outlined': Icons.info_outlined,
  'campaign_outlined': Icons.campaign_outlined,
  'mail_outlined': Icons.mail_outlined,
  'help_outline': Icons.help_outline,
  'group_outlined': Icons.group_outlined,
  'school_outlined': Icons.school_outlined,
  'auto_awesome_outlined': Icons.auto_awesome_outlined,
  'notifications_outlined': Icons.notifications_outlined,
  'place_outlined': Icons.place_outlined,
};

/// Icon: every funi icon, sizes, colors.
class IconDemo extends StatelessWidget {
  /// Creates the demo.
  const IconDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          l10n.iconAll,
          child: Wrap(
            spacing: 8,
            runSpacing: 14,
            children: [
              for (final MapEntry(key: name, value: icon)
                  in playgroundIcons.entries)
                SizedBox(
                  width: 92,
                  child: Column(
                    children: [
                      Icon(icon, size: 28, semanticLabel: name),
                      const SizedBox(height: 4),
                      Text(
                        name,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        DemoSection(
          l10n.iconSizes,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final size in [16.0, 24.0, 32.0, 48.0])
                Column(
                  children: [
                    Icon(
                      Icons.auto_awesome_outlined,
                      size: size,
                      color: scheme.primary,
                    ),
                    const SizedBox(height: 4),
                    Text('${size.round()}', style: theme.textTheme.labelSmall),
                  ],
                ),
            ],
          ),
        ),
        DemoSection(
          l10n.iconColors,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final color in [
                scheme.primary,
                scheme.secondary,
                scheme.tertiary,
                scheme.error,
                scheme.onSurfaceVariant,
              ])
                Icon(Icons.notifications_outlined, size: 32, color: color),
            ],
          ),
        ),
      ],
    );
  }
}

/// Image: an asset, its fits, rounded corners, a network image.
class ImageDemo extends StatelessWidget {
  /// Creates the demo.
  const ImageDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DemoSection(
          l10n.imageAsset,
          note:
              'Image.asset(\'$playgroundSampleAsset\', '
              'package: \'$playgroundPackage\')',
          child: Center(
            child: Image.asset(
              playgroundSampleAsset,
              package: playgroundPackage,
              width: 240,
              semanticLabel: l10n.imageAlt,
            ),
          ),
        ),
        DemoSection(
          l10n.imageFit,
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final fit in [
                BoxFit.contain,
                BoxFit.cover,
                BoxFit.fill,
                BoxFit.fitHeight,
              ])
                Column(
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      color: scheme.surfaceContainerHighest,
                      child: Image.asset(
                        playgroundSampleAsset,
                        package: playgroundPackage,
                        width: 96,
                        height: 96,
                        fit: fit,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(fit.name, style: theme.textTheme.labelSmall),
                  ],
                ),
            ],
          ),
        ),
        DemoSection(
          l10n.imageClip,
          child: Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                PlaygroundTokens.of(context).radius * 2,
              ),
              child: Image.asset(
                playgroundSampleAsset,
                package: playgroundPackage,
                width: 240,
              ),
            ),
          ),
        ),
        DemoSection(
          l10n.imageNetwork,
          note: l10n.imageNetworkNote,
          child: Image.network(playgroundNetworkImage, fit: BoxFit.contain),
        ),
      ],
    );
  }
}
