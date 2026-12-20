import 'site_config.dart';

/// A title and its text.
typedef SiteItem = ({String title, String text});

/// A question and its answer.
typedef SiteQuestion = ({String question, String answer});

/// The text of the site in one language. French uses a no-break space
/// (` `) before `:`, `;`, `?` and `!` (a test checks it).
class SiteCopy {
  /// Creates the copy of a language.
  const SiteCopy({
    required this.lang,
    required this.title,
    required this.description,
    required this.otherLanguage,
    required this.heroTitle,
    required this.heroText,
    required this.htmlProof,
    required this.htmlProofLink,
    required this.flutterProof,
    required this.flutterProofLink,
    required this.howTitle,
    required this.steps,
    required this.tryTitle,
    required this.tryText,
    required this.sizeNote,
    required this.featuresTitle,
    required this.features,
    required this.demosTitle,
    required this.demosText,
    required this.demos,
    required this.openHtml,
    required this.openFlutter,
    required this.questionsTitle,
    required this.questions,
    required this.legalNotice,
    required this.notFoundTitle,
    required this.notFoundText,
    required this.notFoundLink,
  });

  /// Its language.
  final SiteLang lang;

  /// The title of the page (search results, the tab).
  final String title;

  /// The description of the page (search results, link previews).
  final String description;

  /// The name of the other language, in it (the language link).
  final String otherLanguage;

  /// The heading of the page.
  final String heroTitle;

  /// What funi is.
  final String heroText;

  /// The page as html says so...
  final String htmlProof;

  /// ...and links to the Flutter one.
  final String htmlProofLink;

  /// The page painted by Flutter says so...
  final String flutterProof;

  /// ...and links to the html one.
  final String flutterProofLink;

  /// How it works.
  final String howTitle;

  /// Write, paint, serve: each with its line of code.
  final List<({String title, String text, String code})> steps;

  /// The live counter.
  final String tryTitle;

  /// What the counter is.
  final String tryText;

  /// The download of the counter app, html against Flutter.
  final String sizeNote;

  /// What funi has.
  final String featuresTitle;

  /// Its parts.
  final List<SiteItem> features;

  /// The demos.
  final String demosTitle;

  /// What a demo is.
  final String demosText;

  /// Each demo, as [SiteDemo.values].
  final List<SiteItem> demos;

  /// The link to the html build of a demo.
  final String openHtml;

  /// The link to its Flutter build.
  final String openFlutter;

  /// The questions.
  final String questionsTitle;

  /// Each question.
  final List<SiteQuestion> questions;

  /// The link to the legal notice.
  final String legalNotice;

  /// The 404 page: its title...
  final String notFoundTitle;

  /// ...its text...
  final String notFoundText;

  /// ...and its link home.
  final String notFoundLink;

  /// The label of the counter after [count] taps.
  String tapped(int count) => switch (lang) {
    SiteLang.en => count == 1 ? 'Tapped 1 time' : 'Tapped $count times',
    SiteLang.fr => 'Touché $count fois',
  };

  /// The copy of [lang].
  static SiteCopy of(SiteLang lang) => switch (lang) {
    SiteLang.en => siteCopyEn,
    SiteLang.fr => siteCopyFr,
  };

  /// Every text, to check them.
  Iterable<String> get texts sync* {
    yield* [title, description, otherLanguage, heroTitle, heroText];
    yield* [htmlProof, htmlProofLink, flutterProof, flutterProofLink];
    yield* [howTitle, tryTitle, tryText, sizeNote, featuresTitle];
    yield* [demosTitle, demosText, openHtml, openFlutter, questionsTitle];
    yield* [legalNotice, notFoundTitle, notFoundText, notFoundLink];
    for (final step in steps) {
      yield* [step.title, step.text];
    }
    for (final item in [...features, ...demos]) {
      yield* [item.title, item.text];
    }
    for (final question in questions) {
      yield* [question.question, question.answer];
    }
  }
}

/// English.
const siteCopyEn = SiteCopy(
  lang: SiteLang.en,
  title: 'funi · Flutter widgets, served as html',
  description:
      'funi is a Flutter-like ui api in pure Dart. Write your widgets once: '
      'Flutter paints them on every platform, jaspr serves them as html.',
  otherLanguage: 'Français',
  heroTitle: 'One Flutter app, two renderers.',
  heroText:
      'funi is the api of Flutter’s widgets in pure Dart. Write your app '
      'once: Flutter paints it on Android, iOS, desktop and the web, or '
      'jaspr serves it as html that loads fast and that search engines read.',
  htmlProof:
      'You are reading html: this page is a funi app, rendered on the '
      'server.',
  htmlProofLink: 'See it painted by Flutter',
  flutterProof:
      'This page is painted by Flutter: the same funi app as the html one.',
  flutterProofLink: 'See it as html',
  howTitle: 'How it works',
  steps: [
    (
      title: 'Write it once',
      text:
          'With the names of Flutter: StatelessWidget, Column, Text, Theme, '
          'MaterialApp. Flutter’s counter compiles by changing its import.',
      code: 'class App extends StatelessWidget',
    ),
    (
      title: 'Paint it with Flutter',
      text:
          'On Android, iOS, desktop and the web canvas, with hot reload, the '
          'debugger and DevTools: you develop here.',
      code: 'funiUiFlutter.runApp(const App());',
    ),
    (
      title: 'Serve it as html',
      text:
          'jaspr renders the same widgets to the DOM: real text, links and '
          'headings, rendered on the server for search engines, then '
          'interactive.',
      code: 'funiUiJaspr.runApp(const App());',
    ),
  ],
  tryTitle: 'Try it',
  tryText: 'This counter is the code next to it, running in this page.',
  sizeNote:
      'The counter app as html: 98 KB transferred on first load, its font '
      'included (54 KB without). As a Flutter wasm build: 1.74 MB.',
  featuresTitle: 'What is in it',
  features: [
    (
      title: 'Widgets',
      text:
          'Row, Column, Wrap, Stack, Container, Padding, Text and rich text, '
          'images, icons, gestures, lists that build as you scroll.',
    ),
    (
      title: 'Material',
      text:
          'MaterialApp, Scaffold, AppBar, Card, ListTile, the buttons, text '
          'fields, checkboxes, switches, forms and their validation.',
    ),
    (
      title: 'Themes',
      text:
          'Material 3 color schemes from a seed, the nine variants computed '
          'as Flutter does, light and dark, component themes, your fonts.',
    ),
    (
      title: 'State',
      text:
          'StatelessWidget, StatefulWidget, InheritedWidget, ValueNotifier, '
          'ListenableBuilder, with Flutter’s lifecycle.',
    ),
    (
      title: 'Urls and languages',
      text:
          'MaterialApp.router with real urls, back and forward; the .arb '
          'files and the delegates of gen-l10n, unchanged.',
    ),
    (
      title: 'Search engines',
      text:
          'Pages rendered on the server by the Dart VM, with their headings, '
          'links and metadata, then made interactive. Like this one.',
    ),
  ],
  demosTitle: 'Demos',
  demosText: 'Each demo is one app, in two builds: html (jaspr) and Flutter.',
  demos: [
    (title: 'Counter', text: 'Flutter’s counter app, with its import changed.'),
    (
      title: 'Sylvora',
      text:
          'The app of a fictional nature and culture place: screens with '
          'urls, articles, rich text.',
    ),
    (
      title: 'Brumaverger',
      text:
          'A fictional orchard shop: a catalog, product pages and their '
          'menus, a cart, a checkout form, two languages.',
    ),
    (
      title: 'Playground',
      text:
          'Every widget on its own page, color schemes, theme presets, two '
          'languages.',
    ),
    (
      title: 'Audio',
      text:
          'Track players with their waveform: a feed, a page per track, the '
          'bar that keeps playing from page to page.',
    ),
  ],
  openHtml: 'Open in html',
  openFlutter: 'Open in Flutter',
  questionsTitle: 'Questions',
  questions: [
    (
      question: 'Does funi replace Flutter web?',
      answer:
          'No. Flutter web paints the app in a canvas; funi serves the same '
          'widgets as html where html does better: pages that must load fast '
          'and be found. The native apps stay Flutter apps.',
    ),
    (
      question: 'How do I develop a funi app?',
      answer:
          'With the Flutter tools: run it as a Flutter desktop app for hot '
          'reload, the debugger and DevTools, then build the same code with '
          'jaspr for the web.',
    ),
    (
      question: 'Can I use my Flutter packages?',
      answer:
          'Not those built on Flutter’s widgets: a funi app uses funi '
          'widgets. Pure Dart packages work on both sides, and a Flutter app '
          'can show funi widgets in its own screens.',
    ),
    (
      question: 'Can I use it today?',
      answer:
          'Yes, from git: funi is open source (github.com/tekaly/funi) and '
          'an app can depend on its packages today. It is an experiment '
          'by Tekartik, not on pub.dev yet, and its api may still change. '
          'Missing so far: dialogs, popup menus, sliders and animations.',
    ),
  ],
  legalNotice: 'Legal notice',
  notFoundTitle: 'Page not found · funi',
  notFoundText: 'This page does not exist.',
  notFoundLink: 'Back to funi',
);

/// French.
const siteCopyFr = SiteCopy(
  lang: SiteLang.fr,
  title: 'funi · les widgets de Flutter, servis en html',
  description:
      'funi est une api d’interface à la Flutter, en pur Dart. Écrivez vos '
      'widgets une fois : Flutter les peint partout, jaspr les sert en '
      'html.',
  otherLanguage: 'English',
  heroTitle: 'Une app Flutter, deux moteurs de rendu.',
  heroText:
      'funi, c’est l’api des widgets de Flutter en pur Dart. Écrivez votre '
      'app une fois : Flutter la peint sur Android, iOS, ordinateur et '
      'le web, ou jaspr la sert en html, rapide à charger et lu par les '
      'moteurs de recherche.',
  htmlProof:
      'Vous lisez du html : cette page est une app funi, rendue sur le '
      'serveur.',
  htmlProofLink: 'La voir peinte par Flutter',
  flutterProof:
      'Cette page est peinte par Flutter : la même app funi que la '
      'version html.',
  flutterProofLink: 'La voir en html',
  howTitle: 'Comment ça marche',
  steps: [
    (
      title: 'Écrivez-la une fois',
      text:
          'Avec les noms de Flutter : StatelessWidget, Column, Text, '
          'Theme, MaterialApp. Le compteur de Flutter compile en changeant '
          'son import.',
      code: 'class App extends StatelessWidget',
    ),
    (
      title: 'Peignez-la avec Flutter',
      text:
          'Sur Android, iOS, ordinateur et le canvas du web, avec le hot '
          'reload, le débogueur et DevTools : on développe ici.',
      code: 'funiUiFlutter.runApp(const App());',
    ),
    (
      title: 'Servez-la en html',
      text:
          'jaspr rend les mêmes widgets dans le DOM : du vrai texte, des '
          'liens et des titres, rendus sur le serveur pour les moteurs de '
          'recherche, puis interactifs.',
      code: 'funiUiJaspr.runApp(const App());',
    ),
  ],
  tryTitle: 'Essayez',
  tryText: 'Ce compteur, c’est le code d’à côté, qui tourne dans cette page.',
  sizeNote:
      'L’app compteur en html : 98 Ko transférés au premier chargement, '
      'police comprise (54 Ko sans). '
      'En Flutter wasm : 1,74 Mo.',
  featuresTitle: 'Ce qu’il y a dedans',
  features: [
    (
      title: 'Widgets',
      text:
          'Row, Column, Wrap, Stack, Container, Padding, Text et texte riche, '
          'images, icônes, gestes, listes construites au fil du défilement.',
    ),
    (
      title: 'Material',
      text:
          'MaterialApp, Scaffold, AppBar, Card, ListTile, les boutons, les '
          'champs de texte, cases à cocher, interrupteurs, formulaires et leur '
          'validation.',
    ),
    (
      title: 'Thèmes',
      text:
          'Les palettes Material 3 depuis une couleur, les neuf variantes '
          'calculées comme Flutter, clair et sombre, les thèmes des '
          'composants, vos polices.',
    ),
    (
      title: 'État',
      text:
          'StatelessWidget, StatefulWidget, InheritedWidget, ValueNotifier, '
          'ListenableBuilder, avec le cycle de vie de Flutter.',
    ),
    (
      title: 'Urls et langues',
      text:
          'MaterialApp.router avec de vraies urls, retour et avance ; '
          'les fichiers .arb et les délégués de gen-l10n, inchangés.',
    ),
    (
      title: 'Moteurs de recherche',
      text:
          'Des pages rendues sur le serveur par la VM Dart, avec leurs '
          'titres, leurs liens et leurs métadonnées, puis rendues '
          'interactives. Comme celle-ci.',
    ),
  ],
  demosTitle: 'Démos',
  demosText:
      'Chaque démo est une seule app, en deux versions : html (jaspr) et '
      'Flutter.',
  demos: [
    (
      title: 'Compteur',
      text: 'L’app compteur de Flutter, avec son import changé.',
    ),
    (
      title: 'Sylvora',
      text:
          'L’application d’un tiers-lieu fictif, nature et culture : '
          'écrans à url, articles, texte riche.',
    ),
    (
      title: 'Brumaverger',
      text:
          'Une boutique de verger fictive : un catalogue, des fiches '
          'produit et leurs menus, un panier, un formulaire de commande, '
          'deux langues.',
    ),
    (
      title: 'Playground',
      text:
          'Chaque widget sur sa page, les palettes, des thèmes prêts à '
          'l’emploi, deux langues.',
    ),
    (
      title: 'Audio',
      text:
          'Des lecteurs de pistes avec leur forme d’onde : un fil, une page '
          'par piste, la barre qui continue de jouer d’une page à l’autre.',
    ),
  ],
  openHtml: 'Ouvrir en html',
  openFlutter: 'Ouvrir en Flutter',
  questionsTitle: 'Questions',
  questions: [
    (
      question: 'funi remplace-t-il Flutter web ?',
      answer:
          'Non. Flutter web peint l’app dans un canvas ; funi sert les '
          'mêmes widgets en html là où le html fait mieux : des pages '
          'rapides à charger et faciles à trouver. Les apps natives restent '
          'en Flutter.',
    ),
    (
      question: 'Comment développer une app funi ?',
      answer:
          'Avec les outils de Flutter : lancez-la comme une app Flutter '
          'de bureau pour le hot reload, le débogueur et DevTools, puis '
          'compilez le même code avec jaspr pour le web.',
    ),
    (
      question: 'Puis-je utiliser mes packages Flutter ?',
      answer:
          'Pas ceux construits sur les widgets de Flutter : une app funi '
          'utilise les widgets funi. Les packages en pur Dart marchent des '
          'deux côtés, et une app Flutter peut afficher des widgets funi '
          'dans ses propres écrans.',
    ),
    (
      question: 'Puis-je l’utiliser aujourd’hui ?',
      answer:
          'Oui, par git : funi est open source (github.com/tekaly/funi) et '
          'une app peut dépendre de ses packages dès aujourd’hui. C’est '
          'une expérience de Tekartik, pas encore sur pub.dev, et son api '
          'peut encore changer. Il manque encore les dialogues, les menus '
          'contextuels, les curseurs et les animations.',
    ),
  ],
  legalNotice: 'Mentions légales',
  notFoundTitle: 'Page introuvable · funi',
  notFoundText: 'Cette page n’existe pas.',
  notFoundLink: 'Retour à funi',
);
