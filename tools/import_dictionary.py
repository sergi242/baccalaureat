#!/usr/bin/env python3
"""Enlarges the game dictionaries from open data (kept for reproducibility).

Sources (all open licences):
  * Princeton WordNet 3.0 + the Open Multilingual Wordnet (fr, es, pt):
    animals, fruits and vegetables, food, jobs, sports, body parts, objects.
  * Unicode CLDR through Babel: country names in fr, en, es, pt.
  * GeoNames (geonamescache): cities of more than 100 000 inhabitants.

Usage:  python3 tools/import_dictionary.py WORDNET_DIR OMW_DIR
  WORDNET_DIR  the "wordnet" folder of nltk_data (corpora/wordnet)
  OMW_DIR      the "omw-1.4" folder (with fra/, spa/, por/)
Writes app/assets/dict/*.json and backend/resources/dict/*.json (same files).
Existing words are kept; new ones are added without duplicates.
"""
import json
import os
import re
import sys
import unicodedata

from babel import Locale
import geonamescache
from nltk.corpus import WordNetCorpusReader

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WN_DIR, OMW_DIR = sys.argv[1], sys.argv[2]
LANGS = {'fr': 'fra', 'en': 'eng', 'es': 'spa', 'pt': 'por'}
# folder of each language inside omw-1.4 (Spanish lives in the MCR folder)
OMW_FOLDER = {'fra': 'fra', 'spa': 'mcr', 'por': 'por'}

wn = WordNetCorpusReader(WN_DIR, None)

# category -> WordNet roots (all their descendants are taken)
ROOTS = {
    'animal': ['animal.n.01'],
    'fruit': ['edible_fruit.n.01', 'vegetable.n.01', 'nut.n.01', 'herb.n.01'],
    'food': ['food.n.02', 'dish.n.02', 'beverage.n.01', 'baked_goods.n.01',
             'cheese.n.01', 'dessert.n.01', 'sauce.n.01', 'meat.n.01', 'seafood.n.01'],
    'job': ['professional.n.01', 'skilled_worker.n.01', 'craftsman.n.03',
            'serviceman.n.01', 'official.n.01'],
    'sport': ['sport.n.01', 'athletic_game.n.01'],
    'body_part': ['body_part.n.01'],
    'object': ['furniture.n.01', 'container.n.01', 'clothing.n.01',
               'tool.n.01', 'kitchen_utensil.n.01', 'musical_instrument.n.01',
               'toy.n.01', 'vehicle.n.01'],
}


# Words WordNet files under body parts, jobs... that have no place in a game.
VULGAR = {'encule', 'enculer', 'putain', 'pute', 'salope', 'merde', 'couille', 'couilles',
          'bite', 'con', 'connard', 'nique', 'niquer', 'chier', 'foutre', 'fuck', 'shit',
          'cunt', 'bitch', 'asshole', 'cock', 'dick', 'pussy', 'whore', 'slut', 'puta',
          'mierda', 'cono', 'cabron', 'pendejo', 'foda', 'caralho', 'merda', 'buceta'}


def key(s):
    s = unicodedata.normalize('NFD', s.lower())
    return re.sub(r'[^a-z0-9]', '', ''.join(c for c in s if unicodedata.category(c) != 'Mn'))


def clean(w):
    w = w.replace('_', ' ').strip()
    if not w or len(w) > 28 or re.search(r'\d', w) or w.count(' ') > 2:
        return None
    return w[0].upper() + w[1:]


def omw(lang3):
    """synset id (offset-pos) -> lemmas of that language."""
    out = {}
    with open(os.path.join(OMW_DIR, OMW_FOLDER[lang3], f'wn-data-{lang3}.tab'), encoding='utf8') as f:
        for line in f:
            if line.startswith('#'):
                continue
            parts = line.rstrip('\n').split('\t')
            if len(parts) == 3 and parts[1].endswith('lemma'):
                out.setdefault(parts[0], []).append(parts[2])
    return out


def synset_id(s):
    return '%08d-%s' % (s.offset(), s.pos())


# Keys of every capitalised English lemma (Latin names, genera, families):
# translations that just repeat them are not words a player would write.
LATIN = {key(l.name()) for sy in wn.all_synsets('n') for l in sy.lemmas() if l.name()[:1].isupper()}


def descendants(root):
    s = wn.synset(root)
    return [s] + list(s.closure(lambda x: x.hyponyms()))


def collect(lang, lang3, cat, table):
    words = {}
    for root in ROOTS[cat]:
        for s in descendants(root):
            if lang == 'en':
                names = [l.name() for l in s.lemmas() if not l.name()[0].isupper()]
            else:
                # Capitalised lemmas are Latin names, taxa or brands: skip.
                names = [n for n in table.get(synset_id(s), []) if not n[:1].isupper()]
            for n in names:
                c = clean(n)
                if c and key(c) and key(c) not in VULGAR and (lang == 'en' or key(c) not in LATIN):
                    words.setdefault(key(c), c)
    return words


def merge(existing, new):
    seen = {key(w) for w in existing}
    added = []
    for k, w in new.items():
        if k not in seen:
            seen.add(k)
            added.append(w)
    return existing + sorted(added, key=key)


def countries(lang):
    loc = Locale(lang)
    out = {}
    for code, name in loc.territories.items():
        if len(code) == 2 and code.isalpha() and code not in ('XA', 'XB', 'ZZ', 'EU', 'UN', 'QO', 'EZ'):
            c = clean(name)
            if c:
                out[key(c)] = c
    return out


def main():
    gc = geonamescache.GeonamesCache()
    cities = {}
    for c in gc.get_cities().values():
        if c['population'] >= 100000:
            n = clean(c['name'])
            if n:
                cities.setdefault(key(n), n)

    summary = {}
    for lang, lang3 in LANGS.items():
        path = os.path.join(ROOT, 'app/assets/dict', f'{lang}.json')
        data = json.load(open(path, encoding='utf8'))
        table = {} if lang == 'en' else omw(lang3)
        for cat in ROOTS:
            if cat not in data['categories']:
                continue
            words = data['categories'][cat].setdefault('words', [])
            data['categories'][cat]['words'] = merge(words, collect(lang, lang3, cat, table))
        if 'country' in data['categories']:
            cw = data['categories']['country']['words']
            data['categories']['country']['words'] = merge(cw, countries(lang))
        summary[lang] = {k: len(v['words']) for k, v in data['categories'].items()}
        for target in ('app/assets/dict', 'backend/resources/dict'):
            with open(os.path.join(ROOT, target, f'{lang}.json'), 'w', encoding='utf8') as f:
                json.dump(data, f, ensure_ascii=False, separators=(',', ':'))

    cpath = os.path.join(ROOT, 'app/assets/dict/common.json')
    common = json.load(open(cpath, encoding='utf8'))
    cw = common['categories']['city']['words']
    common['categories']['city']['words'] = merge(cw, cities)
    summary['common.city'] = len(common['categories']['city']['words'])
    for target in ('app/assets/dict', 'backend/resources/dict'):
        with open(os.path.join(ROOT, target, 'common.json'), 'w', encoding='utf8') as f:
            json.dump(common, f, ensure_ascii=False, separators=(',', ':'))
    print(json.dumps(summary, ensure_ascii=False, indent=1))


main()
