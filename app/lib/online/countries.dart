/// Countries a player can pick: ISO code and name in fr, en, es, pt.
/// Each one has a flag in assets/flags.
const _countryNames = <String, List<String>>{
  'FR': ['France', 'France', 'Francia', 'França'],
  'BE': ['Belgique', 'Belgium', 'Bélgica', 'Bélgica'],
  'CH': ['Suisse', 'Switzerland', 'Suiza', 'Suíça'],
  'CA': ['Canada', 'Canada', 'Canadá', 'Canadá'],
  'LU': ['Luxembourg', 'Luxembourg', 'Luxemburgo', 'Luxemburgo'],
  'MC': ['Monaco', 'Monaco', 'Mónaco', 'Mônaco'],
  'MA': ['Maroc', 'Morocco', 'Marruecos', 'Marrocos'],
  'DZ': ['Algérie', 'Algeria', 'Argelia', 'Argélia'],
  'TN': ['Tunisie', 'Tunisia', 'Túnez', 'Tunísia'],
  'SN': ['Sénégal', 'Senegal', 'Senegal', 'Senegal'],
  'CI': ['Côte d\'Ivoire', 'Ivory Coast', 'Costa de Marfil', 'Costa do Marfim'],
  'CM': ['Cameroun', 'Cameroon', 'Camerún', 'Camarões'],
  'ML': ['Mali', 'Mali', 'Malí', 'Mali'],
  'CD': ['RD Congo', 'DR Congo', 'RD del Congo', 'RD Congo'],
  'HT': ['Haïti', 'Haiti', 'Haití', 'Haiti'],
  'US': ['États-Unis', 'United States', 'Estados Unidos', 'Estados Unidos'],
  'GB': ['Royaume-Uni', 'United Kingdom', 'Reino Unido', 'Reino Unido'],
  'IE': ['Irlande', 'Ireland', 'Irlanda', 'Irlanda'],
  'ES': ['Espagne', 'Spain', 'España', 'Espanha'],
  'MX': ['Mexique', 'Mexico', 'México', 'México'],
  'AR': ['Argentine', 'Argentina', 'Argentina', 'Argentina'],
  'CO': ['Colombie', 'Colombia', 'Colombia', 'Colômbia'],
  'CL': ['Chili', 'Chile', 'Chile', 'Chile'],
  'PE': ['Pérou', 'Peru', 'Perú', 'Peru'],
  'PT': ['Portugal', 'Portugal', 'Portugal', 'Portugal'],
  'BR': ['Brésil', 'Brazil', 'Brasil', 'Brasil'],
  'AO': ['Angola', 'Angola', 'Angola', 'Angola'],
  'MZ': ['Mozambique', 'Mozambique', 'Mozambique', 'Moçambique'],
  'DE': ['Allemagne', 'Germany', 'Alemania', 'Alemanha'],
  'IT': ['Italie', 'Italy', 'Italia', 'Itália'],
  'BJ': ['Bénin', 'Benin', 'Benín', 'Benim'],
  'BF': ['Burkina Faso', 'Burkina Faso', 'Burkina Faso', 'Burkina Faso'],
  'BI': ['Burundi', 'Burundi', 'Burundi', 'Burúndi'],
  'CF': [
    'Centrafrique',
    'Central African Republic',
    'República Centroafricana',
    'República Centro-Africana',
  ],
  'CG': ['Congo', 'Congo', 'Congo', 'Congo'],
  'GA': ['Gabon', 'Gabon', 'Gabón', 'Gabão'],
  'GN': ['Guinée', 'Guinea', 'Guinea', 'Guiné'],
  'MG': ['Madagascar', 'Madagascar', 'Madagascar', 'Madagascar'],
  'MR': ['Mauritanie', 'Mauritania', 'Mauritania', 'Mauritânia'],
  'NE': ['Niger', 'Niger', 'Níger', 'Níger'],
  'TG': ['Togo', 'Togo', 'Togo', 'Togo'],
  'TD': ['Tchad', 'Chad', 'Chad', 'Chade'],
  'RW': ['Rwanda', 'Rwanda', 'Ruanda', 'Ruanda'],
  'KE': ['Kenya', 'Kenya', 'Kenia', 'Quênia'],
  'NG': ['Nigeria', 'Nigeria', 'Nigeria', 'Nigéria'],
  'GH': ['Ghana', 'Ghana', 'Ghana', 'Gana'],
  'ZA': ['Afrique du Sud', 'South Africa', 'Sudáfrica', 'África do Sul'],
  'EG': ['Égypte', 'Egypt', 'Egipto', 'Egito'],
  'ET': ['Éthiopie', 'Ethiopia', 'Etiopía', 'Etiópia'],
  'DJ': ['Djibouti', 'Djibouti', 'Yibuti', 'Djibuti'],
  'KM': ['Comores', 'Comoros', 'Comoras', 'Comores'],
  'MU': ['Maurice', 'Mauritius', 'Mauricio', 'Maurício'],
  'CV': ['Cap-Vert', 'Cape Verde', 'Cabo Verde', 'Cabo Verde'],
  'GW': ['Guinée-Bissau', 'Guinea-Bissau', 'Guinea-Bisáu', 'Guiné-Bissau'],
  'GQ': [
    'Guinée équatoriale',
    'Equatorial Guinea',
    'Guinea Ecuatorial',
    'Guiné Equatorial',
  ],
  'ST': [
    'Sao Tomé-et-Principe',
    'São Tomé and Príncipe',
    'Santo Tomé y Príncipe',
    'São Tomé e Príncipe',
  ],
  'LY': ['Libye', 'Libya', 'Libia', 'Líbia'],
  'NL': ['Pays-Bas', 'Netherlands', 'Países Bajos', 'Países Baixos'],
  'SE': ['Suède', 'Sweden', 'Suecia', 'Suécia'],
  'NO': ['Norvège', 'Norway', 'Noruega', 'Noruega'],
  'DK': ['Danemark', 'Denmark', 'Dinamarca', 'Dinamarca'],
  'FI': ['Finlande', 'Finland', 'Finlandia', 'Finlândia'],
  'PL': ['Pologne', 'Poland', 'Polonia', 'Polônia'],
  'GR': ['Grèce', 'Greece', 'Grecia', 'Grécia'],
  'RO': ['Roumanie', 'Romania', 'Rumanía', 'Romênia'],
  'RU': ['Russie', 'Russia', 'Rusia', 'Rússia'],
  'TR': ['Turquie', 'Turkey', 'Turquía', 'Turquia'],
  'CN': ['Chine', 'China', 'China', 'China'],
  'JP': ['Japon', 'Japan', 'Japón', 'Japão'],
  'KR': ['Corée du Sud', 'South Korea', 'Corea del Sur', 'Coreia do Sul'],
  'IN': ['Inde', 'India', 'India', 'Índia'],
  'AU': ['Australie', 'Australia', 'Australia', 'Austrália'],
  'NZ': ['Nouvelle-Zélande', 'New Zealand', 'Nueva Zelanda', 'Nova Zelândia'],
  'LB': ['Liban', 'Lebanon', 'Líbano', 'Líbano'],
  'SA': ['Arabie saoudite', 'Saudi Arabia', 'Arabia Saudita', 'Arábia Saudita'],
  'AE': [
    'Émirats arabes unis',
    'United Arab Emirates',
    'Emiratos Árabes Unidos',
    'Emirados Árabes Unidos',
  ],
  'DO': [
    'République dominicaine',
    'Dominican Republic',
    'República Dominicana',
    'República Dominicana',
  ],
  'CU': ['Cuba', 'Cuba', 'Cuba', 'Cuba'],
  'VE': ['Venezuela', 'Venezuela', 'Venezuela', 'Venezuela'],
  'UY': ['Uruguay', 'Uruguay', 'Uruguay', 'Uruguai'],
  'EC': ['Équateur', 'Ecuador', 'Ecuador', 'Equador'],
  'BO': ['Bolivie', 'Bolivia', 'Bolivia', 'Bolívia'],
  'AT': ['Autriche', 'Austria', 'Austria', 'Áustria'],
  'UA': ['Ukraine', 'Ukraine', 'Ucrania', 'Ucrânia'],
};

const _langIndex = {'fr': 0, 'en': 1, 'es': 2, 'pt': 3};

/// Every supported country code.
List<String> get countryCodes => _countryNames.keys.toList();

bool isKnownCountry(String? code) =>
    code != null && _countryNames.containsKey(code.toUpperCase());

/// Name of the country in [lang] (fr, en, es, pt); the code if unknown.
String countryName(String? code, String lang) {
  final names = code == null ? null : _countryNames[code.toUpperCase()];
  if (names == null) return code ?? '';
  return names[_langIndex[lang] ?? 1];
}

/// Countries sorted by their name in [lang].
List<String> sortedCountries(String lang) =>
    countryCodes
      ..sort((a, b) => countryName(a, lang).compareTo(countryName(b, lang)));
