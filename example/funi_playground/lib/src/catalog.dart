import 'package:funi_ui/funi_ui_material.dart';

import '../l10n/playground_localizations.dart';
import 'demos/basics.dart';
import 'demos/drawing.dart';
import 'demos/dropdown_menu.dart';
import 'demos/effects.dart';
import 'demos/files.dart';
import 'demos/input.dart';
import 'demos/keyboard.dart';
import 'demos/layout.dart';
import 'demos/layout_builder.dart';
import 'demos/material.dart';
import 'demos/platform.dart';
import 'demos/registration.dart';
import 'demos/responsive.dart';
import 'demos/scrolling.dart';
import 'demos/stack.dart';
import 'demos/state.dart';

/// The groups of the widget gallery.
enum PlaygroundGroup {
  /// Text, icons, images.
  basics,

  /// Rows, columns, boxes.
  layout,

  /// Scroll views and lists.
  scrolling,

  /// Scaffold, Material, cards, tiles.
  material,

  /// Buttons, text fields, checkboxes, forms, gestures, keys, files.
  input,

  /// Opacity, transforms, implicit animations.
  effects,

  /// Notifiers, theme, platform, locale.
  state,

  /// Links, the clipboard, semantics, markdown.
  platform,
}

/// A page of the gallery: some funi widgets, shown live.
class PlaygroundDemo {
  /// Creates a demo.
  const PlaygroundDemo(
    this.id, {
    required this.title,
    required this.group,
    required this.icon,
    required this.description,
    required this.builder,
  });

  /// Its url segment (`list-tile`).
  final String id;

  /// The widgets shown, by their names.
  final String title;

  /// Its group on the home.
  final PlaygroundGroup group;

  /// Its icon on the home.
  final IconData icon;

  /// What it shows.
  final String Function(PlaygroundLocalizations l10n) description;

  /// Builds its content.
  final Widget Function() builder;
}

/// Every demo, in the order of the home.
final playgroundDemos = <PlaygroundDemo>[
  PlaygroundDemo(
    'text',
    title: 'Text, Text.rich',
    group: PlaygroundGroup.basics,
    icon: Icons.article_outlined,
    description: (l10n) => l10n.demoText,
    builder: () => const TextDemo(),
  ),
  PlaygroundDemo(
    'icon',
    title: 'Icon',
    group: PlaygroundGroup.basics,
    icon: Icons.auto_awesome_outlined,
    description: (l10n) => l10n.demoIcon,
    builder: () => const IconDemo(),
  ),
  PlaygroundDemo(
    'image',
    title: 'Image, Image.memory, ClipRRect',
    group: PlaygroundGroup.basics,
    icon: Icons.place_outlined,
    description: (l10n) => l10n.demoImage,
    builder: () => const ImageDemo(),
  ),
  PlaygroundDemo(
    'vector-shape',
    title: 'VectorShape',
    group: PlaygroundGroup.basics,
    icon: Icons.star,
    description: (l10n) => l10n.demoVectorShape,
    builder: () => const VectorShapeDemo(),
  ),
  PlaygroundDemo(
    'flex',
    title: 'Row, Column, Expanded',
    group: PlaygroundGroup.layout,
    icon: Icons.menu,
    description: (l10n) => l10n.demoFlex,
    builder: () => const FlexDemo(),
  ),
  PlaygroundDemo(
    'box',
    title: 'Center, SizedBox, Padding',
    group: PlaygroundGroup.layout,
    icon: Icons.build_outlined,
    description: (l10n) => l10n.demoBox,
    builder: () => const BoxDemo(),
  ),
  PlaygroundDemo(
    'container',
    title: 'Container, BoxDecoration',
    group: PlaygroundGroup.layout,
    icon: Icons.home_outlined,
    description: (l10n) => l10n.demoContainer,
    builder: () => const ContainerDemo(),
  ),
  PlaygroundDemo(
    'wrap',
    title: 'Wrap',
    group: PlaygroundGroup.layout,
    icon: Icons.arrow_forward,
    description: (l10n) => l10n.demoWrap,
    builder: () => const WrapDemo(),
  ),
  PlaygroundDemo(
    'stack',
    title: 'Stack, Positioned, Align',
    group: PlaygroundGroup.layout,
    icon: Icons.auto_awesome_outlined,
    description: (l10n) => l10n.demoStack,
    builder: () => const StackDemo(),
  ),
  PlaygroundDemo(
    'layout-builder',
    title: 'LayoutBuilder',
    group: PlaygroundGroup.layout,
    icon: Icons.visibility_outlined,
    description: (l10n) => l10n.demoLayoutBuilder,
    builder: () => const LayoutBuilderDemo(),
  ),
  PlaygroundDemo(
    'responsive',
    title: 'ResponsiveGrid, ResponsiveRow',
    group: PlaygroundGroup.layout,
    icon: Icons.crop_free,
    description: (l10n) => l10n.demoResponsive,
    builder: () => const ResponsiveDemo(),
  ),
  PlaygroundDemo(
    'scroll',
    title: 'SingleChildScrollView, Scrollable.ensureVisible',
    group: PlaygroundGroup.scrolling,
    icon: Icons.article_outlined,
    description: (l10n) => l10n.demoScroll,
    builder: () => const ScrollDemo(),
  ),
  PlaygroundDemo(
    'list',
    title: 'ListView, ListView.builder',
    group: PlaygroundGroup.scrolling,
    icon: Icons.menu,
    description: (l10n) => l10n.demoList,
    builder: () => const ListDemo(),
  ),
  PlaygroundDemo(
    'scaffold',
    title: 'Scaffold, AppBar, FloatingActionButton',
    group: PlaygroundGroup.material,
    icon: Icons.home_outlined,
    description: (l10n) => l10n.demoScaffold,
    builder: () => const ScaffoldDemo(),
  ),
  PlaygroundDemo(
    'material',
    title: 'Material, InkWell, Card',
    group: PlaygroundGroup.material,
    icon: Icons.auto_awesome_outlined,
    description: (l10n) => l10n.demoMaterial,
    builder: () => const MaterialDemo(),
  ),
  PlaygroundDemo(
    'list-tile',
    title: 'ListTile',
    group: PlaygroundGroup.material,
    icon: Icons.mail_outlined,
    description: (l10n) => l10n.demoListTile,
    builder: () => const ListTileDemo(),
  ),
  PlaygroundDemo(
    'divider',
    title: 'Divider',
    group: PlaygroundGroup.material,
    icon: Icons.remove,
    description: (l10n) => l10n.demoDivider,
    builder: () => const DividerDemo(),
  ),
  PlaygroundDemo(
    'progress',
    title: 'CircularProgressIndicator',
    group: PlaygroundGroup.material,
    icon: Icons.access_time,
    description: (l10n) => l10n.demoProgress,
    builder: () => const ProgressDemo(),
  ),
  PlaygroundDemo(
    'buttons',
    title: 'FilledButton, OutlinedButton, TextButton, IconButton',
    group: PlaygroundGroup.input,
    icon: Icons.add,
    description: (l10n) => l10n.demoButtons,
    builder: () => const ButtonsDemo(),
  ),
  PlaygroundDemo(
    'text-field',
    title: 'TextField, InputDecoration',
    group: PlaygroundGroup.input,
    icon: Icons.search,
    description: (l10n) => l10n.demoTextField,
    builder: () => const TextFieldDemo(),
  ),
  PlaygroundDemo(
    'dropdown-menu',
    title: 'DropdownMenu, DropdownMenuEntry',
    group: PlaygroundGroup.input,
    icon: Icons.arrow_drop_down,
    description: (l10n) => l10n.demoDropdownMenu,
    builder: () => const DropdownMenuDemo(),
  ),
  PlaygroundDemo(
    'toggles',
    title: 'Checkbox, Switch',
    group: PlaygroundGroup.input,
    icon: Icons.check,
    description: (l10n) => l10n.demoToggles,
    builder: () => const ToggleDemo(),
  ),
  PlaygroundDemo(
    'form',
    title: 'Form, TextFormField, FormField',
    group: PlaygroundGroup.input,
    icon: Icons.send,
    description: (l10n) => l10n.demoForm,
    builder: () => const FormDemo(),
  ),
  PlaygroundDemo(
    'registration',
    title: 'AutofillGroup, DropdownButtonFormField, Radio, FilterChip',
    group: PlaygroundGroup.input,
    icon: Icons.group_outlined,
    description: (l10n) => l10n.demoRegistration,
    builder: () => const RegistrationFormDemo(),
  ),
  PlaygroundDemo(
    'gesture',
    title: 'GestureDetector, MouseRegion',
    group: PlaygroundGroup.input,
    icon: Icons.person_outline,
    description: (l10n) => l10n.demoGesture,
    builder: () => const GestureDemo(),
  ),
  PlaygroundDemo(
    'keyboard',
    title: 'CallbackShortcuts, FocusNode, ExcludeFocus',
    group: PlaygroundGroup.input,
    icon: Icons.edit,
    description: (l10n) => l10n.demoKeyboard,
    builder: () => const KeyboardDemo(),
  ),
  PlaygroundDemo(
    'files',
    title: 'openFile, saveFile, DropTarget',
    group: PlaygroundGroup.input,
    icon: Icons.upload_file,
    description: (l10n) => l10n.demoFiles,
    builder: () => const FilesDemo(),
  ),
  PlaygroundDemo(
    'effects',
    title: 'Opacity, Transform, IgnorePointer, DefaultTextStyle',
    group: PlaygroundGroup.effects,
    icon: Icons.visibility_outlined,
    description: (l10n) => l10n.demoEffects,
    builder: () => const EffectsDemo(),
  ),
  PlaygroundDemo(
    'animation',
    title: 'AnimatedOpacity, AnimatedScale, AnimatedSlide, AnimatedPositioned',
    group: PlaygroundGroup.effects,
    icon: Icons.refresh,
    description: (l10n) => l10n.demoAnimation,
    builder: () => const AnimationDemo(),
  ),
  PlaygroundDemo(
    'listenable',
    title: 'ValueNotifier, ListenableBuilder',
    group: PlaygroundGroup.state,
    icon: Icons.add,
    description: (l10n) => l10n.demoListenable,
    builder: () => const ListenableDemo(),
  ),
  PlaygroundDemo(
    'theme',
    title: 'Theme, ThemeExtension',
    group: PlaygroundGroup.state,
    icon: Icons.auto_awesome_outlined,
    description: (l10n) => l10n.demoTheme,
    builder: () => const ThemeDemo(),
  ),
  PlaygroundDemo(
    'media-query',
    title: 'MediaQuery',
    group: PlaygroundGroup.state,
    icon: Icons.info_outlined,
    description: (l10n) => l10n.demoMediaQuery,
    builder: () => const MediaQueryDemo(),
  ),
  PlaygroundDemo(
    'localizations',
    title: 'Localizations',
    group: PlaygroundGroup.state,
    icon: Icons.campaign_outlined,
    description: (l10n) => l10n.demoLocalizations,
    builder: () => const LocalizationsDemo(),
  ),
  PlaygroundDemo(
    'link',
    title: 'Link, launchUrl',
    group: PlaygroundGroup.platform,
    icon: Icons.share,
    description: (l10n) => l10n.demoLink,
    builder: () => const LinkDemo(),
  ),
  PlaygroundDemo(
    'clipboard',
    title: 'Clipboard',
    group: PlaygroundGroup.platform,
    icon: Icons.content_copy,
    description: (l10n) => l10n.demoClipboard,
    builder: () => const ClipboardDemo(),
  ),
  PlaygroundDemo(
    'semantics',
    title: 'Semantics, ExcludeSemantics, DocumentHead',
    group: PlaygroundGroup.platform,
    icon: Icons.person_outline,
    description: (l10n) => l10n.demoSemantics,
    builder: () => const SemanticsDemo(),
  ),
  PlaygroundDemo(
    'markdown',
    title: 'MarkdownBody',
    group: PlaygroundGroup.platform,
    icon: Icons.chat_bubble_outline,
    description: (l10n) => l10n.demoMarkdown,
    builder: () => const MarkdownDemo(),
  ),
];

/// The demo of [id], null when unknown.
PlaygroundDemo? playgroundDemo(String id) {
  for (final demo in playgroundDemos) {
    if (demo.id == id) {
      return demo;
    }
  }
  return null;
}
