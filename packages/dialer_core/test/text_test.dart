import 'package:dialer_core/dialer_core.dart';
import 'package:test/test.dart';

void main() {
  group('normalizeText, one test per row of the plan table (8-2, step 1)', () {
    test('Arabic yeh and alef maksura become Persian yeh', () {
      expect(normalizeText('علي'), 'علی');
      expect(normalizeText('مصطفى'), 'مصطفی');
    });
    test('Arabic kaf becomes Persian kaf', () {
      expect(normalizeText('كريم'), 'کریم');
    });
    test('teh marbuta, heh with yeh and heh goal become heh', () {
      expect(normalizeText('فاطمة'), 'فاطمه');
      expect(normalizeText('خانۀ'), 'خانه');
      expect(normalizeText('ساره'), normalizeText('سارہ'));
    });
    test('alef with hamza and alef wasla become alef; madda stays', () {
      expect(normalizeText('أحمد'), 'احمد');
      expect(normalizeText('إبراهيم'), 'ابراهیم');
      expect(normalizeText('ٱلله'), 'الله');
      expect(normalizeText('آرش'), 'آرش');
    });
    test('waw with hamza becomes waw, yeh with hamza becomes yeh', () {
      expect(normalizeText('مؤمن'), 'مومن');
      expect(normalizeText('رئیس'), 'رییس');
    });
    test('tatweel and harakat are removed', () {
      expect(normalizeText('محـــمّد'), 'محمد');
      expect(normalizeText('عَلِيّ'), 'علی');
    });
    test('zero-width non-joiner becomes a space', () {
      expect(normalizeText('محمد‌حسین'), 'محمد حسین');
    });
    test('Persian and Arabic digits become Latin', () {
      expect(normalizeText('۱۲۳ ٤٥٦'), '123 456');
    });
    test(
      'Latin is lower-cased and loses its marks; punctuation is a space',
      () {
        expect(normalizeText("  José-María,  O'Neil "), 'jose maria o neil');
      },
    );
    test('bidi marks disappear', () {
      expect(normalizeText('‏علی‎'), 'علی');
    });
  });

  group('scriptOf', () {
    test('tells the scripts apart', () {
      expect(scriptOf('علی'), Script.arabic);
      expect(scriptOf('ali'), Script.latin);
      expect(scriptOf('dr حسین'), Script.mixed);
      expect(scriptOf('123'), Script.digits);
      expect(scriptOf(''), Script.none);
    });
  });

  group('phoneticKey makes Persian, Arabic and Finglish meet', () {
    void same(String a, String b) => expect(
      phoneticKey(normalizeText(a)),
      phoneticKey(normalizeText(b)),
      reason: '$a / $b',
    );

    void close(String a, String b) => expect(
      keySimilarity(
        phoneticKey(normalizeText(a)),
        phoneticKey(normalizeText(b)),
      ),
      greaterThan(0.85),
      reason: '$a / $b',
    );

    test('names in two scripts', () {
      close('حسین', 'Hossein');
      close('محمد', 'Mohammad');
      close('محمد', 'Mohamad');
      close('فاطمه', 'Fatemeh');
      close('امید', 'Omid');
      close('وحید', 'Vahid');
      close('داوود', 'Davood');
      close('کوروش', 'Kourosh');
      close('شهرام', 'Shahram');
      close('احمد', 'Ahmad');
      close('رضایی', 'Rezaei');
      close('رضایی', 'Rezaie');
      close('زارعی', 'Zarei');
    });

    test('letters that sound alike in Persian share a key', () {
      same('زهرا', 'ظهرا');
      same('ذاکر', 'ضاکر');
      same('صادق', 'سادق');
      same('طاهر', 'تاهر');
      same('قاسم', 'غاسم');
      same('حسن', 'هسن');
    });

    test('و and ی read as consonant or vowel by position', () {
      expect(wordKey('خسروی'), 'xsrvi');
      expect(wordKey('رویا'), 'ruya');
      expect(wordKey('کیوان'), 'kivan');
      expect(wordKey('ایمان'), 'iman');
    });
  });

  group('similarity', () {
    test('Jaro-Winkler matches the textbook values', () {
      expect(jaroWinkler('martha', 'marhta'), closeTo(0.961, 0.001));
      expect(jaroWinkler('dixon', 'dicksonx'), closeTo(0.813, 0.001));
      expect(jaroWinkler('abc', 'abc'), 1);
      expect(jaroWinkler('', 'abc'), 0);
    });

    test('key distance makes vowels and near consonants cheap', () {
      expect(keyDistance('hsn', 'hsn'), 0);
      expect(keyDistance('hsn', 'hsin'), vowelCost);
      expect(keyDistance('hsn', 'hasn'), aCost);
      expect(keyDistance('bd', 'pd'), nearConsonantCost);
      expect(keyDistance('bd', 'md'), 1);
      expect(keyDistance('bd', 'db'), 1); // a transposition
    });

    test('key similarity is 1 for equal keys and 0 for empty ones', () {
      expect(keySimilarity('hsin', 'hsin'), 1);
      expect(keySimilarity('', ''), 0);
      expect(keySimilarity('hsin', 'hsn'), greaterThan(0.8));
    });
  });

  group('command words', () {
    test('are removed in all three languages', () {
      String strip(String s) => stripCommandWords(normalizeText(s));
      expect(strip('زنگ بزن به علی رضایی'), 'علی رضایی');
      expect(strip('به مامان زنگ بزن'), 'مامان');
      expect(strip('با سارا تماس بگیر'), 'سارا');
      expect(strip('شماره رضا رو بگیر'), 'رضا');
      expect(strip('اتصل على أحمد'), 'احمد');
      expect(strip('كلم فاطمة'), 'فاطمه');
      expect(strip('call John Smith please'), 'john smith');
      expect(strip('dial mom'), 'mom');
    });

    test('a name that is only a command word is kept', () {
      expect(stripCommandWords(normalizeText('تماس')), 'تماس');
      expect(stripCommandWords(normalizeText('call')), 'call');
    });

    test('Arabic "ب" attached to the name is read both ways', () {
      final variants = queryVariants('اتصل بأحمد');
      expect(variants, contains('احمد'));
      expect(queryVariants('اتصل ببسام'), contains('بسام'));
    });

    test('titles are optional', () {
      expect(queryVariants('دکتر زینب یوسفی'), contains('زینب یوسفی'));
      expect(withoutHonorifics('dr'), isNull);
      expect(withoutHonorifics('ali'), isNull);
    });
  });
}
