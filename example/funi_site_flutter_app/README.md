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
- `flutter test tool/site_icons_test.dart`: draws the icons of the site
  (`SiteIconApp`, the two dots of `../funi_site_jaspr_app/web/favicon.svg`):
  `web_icons/` (the favicon and the manifest icons, copied over `web/` by
  `tool/build.dart`) and the html site's `web/apple-touch-icon.png`.

Live: https://tkhostelio-dev.web.app/exp/funi_site_flutter/

See `../../README.md`.
