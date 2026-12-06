# funi_site_flutter_app

The landing page of funi (`../funi_site`) painted by Flutter: the same funi
app as the html site (`../funi_site_jaspr_app`), its language switched in
place (`?lang=fr` on the web).

- `flutter run -d linux`: the page on the desktop (hot reload). The
  platform folders are not kept in git: create the one to run on first
  (`flutter create --platforms linux .`).
- `dart run tool/build.dart`: the web build (wasm) in `build/web`, a
  static folder to host anywhere (it creates `web/` first;
  `--web-folder-only` only creates it).
- `flutter test tool/share_images_test.dart`: draws the share images of the
  html site (`../funi_site_jaspr_app/web/og/<lang>.png`, 1200 x 630), with
  the fonts of the site (Poppins, JetBrains Mono: assets of
  `funi_demo_fonts`).
- `flutter test tool/site_icons_test.dart`: draws the icon of the site and
  of the demos (`SiteIconApp`, the two dots of
  `../funi_site_jaspr_app/web/favicon.svg`): `../funi_web_icons` (the
  favicon and the manifest icons of every Flutter app, copied over its
  `web/` by its `tool/build.dart`) and the `web/apple-touch-icon.png` of
  every html app (the html demos get the site's `favicon.svg` too).

Live: https://tkhostelio-dev.web.app/exp/funi_site_flutter/

See `../../README.md`.
