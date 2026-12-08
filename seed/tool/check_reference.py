# Invented reference data for the name matcher (plan, M1/M2). No real person.
# Run from anywhere: python seed/tool/check_reference.py
import os
import sys, json, re
from collections import Counter
sys.stdout.reconfigure(encoding="utf-8")
b = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'reference')
cs = json.load(open(os.path.join(b, 'contacts_m1.json'), encoding='utf-8'))['contacts']
ps = json.load(open(os.path.join(b, 'pairs_m2.json'), encoding='utf-8'))['pairs']
err = []
ids = [c['id'] for c in cs]
if ids != ['c%04d' % (i + 1) for i in range(len(cs))]: err.append('ids')
if len(cs) < 520: err.append('few contacts')
nums = [p['number'] for c in cs for p in c['phones']]
if len(nums) != len(set(nums)): err.append('dup numbers')
if not all(re.fullmatch(r'\+999 \d+( \d+)*', n) for n in nums): err.append('bad number')
for c in cs:
    if not 1 <= len(c['phones']) <= 3 or sum(p['primary'] for p in c['phones']) > 1: err.append('phones ' + c['id'])
    if any(p['label'] not in ('mobile', 'home', 'work', 'other') for p in c['phones']): err.append('label')
    if not c['name'].strip(): err.append('name')
st = sum(c['starred'] for c in cs) / len(cs)
S = set(ids)
kc = Counter(p['kind'] for p in ps)
for p in ps:
    if not p['heard'].strip(): err.append('empty heard')
    if any(e not in S for e in p['expected']): err.append('bad id ' + p['heard'])
    if p['lang'] not in ('fa', 'ar', 'en'): err.append('lang')
    if p['kind'] == 'none' and p['expected']: err.append('none nonempty')
    if p['kind'] != 'none' and not p['expected']: err.append('empty expected')
mins = dict(homophone=50, command_fa=25, command_ar=15, command_en=15, finglish_spoken=30, persian_saved_latin_heard=15,
            arabic=30, english=25, dropped_syllable=20, reversed=10, prefix=10, nickname=5, arabic_letters=10, none=40)
for k, v in mins.items():
    if kc[k] < v: err.append('kind %s %d<%d' % (k, kc[k], v))
if kc['first_only'] + kc['last_only'] < 40: err.append('first/last')
amb = sum(len(p['expected']) > 1 for p in ps)
if amb > 0.1 * len(ps): err.append('ambiguous too many')
print('contacts', len(cs), 'pairs', len(ps), 'starred %.3f' % st, 'ambiguous', amb)
print(dict(kc))
print('ERRORS:', err if err else 'none')
