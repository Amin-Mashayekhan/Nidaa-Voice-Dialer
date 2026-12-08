import 'package:dialer_core/dialer_core.dart';
import 'package:dialer_lib/dialer_lib.dart';
import 'package:dialer_lib/fakes.dart';

/// A small invented address book. Not anyone's real contacts.
List<Contact> sampleContacts() => [
  Contact(
    key: 'k-ali',
    name: 'علی رضایی',
    phones: const [
      PhoneEntry(number: '0912 111 2233', label: PhoneLabel.mobile),
    ],
  ),
  Contact(
    key: 'k-sara',
    name: 'سارا محمدی',
    phones: const [
      PhoneEntry(
        number: '0935 444 5566',
        label: PhoneLabel.mobile,
        primary: true,
      ),
      PhoneEntry(number: '021 8888 7777', label: PhoneLabel.home),
    ],
    starred: true,
  ),
  Contact(
    key: 'k-omar',
    name: 'عمر خالد',
    phones: const [
      PhoneEntry(number: '+971 50 123 4567', label: PhoneLabel.work),
    ],
  ),
  Contact(
    key: 'k-john',
    name: 'John Carter',
    phones: const [
      PhoneEntry(number: '+1 415 555 0101', label: PhoneLabel.mobile),
    ],
  ),
  Contact(
    key: 'k-help',
    name: 'Road help',
    phones: const [PhoneEntry(number: '112')],
  ),
];

/// Fakes plus a model wired to them, with the matcher running inline.
class Harness {
  Harness({
    PlatformCapabilities capabilities = PlatformCapabilities.android,
    List<Contact>? contacts,
  }) : fakes = FakeServices(
         capabilities: capabilities,
         contacts: contacts ?? sampleContacts(),
       ) {
    model = AppModel(services: fakes.services, worker: InlineMatchWorker());
  }

  final FakeServices fakes;
  late final AppModel model;

  /// Accepts the privacy notice and loads the contacts.
  Future<void> startAccepted() async {
    await model.load();
    await model.acceptPrivacy();
  }
}
