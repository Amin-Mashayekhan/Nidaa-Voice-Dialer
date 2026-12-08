import 'package:dialer_core/dialer_core.dart';
import 'package:test/test.dart';

void main() {
  group('phone numbers', () {
    test('dialable digits keep + and * and #, fold Persian digits', () {
      expect(dialableDigits('+98 (912) 123-45 67'), '+989121234567');
      expect(dialableDigits('۰۹۱۲ ۱۲۳ ۴۵۶۷'), '09121234567');
      expect(dialableDigits('*141#'), '*141#');
      expect(dialableDigits('12+3'), '123');
    });

    test('the same line written two ways is the same number', () {
      expect(samePhoneNumber('+98 912 123 4567', '0912 123 4567'), isTrue);
      expect(samePhoneNumber('0912 123 4567', '0912 123 4568'), isFalse);
      expect(samePhoneNumber('110', '110'), isTrue);
      expect(samePhoneNumber('', ''), isFalse);
    });

    test('duplicates go, a primary one wins', () {
      final kept = dedupePhones(const [
        PhoneEntry(number: '0912 123 4567'),
        PhoneEntry(number: '+98 912 123 4567', primary: true),
        PhoneEntry(number: '021 1234 5678'),
      ]);
      expect(kept, hasLength(2));
      expect(kept.first.primary, isTrue);
    });

    test('special numbers go to the system dialer', () {
      expect(isSpecialNumber('112'), isTrue);
      expect(isSpecialNumber('115'), isTrue);
      expect(isSpecialNumber('*141#'), isTrue);
      expect(isSpecialNumber('#31#0912'), isTrue);
      expect(isSpecialNumber('0912 123 4567'), isFalse);
      expect(
        isSpecialNumber('0912 123 4567', platformSaysEmergency: true),
        isTrue,
      );
      expect(isSpecialNumber('12', platformSaysEmergency: false), isTrue);
    });
  });

  group('vCard', () {
    test('Android 2.1 export with quoted-printable UTF-8 over two lines', () {
      const text =
          'BEGIN:VCARD\r\n'
          'VERSION:2.1\r\n'
          'N;CHARSET=UTF-8;ENCODING=QUOTED-PRINTABLE:=D8=B1=D8=B6=D8=A7=DB=8C=DB=8C;=D8=B9=D9=84=DB=8C;;;\r\n'
          'FN;CHARSET=UTF-8;ENCODING=QUOTED-PRINTABLE:=D8=B9=D9=84=DB=8C=20=D8=B1=D8=B6=\r\n'
          '=D8=A7=DB=8C=DB=8C\r\n'
          'TEL;CELL;PREF:+98 999 000 0001\r\n'
          'TEL;HOME:+98 999 000 0002\r\n'
          'END:VCARD\r\n';
      final result = parseVCards(text);
      expect(result.contacts, hasLength(1));
      final c = result.contacts.single;
      expect(c.name, 'علی رضایی');
      expect(c.phones, hasLength(2));
      expect(c.phones.first.label, PhoneLabel.mobile);
      expect(c.phones.first.primary, isTrue);
      expect(c.phones.last.label, PhoneLabel.home);
      expect(c.key, 'vcf:1');
    });

    test('3.0 with folded lines, escapes, nickname, UID and phonetic name', () {
      const text =
          'BEGIN:VCARD\n'
          'VERSION:3.0\n'
          'UID:abc-1\n'
          'FN:Sara\\, the\n'
          '  builder\n'
          'NICKNAME:Sari,SS\n'
          'X-PHONETIC-FIRST-NAME:Saara\n'
          'item1.TEL;TYPE=WORK,VOICE:+1 555 0100\n'
          'PHOTO;ENCODING=b;TYPE=JPEG:AAAA\n'
          'END:VCARD\n';
      final c = parseVCards(text).contacts.single;
      expect(c.key, 'uid:abc-1');
      expect(c.name, 'Sara, the builder');
      expect(c.altNames, containsAll(['Sari', 'SS', 'Saara']));
      expect(c.phones.single.label, PhoneLabel.work);
    });

    test('4.0 pref parameter, tel: URI, and the name from N', () {
      const text =
          'BEGIN:VCARD\nVERSION:4.0\nN:Smith;John;;Dr.;\n'
          'TEL;VALUE=uri;PREF=1;TYPE=cell:tel:+1-555-0101\n'
          'END:VCARD\n';
      final c = parseVCards(text).contacts.single;
      expect(c.name, 'Dr. John Smith');
      expect(c.phones.single.number, '+1-555-0101');
      expect(c.phones.single.primary, isTrue);
    });

    test('cards without a name or a number are skipped and counted', () {
      const text =
          'BEGIN:VCARD\nFN:No Number\nEND:VCARD\n'
          'BEGIN:VCARD\nTEL:123456\nEND:VCARD\n'
          'BEGIN:VCARD\nFN:Ok\nTEL:+1 555 0102\nTEL:+1 555 0102\nEND:VCARD\n';
      final result = parseVCards(text);
      expect(result.contacts, hasLength(1));
      expect(result.skipped, 2);
      expect(result.contacts.single.phones, hasLength(1));
    });

    test('garbage gives nothing, not an error', () {
      expect(parseVCards('hello\nworld').contacts, isEmpty);
      expect(parseVCards('').contacts, isEmpty);
    });
  });
}
