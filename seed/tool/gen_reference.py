# Invented reference data for the name matcher (plan, M1/M2). No real person.
# Run from anywhere: python seed/tool/gen_reference.py
import sys; sys.stdout.reconfigure(encoding="utf-8")
import json, random, re, difflib, os, sys
from collections import Counter

rng = random.Random(20260101)
ZW = '\u200c'
PREF = {'آقای', 'اقای', 'خانم', 'دکتر', 'مهندس', 'حاج', 'حاجی', 'dr', 'mr', 'mrs', 'ms', 'eng'}
TR = str.maketrans({'ي': 'ی', 'ى': 'ی', 'ئ': 'ی', 'ك': 'ک', 'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ؤ': 'و',
                    'ة': 'ه', 'ہ': 'ه', 'ھ': 'ه', 'ۀ': 'ه'})


def ntoks(s, splitzw=True):
    s = s.replace(ZW, ' ' if splitzw else '')
    s = re.sub('[\u064b-\u065f\u0640\u0670]', '', s)
    s = s.translate(TR).lower()
    s = re.sub(r'[.,()\-–_]', ' ', s)
    return [x for x in s.split() if x not in PREF]


def key(s):
    return ''.join(ntoks(s))


C = []
taken = set()


def add(name, cat, alt=None, fa=None, dup=False):
    alt = alt or []
    keys = {key(name)} | {key(a) for a in alt}
    if fa:
        keys.add(key(fa))
    keys.discard('')
    if not dup and (keys & taken):
        return None
    taken.update(keys)
    c = dict(name=name, alt=alt, cat=cat, fa=fa, keys=keys)
    C.append(c)
    return c


def fill(cat, n, gen, **kw):
    have = sum(1 for c in C if c['cat'] == cat)
    tries = 0
    while have < n and tries < 20000:
        tries += 1
        r = gen()
        if r is None:
            continue
        if isinstance(r, tuple):
            name, extra = r
        else:
            name, extra = r, {}
        if add(name, cat, **extra, **kw):
            have += 1
    assert have >= n, (cat, have, n)


M = ['علی', 'محمد', 'حسین', 'رضا', 'مهدی', 'امیر', 'حسن', 'احمد', 'مجید', 'سعید', 'کامران', 'بهرام', 'شهرام', 'کوروش',
     'داریوش', 'آرش', 'پوریا', 'پویا', 'نیما', 'بابک', 'فرهاد', 'ناصر', 'جواد', 'مصطفی', 'یاسر', 'سامان', 'آرمان',
     'کیوان', 'بهزاد', 'ماهان', 'سینا', 'آرین', 'ایمان', 'حامد', 'وحید', 'فرید', 'قاسم', 'هادی', 'مسعود', 'منصور',
     'پارسا', 'سهراب', 'کاوه', 'شاهین', 'علیرضا', 'محمدرضا', 'امیرحسین', 'ابوالفضل', 'غلامرضا']
F = ['زهرا', 'فاطمه', 'مریم', 'سارا', 'آزاده', 'نرگس', 'لیلا', 'مینا', 'سمیرا', 'شیما', 'نسترن', 'آتنا', 'ندا', 'مهسا',
     'پریسا', 'شیرین', 'یاسمن', 'الهام', 'فرزانه', 'زینب', 'معصومه', 'رویا', 'شادی', 'پگاه', 'بهاره', 'سپیده', 'ترانه',
     'الناز', 'نازنین', 'آیدا', 'هانیه', 'کیانا', 'ژاله', 'طاهره', 'ثریا']
L = ['رضایی', 'محمدی', 'کریمی', 'حسینی', 'احمدی', 'موسوی', 'جعفری', 'صادقی', 'قاسمی', 'رحیمی', 'نوری', 'حیدری',
     'کاظمی', 'اکبری', 'یوسفی', 'شریفی', 'عباسی', 'مرادی', 'هاشمی', 'رستمی', 'سلطانی', 'فرهادی', 'طاهری', 'غفاری',
     'صفری', 'بیگی', 'زارعی', 'قربانی', 'ملکی', 'باقری', 'نجفی', 'کاویانی', 'تقوی', 'صالحی', 'دهقان', 'خسروی',
     'پناهی', 'توکلی', 'منصوری', 'سعیدی', 'ثابتی', 'ظریفی', 'عطاری', 'غلامی', 'فتحی', 'قنبری', 'ذاکری']
RAREL = ['اسفندیاری', 'بختیاری', 'پورمحمدی', 'تهرانچی', 'جهانگیری', 'خدابنده', 'دانشور', 'رسولی', 'زندی', 'سپهری',
         'شجاعی', 'عطایی', 'فروغی', 'گلشنی', 'لطفی', 'مشیری', 'نادری', 'واعظی', 'همتی', 'یگانه', 'ایزدی', 'بهمنی',
         'پاکزاد', 'تیموری', 'جلالی', 'چراغی']
RAREF = ['ارسلان', 'بردیا', 'تورج', 'جمشید', 'خشایار', 'رامین', 'سیاوش', 'شروین', 'فریبرز', 'کیارش', 'مهرداد',
         'نادر', 'هومن', 'یداله', 'اشکان', 'بیژن', 'پیمان', 'تیام', 'رستم', 'سهیل', 'گودرز', 'ضیا']

FL = {'علی': ['Ali'], 'محمد': ['Mohammad', 'Mohamad', 'Mohammed'], 'حسین': ['Hossein', 'Hosein', 'Hussein'],
      'رضا': ['Reza'], 'مهدی': ['Mehdi', 'Mahdi'], 'امیر': ['Amir'], 'حسن': ['Hassan', 'Hasan'], 'احمد': ['Ahmad'],
      'مجید': ['Majid'], 'سعید': ['Saeed', 'Saied'], 'کامران': ['Kamran'], 'بهرام': ['Bahram'],
      'شهرام': ['Shahram'], 'کوروش': ['Kourosh', 'Koorosh'], 'داریوش': ['Dariush'], 'آرش': ['Arash'],
      'پوریا': ['Pouria', 'Pooria'], 'پویا': ['Pouya'], 'نیما': ['Nima'], 'بابک': ['Babak'], 'فرهاد': ['Farhad'],
      'ناصر': ['Naser'], 'جواد': ['Javad'], 'مصطفی': ['Mostafa'], 'سامان': ['Saman'], 'آرمان': ['Arman'],
      'کیوان': ['Keyvan'], 'بهزاد': ['Behzad'], 'سینا': ['Sina'], 'حامد': ['Hamed'], 'وحید': ['Vahid'],
      'قاسم': ['Ghasem', 'Qasem'], 'هادی': ['Hadi'], 'مسعود': ['Masoud'], 'پارسا': ['Parsa'], 'کاوه': ['Kaveh'],
      'علیرضا': ['Alireza'], 'محمدرضا': ['Mohammadreza'], 'امیرحسین': ['Amirhossein'], 'زهرا': ['Zahra'],
      'فاطمه': ['Fatemeh', 'Fatima'], 'مریم': ['Maryam'], 'سارا': ['Sara'], 'آزاده': ['Azadeh'],
      'نرگس': ['Narges'], 'لیلا': ['Leila'], 'مینا': ['Mina'], 'سمیرا': ['Samira'], 'نسترن': ['Nastaran'],
      'ندا': ['Neda'], 'مهسا': ['Mahsa'], 'پریسا': ['Parisa'], 'شیرین': ['Shirin'], 'الهام': ['Elham'],
      'زینب': ['Zeinab'], 'معصومه': ['Masoumeh'], 'رویا': ['Roya'], 'شادی': ['Shadi'], 'سپیده': ['Sepideh'],
      'ترانه': ['Taraneh'], 'الناز': ['Elnaz'], 'نازنین': ['Nazanin']}
LL = {'رضایی': ['Rezaei', 'Rezaie'], 'محمدی': ['Mohammadi', 'Mohamadi'], 'کریمی': ['Karimi'],
      'حسینی': ['Hosseini', 'Hoseini'], 'احمدی': ['Ahmadi'], 'موسوی': ['Mousavi', 'Moosavi'], 'جعفری': ['Jafari'],
      'صادقی': ['Sadeghi'], 'قاسمی': ['Ghasemi', 'Qasemi'], 'رحیمی': ['Rahimi'], 'نوری': ['Nouri', 'Noori'],
      'حیدری': ['Heidari'], 'کاظمی': ['Kazemi'], 'اکبری': ['Akbari'], 'یوسفی': ['Yousefi'], 'شریفی': ['Sharifi'],
      'عباسی': ['Abbasi'], 'مرادی': ['Moradi'], 'هاشمی': ['Hashemi'], 'رستمی': ['Rostami'],
      'سلطانی': ['Soltani'], 'طاهری': ['Taheri'], 'غفاری': ['Ghaffari'], 'زارعی': ['Zarei'],
      'قربانی': ['Ghorbani'], 'باقری': ['Bagheri'], 'نجفی': ['Najafi'], 'صالحی': ['Salehi'],
      'خسروی': ['Khosravi'], 'پناهی': ['Panahi'], 'توکلی': ['Tavakoli'], 'منصوری': ['Mansouri'],
      'فتحی': ['Fathi'], 'غلامی': ['Gholami']}

# ---- 1. deliberate near-duplicates (reserve keys first) ----
ND = [
    ('سارا', {}), ('سار\u06c1', {}), ('ساره', {}), ('زهرا', {}), ('ظهرا', {}), ('حسن', {}), ('حسین', {}),
    ('محسن', {}), ('محسنی', {}),
    ('Ali Rezaei', dict(fa='علی رضایی')), ('Ali Rezaee', dict(fa='علی رضایی')),
    ('علی محمدی', {}), ('علی محمدی', {}),
    ('Mohammad Karimi', dict(fa='محمد کریمی')), ('Mohamad Karimi', dict(fa='محمد کریمی')),
    ('Sara Ahmadi', dict(fa='سارا احمدی')), ('Sarah Ahmady', dict(fa='سارا احمدی')),
    ('فاطمه زارعی', {}), ('فاطیما زارعی', {}),
    ('Kourosh Hashemi', dict(fa='کوروش هاشمی')), ('Koorosh Hashemi', dict(fa='کوروش هاشمی')),
    ('Ahmad Hosseini', dict(fa='احمد حسینی')), ('Ahmed Hosseini', dict(fa='احمد حسینی')),
]
for n, ex in ND:
    add(n, 'neardup', dup=True, **ex)

# words
for n in ['تماس', 'نور', 'امید']:
    add(n, 'word')

# long / mixed
LONG = [('Dr. حسین Ahmadi', dict(fa='حسین احمدی')),
        ('مهندس محمدرضا علی\u200cاکبر قاسمی\u200cنژاد معاون فنی شرکت', {}),
        ('دکتر فاطمه\u200cزهرا موسوی - مطب دندانپزشکی خیابان ولیعصر', {}),
        ('Mohammad Reza Karimi Nejad - Tehran Office Accounting Dept', {}),
        ('ابوالفضل آقای اکبری تعمیرکار کولر گازی ساختمان', {}),
        ('Maryam Sadeghi پرستار بچه طبقه سوم', {}),
        ('حاج آقا غلامحسین بقالی سر کوچه', {}),
        ('Ali کارواش', {}), ('Shahram پدر نیما', {}),
        ('Zahra Ghorbani - Daneshgah Azad Branch Library Secretary', {})]
for n, ex in LONG:
    assert add(n, 'long', **ex), n

# nicknames
NICK = [('مهندس بهزاد ملکی', ['بهی']), ('غلامرضا تقوی', ['غلام']), ('ابوالفضل سعیدی', ['ابی']),
        ('محمدرضا دهقان', ['ممد دهقان']), ('Fatemeh Zarei', ['فاطی'])]
for n, a in NICK:
    assert add(n, 'nick', alt=a, fa=('فاطمه زارعی' if n.startswith('Fatemeh') else None), dup=n.startswith('Fatemeh')), n

# family
FAM = ['مامان', 'بابا', 'خاله مریم', 'عمو رضا', 'دایی ناصر', 'عمه فاطمه', 'خاله زهرا', 'مامان بزرگ', 'بابا بزرگ',
       'مامانی', 'داداش پویا', 'آبجی سمیرا', 'عمو قاسم', 'خاله نسرین', 'دایی مجید', 'زن\u200cعمو لیلا', 'همسرم',
       'عمه ملوک']
for n in FAM:
    assert add(n, 'fa_family'), n

# ---- Persian ZWNJ ----
ZF = ['محمد\u200cحسین', 'محمد\u200cرضا', 'محمد\u200cمهدی', 'محمد\u200cامین', 'زهرا\u200cسادات', 'فاطمه\u200cسادات',
      'علی\u200cاکبر', 'امیر\u200cعلی', 'امیر\u200cمحمد', 'علی\u200cاصغر']
ZL = ['رضایی\u200cنژاد', 'حسین\u200cزاده', 'علی\u200cزاده', 'محمد\u200cزاده', 'اکبر\u200cزاده', 'قاسم\u200cزاده',
      'تقی\u200cزاده', 'میر\u200cعلی', 'عباس\u200cنژاد', 'حاجی\u200cپور']
for i in range(12):
    add(rng.choice(ZF) + ' ' + rng.choice(L), 'fa_zwnj')
fill('fa_zwnj', 24, lambda: rng.choice(rng.choice([M, F, ZF])) + ' ' + rng.choice(ZL))
# make sure each really contains ZWNJ
for c in C:
    if c['cat'] == 'fa_zwnj':
        assert ZW in c['name'], c['name']

# ---- rare firsts / lasts ----
for r in RAREL:
    add(rng.choice(M + F) + ' ' + r, 'fa_rare')
for r in RAREF:
    add(r + ' ' + rng.choice(L), 'fa_rare')

# ---- prefixed ----
def pref():
    if rng.random() < 0.5:
        f = rng.choice(M)
        p = rng.choice(['آقای', 'دکتر', 'مهندس', 'حاج', 'حاج'])
    else:
        f = rng.choice(F)
        p = rng.choice(['خانم', 'دکتر', 'مهندس', 'خانم'])
    s = p + ' ' + f
    if rng.random() < 0.8:
        s += ' ' + rng.choice(L)
    return s


fill('fa_prefix', 30, pref)
# first only
fill('fa_first', 28, lambda: rng.choice(M + F))
# full
fill('fa_full', 92, lambda: rng.choice(M if rng.random() < 0.55 else F) + ' ' + rng.choice(L))


# ---- Arabic-keyboard Persian ----
def akb():
    f = rng.choice(M if rng.random() < 0.5 else F)
    l = rng.choice(L)
    n = f + ' ' + l
    n2 = n.replace('ی', 'ي').replace('ک', 'ك')
    if n2 == n:
        return None
    return n2


fill('fa_arabickb', 40, akb)

# ---- Finglish ----
FK = list(FL)
LK = list(LL)


def fing():
    f = rng.choice(FK)
    l = rng.choice(LK)
    return (rng.choice(FL[f]) + ' ' + rng.choice(LL[l]), dict(fa=f + ' ' + l))


def fing1():
    f = rng.choice(FK)
    return (rng.choice(FL[f]), dict(fa=f))


fill('fing', 80, fing)
fill('fing1', 10, fing1)
for c in C:
    if c['cat'] == 'fing' and rng.random() < 0.17:
        c['alt'] = [c['fa']]

# ---- Arabic ----
FM = ['عبد الله', 'عبدالله', 'أحمد', 'محمد', 'علي', 'حسن', 'حسين', 'خالد', 'سعيد', 'يوسف', 'إبراهيم', 'إسماعيل',
      'مؤمن', 'رائد', 'فهد', 'سلطان', 'تركي', 'بدر', 'ماجد', 'عمر', 'طارق', 'وليد', 'زياد', 'سامي', 'هيثم',
      'مصطفى', 'محمود', 'ياسر', 'عادل', 'نبيل', 'جاسم', 'حمد', 'ناصر', 'عبد الرحمن', 'عبد العزيز', 'أنس', 'إياد',
      'أيمن']
FF = ['فاطمة', 'نور الهدى', 'آمنة', 'عائشة', 'هبة', 'سلمى', 'مريم', 'زينب', 'ليلى', 'سارة', 'رنا', 'دانة', 'نورة',
      'منى', 'هدى', 'إيمان', 'أسماء', 'رؤى', 'شيماء', 'لمياء', 'ريم', 'هيفاء']
LA = ['العمري', 'الحربي', 'القحطاني', 'الشمري', 'المصري', 'الحسيني', 'الخطيب', 'السيد', 'حداد', 'النجار', 'العبيدي',
      'الجبوري', 'الساعدي', 'الزعبي', 'الدوسري', 'العتيبي', 'المطيري', 'الشامي', 'البغدادي', 'القاسم', 'الأحمد',
      'الرفاعي', 'الشريف', 'الكعبي']
KUN = {'أبو خالد': ['Abu Khalid'], 'أم محمد': ['Umm Mohammed'], 'أبو فهد': [], 'أم أحمد': ['Umm Ahmad'],
       'أبو علي': [], 'أم يوسف': [], 'أبو عبد الله': ['Abu Abdullah'], 'أم نور': []}
for n, a in KUN.items():
    assert add(n, 'ar_kunya', alt=a), n
for n in ['أحمد', 'فاطمة', 'نور الهدى', 'إبراهيم', 'مؤمن', 'رائد', 'سلمى', 'هبة', 'دانة', 'نورة']:
    add(n, 'ar_first')
fill('ar_full', 62, lambda: rng.choice(FM if rng.random() < 0.55 else FF) + ' ' + rng.choice(LA))
# add a few phonetic alts
for c in C:
    if c['cat'] == 'ar_full' and c['name'].startswith('عبد الله'):
        c['alt'] = ['Abdullah ' + 'Al-' + 'Family']
        c['alt'] = []  # keep empty: no verified transliteration
# ---- English ----
EF = ['James', 'Emily', 'Michael', 'Sarah', 'David', 'Jessica', 'Daniel', 'Laura', 'Robert', 'Emma', 'Thomas',
      'Olivia', 'William', 'Sophie', 'Andrew', 'Hannah', 'Chris', 'Megan', 'Peter', 'Rachel', 'Mark', 'Anna', 'Paul',
      'Kate', 'Steven', 'Lucy', 'George', 'Claire', 'Henry', 'Grace']
EL = ['Wilson', 'Carter', 'Smith', 'Brown', 'Taylor', 'Anderson', 'Clark', 'Walker', 'Hall', 'Young', 'King',
      'Wright', 'Scott', 'Green', 'Baker', 'Adams', 'Nelson', 'Hill', 'Moore', 'Turner', 'Parker', 'Evans',
      'Collins', 'Edwards']
for n in ['Ahmed Hassan', 'Youssef Khalil', 'Omar Farouk', 'Layla Mansour', 'Karim Nasser', 'Yasmin Haddad']:
    assert add(n, 'en_arab'), n
for n in ['Dr. Emily Carter', 'Dr. Peter Hall', 'Mr. Smith', 'Mom']:
    add(n, 'en')
fill('en', 54, lambda: rng.choice(EF) + ' ' + rng.choice(EL))

# ---- finalize ----
rng.shuffle(C)
N = len(C)
nums = rng.sample(range(10 ** 7), N * 3)
ni = 0
out = []
star = set(rng.sample(range(N), round(N * 0.05)))
LABELS = ['mobile', 'home', 'work', 'other']
for i, c in enumerate(C):
    c['id'] = 'c%04d' % (i + 1)
    k = rng.choices([1, 2, 3], [70, 22, 8])[0]
    phones = []
    for j in range(k):
        n = nums[ni]
        ni += 1
        lab = 'mobile' if j == 0 else rng.choice(LABELS)
        phones.append({'number': '+999 %03d %04d' % (n // 10000, n % 10000), 'label': lab, 'primary': False})
    if k == 1:
        phones[0]['primary'] = rng.random() < 0.5
    elif rng.random() < 0.9:
        phones[rng.randrange(k)]['primary'] = True
    c['phones'] = phones
    c['starred'] = i in star
    out.append({'id': c['id'], 'name': c['name'], 'alt': c['alt'], 'phones': phones, 'starred': c['starred']})

# ---------------- pairs ----------------
P = []
seen = set()


def pair(heard, exp, kind, lang):
    k = (heard, kind)
    if k in seen:
        return False
    seen.add(k)
    P.append({'heard': heard, 'expected': exp, 'kind': kind, 'lang': lang})
    return True


def oracle(h):
    k = key(h)
    return [c['id'] for c in C if k in c['keys']]


def by(cat):
    return [c for c in C if c['cat'] == cat]


def hear_fa(name):
    return ' '.join(t for t in name.replace(ZW, ' ').split() if t not in PREF)


def exp_oracle(h):
    e = oracle(h)
    assert e, h
    return e


tokidx = {}
for c in C:
    ts = set(ntoks(c['name'])) | set(ntoks(c['fa'] or '')) | {t for a in c['alt'] for t in ntoks(a)}
    for t in ts:
        tokidx.setdefault(t, set()).add(c['id'])

full = by('fa_full')
zw = by('fa_zwnj')
rare = by('fa_rare')
prefc = by('fa_prefix')
fing_c = by('fing')

# exact_fa
cnt = 0
for c in full:
    if cnt >= 20:
        break
    if pair(hear_fa(c['name']), exp_oracle(hear_fa(c['name'])), 'exact_fa', 'fa'):
        cnt += 1
for c in zw[:4]:
    h = hear_fa(c['name'])
    pair(h, exp_oracle(h), 'exact_fa', 'fa')
for n in ['تماس', 'نور', 'امید']:
    pair(n, exp_oracle(n), 'exact_fa', 'fa')
for n in ['مامان', 'خاله مریم']:
    pair(n, exp_oracle(n), 'exact_fa', 'fa')
lg = {c['name']: c for c in C if c['cat'] == 'long'}
pair('دکتر حسین احمدی', [lg['Dr. حسین Ahmadi']['id']], 'exact_fa', 'fa')
pair('محمدرضا قاسمی نژاد', [lg['مهندس محمدرضا علی\u200cاکبر قاسمی\u200cنژاد معاون فنی شرکت']['id']], 'exact_fa', 'fa')
pair('علی کارواش', [lg['Ali کارواش']['id']], 'exact_fa', 'fa')
pair('Mohammad Reza Karimi Nejad', [lg['Mohammad Reza Karimi Nejad - Tehran Office Accounting Dept']['id']],
     'english', 'en')

# homophone
SW = {'ز': 'ذ', 'ذ': 'ز', 'ض': 'ظ', 'ظ': 'ز', 'س': 'ص', 'ث': 'س', 'ص': 'س', 'ت': 'ط', 'ط': 'ت', 'ق': 'غ',
      'غ': 'ق', 'ح': 'ه', 'ه': 'ح'}
PRI = ['ض', 'ظ', 'ذ', 'ز', 'ث', 'ص', 'ط', 'غ', 'ق', 'س', 'ت', 'ح', 'ه']
cands = full + zw + rare + prefc
rng.shuffle(cands)
hc = 0
for c in cands:
    if hc >= 54:
        break
    s = hear_fa(c['name'])
    for ch in PRI:
        i = s.find(ch)
        if i >= 0:
            h = s[:i] + SW[ch] + s[i + 1:]
            if oracle(h) == [] and pair(h, [c['id']], 'homophone', 'fa'):
                hc += 1
            break

# first_only / last_only
fo = lo = 0
for c in rare:
    toks = hear_fa(c['name']).split()
    if len(toks) != 2:
        continue
    if toks[0] in RAREF and len(tokidx[key(toks[0])]) == 1 and fo < 20:
        if pair(toks[0], [c['id']], 'first_only', 'fa'):
            fo += 1
    elif toks[1] in RAREL and len(tokidx[key(toks[1])]) == 1 and lo < 20:
        if pair(toks[1], [c['id']], 'last_only', 'fa'):
            lo += 1
assert fo >= 20 and lo >= 20, (fo, lo)
# ambiguous Alis
ali_en = sorted({c['id'] for c in C if 'ali' in ntoks(c['name'], False)})
ali_fa = sorted({c['id'] for c in C if 'علی' in (ntoks(c['name'], False) + ntoks(c['fa'] or '', False) +
                                                  [t for a in c['alt'] for t in ntoks(a, False)])})
pair('Ali', ali_en, 'first_only', 'en')
pair('علی', ali_fa, 'first_only', 'fa')

# command_fa
TF = ['زنگ بزن به {}', 'با {} تماس بگیر', 'شماره {} رو بگیر', 'به {} زنگ بزن']
for i, c in enumerate(full[20:42]):
    x = hear_fa(c['name'])
    pair(TF[i % 4].format(x), exp_oracle(x), 'command_fa', 'fa')
for i, n in enumerate(['مامان', 'بابا', 'عمو رضا']):
    pair(TF[i % 4].format(n), exp_oracle(n), 'command_fa', 'fa')

# command_ar
ar = by('ar_full')
TA = ['اتصل ب {}', 'اتصل على {}', 'كلم {}']
for i, c in enumerate(ar[:15]):
    x = c['name']
    pair(TA[i % 3].format(x), exp_oracle(x), 'command_ar', 'ar')

# command_en
TE = ['call {}', 'dial {}', 'phone {}', 'call {} mobile']
en = by('en') + by('en_arab')
lat = [c for c in en if c['name'] not in ('Mom',)][:8] + fing_c[:7]
for i, c in enumerate(lat):
    pair(TE[i % 4].format(c['name']), exp_oracle(c['name']), 'command_en', 'en')

# finglish_spoken
SPL = {'محمدرضا': 'محمد رضا', 'علیرضا': 'علی رضا', 'امیرحسین': 'امیر حسین'}
n = 0
for c in fing_c[15:]:
    if n >= 28:
        break
    h = c['fa']
    f, l = h.split()
    f = SPL.get(f, f) if rng.random() < 0.7 else f
    h = f + ' ' + l
    if pair(h, exp_oracle(h), 'finglish_spoken', 'fa'):
        n += 1
pair('محمد کریمی', exp_oracle('محمد کریمی'), 'finglish_spoken', 'fa')
pair('کوروش هاشمی', exp_oracle('کوروش هاشمی'), 'finglish_spoken', 'fa')

# persian_saved_latin_heard
n = 0
for c in full[42:] + prefc:
    if n >= 15:
        break
    toks = hear_fa(c['name']).split()
    if len(toks) == 2 and toks[0] in FL and toks[1] in LL:
        h = FL[toks[0]][0] + ' ' + LL[toks[1]][0]
        if oracle(h) == [] and pair(h, [c['id']], 'persian_saved_latin_heard', 'en'):
            n += 1
assert n >= 15, n

# arabic
def dropham(s):
    return s.translate(str.maketrans({'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ؤ': 'و', 'ئ': 'ي', 'ة': 'ه'}))


arc = [c for c in ar + by('ar_first') + by('ar_kunya')]
arc.sort(key=lambda c: 0 if re.search('[أإآؤئة]', c['name']) else 1)
n = 0
for c in arc:
    if n >= 30:
        break
    h = dropham(c['name'])
    if n % 3 == 2 or h == c['name']:
        if c['name'].startswith('عبد الله '):
            h = c['name'].replace('عبد الله ', 'عبدالله ', 1)
        elif c['name'].startswith('عبدالله '):
            h = c['name'].replace('عبدالله ', 'عبد الله ', 1)
    e = oracle(h)
    if c['id'] in e and pair(h, e, 'arabic', 'ar'):
        n += 1
assert n >= 30

# english
n = 0
for c in en:
    if n >= 25:
        break
    h = c['name']
    if h.startswith('Dr. '):
        h = h[4:]
    if h == 'Mom':
        continue
    if n % 4 == 3:
        h = h.lower()
    e = oracle(h)
    if c['id'] in e and pair(h, e, 'english', 'en'):
        n += 1

# dropped_syllable
DL = {'اکبری': 'اکری', 'جعفری': 'جفری', 'صادقی': 'صدقی', 'قاسمی': 'قسمی', 'رحیمی': 'رحمی', 'حیدری': 'حدری',
      'یوسفی': 'یسفی', 'شریفی': 'شرفی', 'عباسی': 'عبسی', 'مرادی': 'مردی', 'هاشمی': 'هشمی', 'سلطانی': 'سلطنی',
      'طاهری': 'طهری', 'غفاری': 'غفری', 'باقری': 'بقری', 'کاظمی': 'کظمی', 'قربانی': 'قربنی', 'توکلی': 'تکلی',
      'خسروی': 'خسوی', 'پناهی': 'پنهی', 'صالحی': 'صلحی', 'منصوری': 'منصری'}
DF = {'کامران': 'کامرن', 'شهرام': 'شهرم', 'بهرام': 'بهرم', 'فرهاد': 'فرهد', 'مسعود': 'مسود', 'مصطفی': 'مصفی'}
n = 0
for c in full + rare + prefc:
    if n >= 22:
        break
    t = hear_fa(c['name']).split()
    if len(t) != 2:
        continue
    if t[1] in DL:
        h = t[0] + ' ' + DL[t[1]]
    elif t[0] in DF:
        h = DF[t[0]] + ' ' + t[1]
    else:
        continue
    if oracle(h) == [] and pair(h, [c['id']], 'dropped_syllable', 'fa'):
        n += 1
assert n >= 20, n

# reversed
n = 0
for c in full[::-1]:
    if n >= 10:
        break
    t = hear_fa(c['name']).split()
    h = t[1] + ' ' + t[0]
    ts = sorted(ntoks(h))
    e = [x['id'] for x in C if sorted(ntoks(x['name'])) == ts]
    if c['id'] in e and pair(h, e, 'reversed', 'fa'):
        n += 1

# prefix
n = 0
for c in prefc:
    if n >= 6:
        break
    t = c['name'].split()
    p = t[0]
    core = ' '.join(t[1:])
    if len(t) < 3:
        continue
    h = core if n % 2 == 0 else ('دکتر ' if p != 'دکتر' else 'آقای ') + core
    if pair(h, exp_oracle(h), 'prefix', 'fa'):
        n += 1
for c in full[60:]:
    if n >= 10:
        break
    h = rng.choice(['دکتر ', 'آقای ', 'مهندس ']) + hear_fa(c['name'])
    if pair(h, exp_oracle(h), 'prefix', 'fa'):
        n += 1

# nickname
for c in by('nick'):
    pair(c['alt'][0], [c['id']], 'nickname', 'fa')

# arabic_letters
n = 0
for c in by('fa_arabickb'):
    if n >= 10:
        break
    h = c['name'].replace('ي', 'ی').replace('ك', 'ک')
    if pair(h, exp_oracle(h), 'arabic_letters', 'fa'):
        n += 1

# near-dup pairs (exact-key oracle)
nd_heard = [('سارا', 'fa'), ('ساره', 'fa'), ('زهرا', 'fa'), ('ظهرا', 'fa'), ('حسن', 'fa'), ('حسین', 'fa'),
            ('محسن', 'fa'), ('محسنی', 'fa'), ('علی محمدی', 'fa'), ('فاطمه زارعی', 'fa'), ('فاطیما زارعی', 'fa')]
for h, lg_ in nd_heard:
    pair(h, exp_oracle(h), 'exact_fa', lg_)
for h in ['Ali Rezaei', 'Ali Rezaee', 'Sara Ahmadi', 'Sarah Ahmady', 'Ahmad Hosseini', 'Ahmed Hosseini']:
    pair(h, exp_oracle(h), 'english', 'en')
pair('علی رضایی', exp_oracle('علی رضایی'), 'finglish_spoken', 'fa')

# none
NONE_FA = ['اسفندیار گشتاسبی', 'گیومرث ایلخانی', 'بیستون ورزنده', 'تهمینه کیانپور', 'ارژنگ شاهمرادی', 'هرمز بایگان',
           'اورمزد تیرانداز', 'شاپور اردلان', 'سودابه کمالوند', 'ماندانا زرینکلاه', 'هوشنگ پورنگ',
           'کیومرث دولتشاهی', 'فریدون سالاری', 'گرشاسب نریمانی', 'منیژه آقاجانی', 'تهمورث ایرانپور', 'ایرج دادگر',
           'گلرخ پاینده', 'زرتشت بهدین', 'مهرنوش اشرفی', 'رخشنده نیکبخت', 'کتایون صدری', 'آذرمیدخت وفادار', 'گشنسب آرمیتا']
NONE_AR = ['جمعة الفلاسي', 'سيف الغافري', 'ظافر الرميثي', 'بشاير الهاجري', 'عزام البلوشي', 'فواز الصباغ']
NONE_EN = ['Bartholomew Quigley', 'Octavia Fenwick', 'Cornelius Blackwood', 'Ignatius Pemberton', 'Winifred Ashcroft',
           'Ludovic Hargreaves']
alltok = set(tokidx)
allkeys = [k for c in C for k in c['keys']]


def check_none(h):
    ts = ntoks(h)
    bad = [t for t in ts if t in alltok]
    sim = max(difflib.SequenceMatcher(None, key(h), k).ratio() for k in allkeys)
    return bad, sim


warn = []
for i, nme in enumerate(NONE_FA):
    h = nme if i % 3 else TF[i % 4].format(nme)
    pair(h, [], 'none', 'fa')
    b, s = check_none(nme)
    if b or s > 0.75:
        warn.append((nme, b, s))
for i, nme in enumerate(NONE_AR):
    h = nme if i % 2 else TA[i % 3].format(nme)
    pair(h, [], 'none', 'ar')
    b, s = check_none(nme)
    if b or s > 0.75:
        warn.append((nme, b, s))
for i, nme in enumerate(NONE_EN):
    h = nme if i % 2 else TE[i % 3].format(nme)
    pair(h, [], 'none', 'en')
    b, s = check_none(nme)
    if b or s > 0.75:
        warn.append((nme, b, s))
for h, lg_ in [('سلام', 'fa'), ('hello', 'en'), ('بله', 'fa'), ('باشه', 'fa'), ('okay', 'en'), ('مرحبا', 'ar')]:
    pair(h, [], 'none', lg_)
print('none warnings:', warn)

# ---- write ----
base = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'reference')
os.makedirs(base, exist_ok=True)
with open(os.path.join(base, 'contacts_m1.json'), 'w', encoding='utf-8') as f:
    json.dump({'formatVersion': 1,
               'note': "Synthetic. No real person's address book. Numbers use the +999 prefix, which is not a working country code.",
               'contacts': out}, f, ensure_ascii=False, indent=1)
with open(os.path.join(base, 'pairs_m2.json'), 'w', encoding='utf-8') as f:
    json.dump({'formatVersion': 1,
               'note': 'What a speech recogniser might return, and which contacts are a correct answer.',
               'pairs': P}, f, ensure_ascii=False, indent=1)
print('contacts', N, Counter(c['cat'] for c in C))
print('pairs', len(P), Counter(p['kind'] for p in P))
print('ambiguous pairs', sum(1 for p in P if len(p['expected']) > 1))
