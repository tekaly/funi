# funi: similar projects

Survey of 2026-12-02, from web searches and what we knew already; not
exhaustive. The question: does something already let you write Flutter-api
code once, render it with **real Flutter** (and its tools) and with **html**
(jaspr or similar)?

Short answer: nothing found that does both. Several Dart projects offer a
Flutter-*like* api over the DOM, with one renderer and their own classes.
jaspr is the strongest of them, but its components are html elements and its
own docs say the ui code does not carry over from Flutter. Outside Dart,
React Native for Web, Compose Multiplatform and the Uno Platform are the
closest ideas.

## In Dart

### jaspr (schultek)

Web framework with Flutter's component model (StatelessComponent,
StatefulComponent, InheritedComponent, `setState`), rendering html and css,
client, server and static modes. Google rebuilt dart.dev, flutter.dev and
docs.flutter.dev with it. Its components are html (`div`, `span`), styled
with css: the Flutter migration guide says the styling must be redone, and
the shared part between a Flutter and a jaspr project is the logic (models,
validation), not the ui. `jaspr_flutter_embed` goes the other way: it embeds
a Flutter view inside a jaspr page.

For funi: the best target. Its element model is Flutter's, so funi hosts
its widgets in it as it does in Flutter (design §4.1), and gets server/static
rendering, routing and the build tools for free. funi is the Flutter-api
layer jaspr does not want to be.

Sources: [Flutter blog: We rebuilt Flutter's websites with Dart and
Jaspr](https://flutter.dev/blog/we-rebuilt-flutters-websites-with-dart-and-jaspr),
[Google Open Source Blog on
jaspr](https://opensource.googleblog.com/2026/04/jaspr-why-web-development-in-dart-might-just-be-a-good-idea.html),
[jaspr vs Flutter web](https://www.mintlify.com/schultek/jaspr/jaspr-vs-flutter-web),
[jaspr on pub.dev](https://pub.dev/documentation/jaspr/latest/),
[github.com/schultek/jaspr](https://github.com/schultek/jaspr).

### Rad

"Zero-dependency" Dart frontend framework: widgets mapped to html tags, with
StatelessWidget, StatefulWidget and InheritedWidget equivalents. Its own
widget set (html shaped), DOM only, no Flutter renderer. Source:
[pub.dev rad](https://pub.dev/documentation/rad/latest/),
[github.com/erlage/rad](https://github.com/erlage/rad).

### Tard, Dawn, Navand, flartdart, Wupper

Smaller Dart projects of the same family: a Flutter-style widget model (or
html elements as widgets) compiled to js and painted with html and css.
Dawn's author likes the Stateless/Stateful split but finds custom ui easier
in html/css than in Flutter. flartdart turns Dart widget structures into
html, css and js. None renders with Flutter. Sources:
[tard](https://pub.dev/documentation/tard),
[dawn](https://pub.dev/documentation/dawn/3.1.2),
[navand](https://pub.dev/documentation/navand),
[flartdart](https://pub.dev/packages/flartdart/versions/1.2.0),
[wupper](https://pub.dev/documentation/wupper/latest/).

### Flutter web itself

The same code everywhere, but drawn on a canvas (CanvasKit or skwasm/wasm):
MBs to download (the funi counter: 1.74 MB transferred, against 98 KB for
its jaspr rendering, its font included; brotli, 2026-12-03), text not in
the DOM, accessibility and SEO through the
semantics tree. Flutter's own DOM renderer (the "html renderer") was
deprecated and then removed in 2025 (not re-checked for this survey):
Flutter no longer offers html output.

### An earlier experiment of ours

The first take: a portable widget api with its own names, with renderers
for the DOM, an http server (zero js forms), a static site generator,
Flutter and the console. What funi changes:

| | the earlier experiment | funi |
|---|---|---|
| api | own names, own context (`copyWith`, threaded by hand) | Flutter's names and semantics, Flutter code compiles |
| element tree | none; each renderer keeps states its own way (server: a global store keyed by type) | hosted in the native tree (Flutter, jaspr): native diffing, state lifetime, dependencies |
| inherited data | fields of its build context | `InheritedWidget` + `dependOnInheritedWidgetOfExactType` |
| missed widget in a renderer | silently renders nothing (`is` chains) | compile error (sealed primitives) |
| platform entry | runner per target | one object per platform, `runApp` one line |
| strengths kept there | zero js server and static targets, console | — (the server target could be a third funi renderer) |

## Outside Dart (the same idea elsewhere; not re-checked for this survey)

- **React Native for Web**: React Native's primitives (View, Text, Image...)
  rendered as DOM elements, so one React Native app runs on iOS, Android and
  the web, developed with the native tooling. The closest analog to funi:
  a portable primitive set, one renderer per platform, the native one as the
  development home.
- **Compose Multiplatform (Kotlin)**: Compose for Web had two flavours,
  Compose HTML (DOM, its own html api) and the canvas renderer (the same
  Compose ui code). The same split as jaspr vs Flutter web; nothing bridges
  the two either.
- **Uno Platform (.NET)**: the WinUI api implemented on every platform; on
  WebAssembly it historically rendered real html elements (a Skia canvas
  renderer exists too). The "one api, native rendering per platform" model.

## Where funi sits

- Flutter-compatible source (not Flutter-like): a screen moves between a
  Flutter app and a funi app with an import change.
- Two real renderers: Flutter (all platforms, the dev host) and jaspr (DOM).
- Flutter as the development environment for a web app that ships as html.

The risk is the same as React Native for Web's: the portable subset must
stay one whose css mapping holds (design §7). A primitive that only works
on one side breaks the promise.
