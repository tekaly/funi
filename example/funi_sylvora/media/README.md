# The images of the Sylvora demo

Drawn for the demo (Sylvora is a fictional nature and culture place): `src/*.svg`
are the sources, the `.webp` files their rendering at their own size by
headless Chrome (quality 88), their lettering in Poppins, the font of the
app, with the files of `example/funi_demo_fonts` (regular and bold: the
heaviest weight the demos have).
The apps read them from
`https://tkhostelio-dev.web.app/exp/funi_sylvora_media/`
(`sylvoraMediaUrl`): a static folder, built in `build/media` by
`dart run tool/build_media.dart` (in `example/funi_sylvora`), to host
anywhere; the logo, the frame of the app, is an asset of the package
instead (`lib/assets/logo.webp`, `Image.asset`), in both apps.

| File | Size | Shown in |
|---|---|---|
| `../lib/assets/logo.webp` | 192 × 192 | the top bar (an asset) |
| `banner.webp` | 1080 × 360 | the home banner (the old mill by the river) |
| `grainotheque.webp` | 960 × 640 | the seed library article |
| `affiche.webp` | 600 × 840 | the poster article (its code is decorative, not a real QR code) |
| `chantier.webp` | 600 × 840 | the work day article (the dry stone walls) |
