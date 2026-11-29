const _en = {
  'tagline': 'See which health centre near you is likely to have your medicine, before you travel.',
  'chooseLang': 'Choose your language',
  'privacy': 'Your location is only used on this phone to sort centres by distance. It is never stored. No account needed.',
  'allowLocation': 'Allow location and continue',
  'chooseSector': 'Choose my sector instead',
  'staffSignIn': 'Health centre staff? Sign in',
  'hello': 'Muraho',
  'findMedicine': 'Find your\nmedicine',
  'searchHint': 'Search a medicine…',
  'near': 'Near Kimironko, Gasabo · within 5 km',
  'change': 'Change',
  'radar': 'Radar near you',
  'watchlist': 'Your watchlist',
  'manage': 'Manage',
  'available': 'Likely available',
  'low': 'Running low — call first',
  'out': 'Not available',
  'stale': 'No recent count',
  'cancel': 'Cancel',
  'alerts': 'Alerts',
  'search': 'Search',
  'counted': 'Counted',
};

const _rw = {
  'tagline': 'Reba ikigo nderabuzima kiri hafi yawe gishobora kugira umuti wawe, mbere yo kugenda.',
  'chooseLang': 'Hitamo ururimi',
  'privacy': 'Aho uri bikoreshwa kuri iyi telefoni gusa mu gutondeka ibigo hakurikijwe intera. Ntibibikwa. Nta konti ikenewe.',
  'allowLocation': 'Emera aho uri ukomeze',
  'chooseSector': 'Hitamo umurenge wanjye',
  'staffSignIn': 'Uri umukozi w\'ikigo? Injira',
  'hello': 'Muraho',
  'findMedicine': 'Shaka\numuti wawe',
  'searchHint': 'Shaka umuti…',
  'near': 'Hafi ya Kimironko, Gasabo · muri km 5',
  'change': 'Hindura',
  'radar': 'Radari hafi yawe',
  'watchlist': 'Imiti ukurikirana',
  'manage': 'Genzura',
  'available': 'Birashoboka ko uhari',
  'low': 'Uri gushira — banza uhamagare',
  'out': 'Ntawuhari',
  'stale': 'Nta bubarure bushya',
  'cancel': 'Reka',
  'alerts': 'Imenyesha',
  'search': 'Shaka',
  'counted': 'Byabaruwe',
};

const _fr = {
  'tagline': 'Voyez quel centre de santé près de vous a probablement votre médicament, avant de vous déplacer.',
  'chooseLang': 'Choisissez votre langue',
  'allowLocation': 'Autoriser la position et continuer',
  'findMedicine': 'Trouvez votre\nmédicament',
  'searchHint': 'Chercher un médicament…',
  'available': 'Probablement disponible',
  'low': 'Stock faible — appelez avant',
  'out': 'Non disponible',
  'cancel': 'Annuler',
};

const languages = {'rw': 'Ikinyarwanda', 'en': 'English', 'fr': 'Français'};

String tr(String lang, String key) {
  final table = switch (lang) { 'rw' => _rw, 'fr' => _fr, _ => _en };
  return table[key] ?? _en[key] ?? key;
}
