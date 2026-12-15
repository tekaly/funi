import 'dart:typed_data';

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

/// An image made in code: a 16 x 16 bmp (24 bits a pixel), a gradient
/// from blue (top left) to orange (bottom right) over a checker.
final playgroundBmp = _gradientBmp(16);

Uint8List _gradientBmp(int side) {
  // Each row of pixels is padded to 4 bytes.
  final rowSize = (side * 3 + 3) & ~3;
  final pixelsSize = rowSize * side;
  final bytes = ByteData(54 + pixelsSize)
    // The file header: BM, its size, the offset of the pixels.
    ..setUint8(0, 0x42)
    ..setUint8(1, 0x4D)
    ..setUint32(2, 54 + pixelsSize, Endian.little)
    ..setUint32(10, 54, Endian.little)
    // The info header: its size, the width, the height (positive: the
    // rows bottom up), one plane, 24 bits, no compression.
    ..setUint32(14, 40, Endian.little)
    ..setInt32(18, side, Endian.little)
    ..setInt32(22, side, Endian.little)
    ..setUint16(26, 1, Endian.little)
    ..setUint16(28, 24, Endian.little)
    ..setUint32(34, pixelsSize, Endian.little);
  for (var y = 0; y < side; y++) {
    // The first row of the file is the bottom one.
    final row = side - 1 - y;
    for (var x = 0; x < side; x++) {
      final t = (x + y) / (2 * (side - 1));
      final dark = (x ~/ 4 + y ~/ 4).isEven ? 0 : 24;
      final red = (0x31 + (0xF5 - 0x31) * t).round() - dark;
      final green = (0x57 + (0x8A - 0x57) * t).round() - dark;
      final blue = (0xD5 + (0x24 - 0xD5) * t).round() - dark;
      final offset = 54 + row * rowSize + x * 3;
      // Blue, green, red.
      bytes
        ..setUint8(offset, blue.clamp(0, 255))
        ..setUint8(offset + 1, green.clamp(0, 255))
        ..setUint8(offset + 2, red.clamp(0, 255));
    }
  }
  return bytes.buffer.asUint8List();
}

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

/// The icons of funi, by their Flutter names: every one of `Icons`.
const playgroundIcons = <String, IconData>{
  'add': Icons.add,
  'remove': Icons.remove,
  'refresh': Icons.refresh,
  'menu': Icons.menu,
  'arrow_back': Icons.arrow_back,
  'arrow_forward': Icons.arrow_forward,
  'chevron_left': Icons.chevron_left,
  'arrow_drop_up': Icons.arrow_drop_up,
  'calendar_today': Icons.calendar_today,
  'access_time': Icons.access_time,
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
  'search': Icons.search,
  'person_outline': Icons.person_outline,
  'visibility_outlined': Icons.visibility_outlined,
  'visibility_off_outlined': Icons.visibility_off_outlined,
  'arrow_drop_down': Icons.arrow_drop_down,
  'check': Icons.check,
  'close': Icons.close,
  'send': Icons.send,
  'shopping_cart': Icons.shopping_cart,
  'add_shopping_cart': Icons.add_shopping_cart,
  'delete_outline': Icons.delete_outline,
  'park': Icons.park,
  'eco': Icons.eco,
  'content_copy': Icons.content_copy,
  'lock_outline': Icons.lock_outline,
  'upload_file': Icons.upload_file,
  'crop': Icons.crop,
  'crop_free': Icons.crop_free,
  'download': Icons.download,
  'image': Icons.image,
  'share': Icons.share,
  'chat_bubble_outline': Icons.chat_bubble_outline,
  'star': Icons.star,
  'event': Icons.event,
  'question_mark': Icons.question_mark,
  'edit': Icons.edit,
  'verified': Icons.verified,
  'how_to_vote': Icons.how_to_vote,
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
          l10n.imageMemory,
          note: l10n.imageMemoryNote,
          child: Center(
            child: Image.memory(
              playgroundBmp,
              mimeType: 'image/bmp',
              width: 128,
              height: 128,
              fit: BoxFit.fill,
              semanticLabel: l10n.imageMemoryAlt,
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
