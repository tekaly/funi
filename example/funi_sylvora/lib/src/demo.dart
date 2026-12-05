/// The demo content of Sylvora, a fictional nature and culture place (a
/// tiers-lieu in an old spinning mill by a river: a shared garden,
/// workshops, artists in residence, a canteen): bundled, so the app needs
/// no server; its images are served from [sylvoraMediaUrl].
library;

import 'model.dart';

/// Where the images of the demo are served (the files of
/// `example/funi_sylvora/media`, `tool/build_media.dart`).
const sylvoraMediaUrl =
    'https://tkhostelio-dev.web.app/exp/funi_sylvora_media/';

/// [sylvoraMediaUrl], the base of the relative urls of the articles.
final sylvoraMediaBase = Uri.parse(sylvoraMediaUrl);

/// The package of the app, the one of its assets.
const sylvoraPackage = 'funi_sylvora';

/// The logo of the place, an asset of [sylvoraPackage]
/// (`lib/assets/logo.webp`): the frame of the app is bundled, the content
/// (banner, covers) comes from [sylvoraMediaUrl].
const sylvoraLogoAsset = 'assets/logo.webp';

/// The news, the dates and the home banner of the demo.
const sylvoraDemoContent = SylvoraContent(
  home: SylvoraHome(
    banner: '${sylvoraMediaUrl}banner.webp',
    alt:
        'Sylvora, tiers-lieu nature et culture : un jardin, des ateliers et '
        'des artistes dans une ancienne filature au bord de la rivière',
  ),
  news: [
    SylvoraNews(
      id: 'grainotheque',
      date: '2026-11-27',
      tag: 'Jardin',
      title: 'La grainothèque ouvre au jardin',
      summary:
          'Des graines de tomates, de haricots et de fleurs à emprunter, à '
          'semer et à rapporter à la fin de la saison.',
      cover: '${sylvoraMediaUrl}grainotheque.webp',
      bodyHtml: '''
<p>Dans l'ancienne salle des teintures, une armoire à tiroirs attend vos graines : la grainothèque de Sylvora ouvre ses portes au jardin.</p>
<p>Le principe est simple : vous <strong>empruntez</strong> un sachet, vous semez, et vous <strong>rapportez</strong> à l'automne quelques graines des plus beaux plants. Plus de <strong>80 variétés</strong> sont déjà au catalogue, presque toutes récoltées sur les terrasses du lieu.</p>
<h2>Quand venir</h2>
<p>La grainothèque est ouverte <strong>le samedi de 10&nbsp;h à 12&nbsp;h</strong>, pendant le marché du jardin. Les bénévoles du jardin vous conseillent pour vos semis.</p>
<p>Les graines sont gratuites ; une boîte à dons aide à acheter les sachets et les étiquettes.</p>
<p>Bonnes semailles, et n'hésitez pas à <em>partager vos variétés</em> !</p>
''',
    ),
    SylvoraNews(
      id: 'affiche-application',
      date: '2026-11-19',
      tag: 'Actualité',
      title: 'Application : une affiche à partager',
      summary:
          'Une affiche avec un QR code pour installer l’application, à '
          'poser au café, à la cantine et chez vos voisins.',
      cover: '${sylvoraMediaUrl}affiche.webp',
      bodyHtml: '''
<p>Pour que tout le programme du lieu tienne dans la poche, nous avons préparé une affiche à imprimer.</p>
<p>Affichez-la au café du village, à la bibliothèque ou à l'école : le QR code ouvre l'application, qui s'installe en un geste sur le téléphone.</p>
<p>Et pour commencer, venez découvrir <a href="#/actualites/grainotheque">la grainothèque du jardin</a>.</p>
''',
    ),
    SylvoraNews(
      id: 'video-filature',
      date: '2026-11-16',
      tag: 'Actualité',
      title: 'Vidéo : un an de chantier à la filature',
      summary:
          'La toiture, les terrasses et la grande salle : une année de '
          'travaux racontée par les bénévoles.',
      bodyHtml: '''
<p>Il y a un an, la vieille filature n'avait plus de toit. Dans cette vidéo, les bénévoles racontent la charpente refaite, les terrasses défrichées et la grande salle rouverte au public.</p>
<p>La vidéo sera <em>bientôt</em> visible dans l'application. En attendant, venez voir le jardin : <a href="#/actualites/grainotheque">la grainothèque</a> vient d'y ouvrir.</p>
''',
    ),
    SylvoraNews(
      id: 'chantier-murets',
      date: '2026-11-15',
      tag: 'Chantiers',
      title: 'Chantier participatif le 13 décembre : les murets du jardin',
      summary:
          'Une journée pour remonter en pierre sèche les murets des '
          'terrasses, ouverte à tous.',
      cover: '${sylvoraMediaUrl}chantier.webp',
      bodyHtml: '''
<p>Le 13 décembre, Sylvora vous invite à remonter les murets en pierre sèche des terrasses du jardin, tombés avec les pluies d'automne.</p>
<h2>Au programme</h2>
<p>Une initiation à la pierre sèche avec un muraillier, le tri des pierres, la pose et, à midi, <strong>une soupe partagée</strong> à la cantine.</p>
<p>Rendez-vous à <strong>9&nbsp;h&nbsp;30</strong> devant la grande salle. Gants et outils fournis ; prévoyez de bonnes chaussures. Les graines du jardin vous attendent à <a href="#/actualites/grainotheque">la grainothèque</a>.</p>
''',
    ),
    SylvoraNews(
      id: 'residences-2027',
      date: '2026-11-05',
      tag: 'Résidences',
      title: 'Résidences 2027 : l’appel est ouvert',
      summary: 'Deux résidences d’artistes par saison, en résumé.',
      bodyHtml: '''
<p>Pour la saison 2027, Sylvora accueille de nouveau des artistes en résidence dans l'ancienne magnanerie, transformée en atelier.</p>
<h2>En résumé</h2>
<p><strong>Deux résidences par saison</strong>, de deux à six semaines, un atelier lumineux et une chambre au lieu, et une restitution ouverte aux habitants.</p>
<p>Les candidatures sont ouvertes jusqu'au 31 janvier ; l'équipe répond à vos questions le samedi au jardin.</p>
''',
    ),
  ],
  events: [
    SylvoraEvent(
      id: 'chantier-murets',
      date: '2026-12-13',
      time: '09:30',
      title: 'Chantier participatif : les murets du jardin',
      type: 'Chantier',
      place: 'Terrasses du jardin',
    ),
    SylvoraEvent(
      id: 'concert-solstice',
      date: '2026-12-21',
      time: '18:00',
      title: 'Concert du solstice à la filature',
      type: 'Concert',
      place: 'Grande salle',
    ),
    SylvoraEvent(
      id: 'stage-ceramique',
      date: '2027-01-14',
      time: '09:00',
      end: '2027-01-15',
      title: 'Stage céramique « Émaux de cendres »',
      type: 'Atelier',
      place: 'Atelier céramique',
      status: 'À confirmer',
    ),
    SylvoraEvent(
      id: 'troc-graines',
      date: '2027-03-21',
      title: 'Troc de graines du printemps',
      type: 'Rencontre',
      place: 'Grainothèque',
    ),
    SylvoraEvent(
      id: 'fete-nature',
      date: '2027-05-22',
      end: '2027-05-26',
      title: 'Fête de la nature : le jardin en portes ouvertes',
      type: 'Rencontre',
      place: 'Jardin et rivière',
    ),
  ],
);
