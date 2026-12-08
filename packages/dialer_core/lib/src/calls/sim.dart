import 'package:meta/meta.dart';

/// A SIM the phone can place a call with.
@immutable
class SimCard {
  const SimCard({required this.id, required this.label, this.slot, this.color});

  /// The system's handle for the calling account. Opaque to the app.
  final String id;

  /// What the person calls it: the name set in the system settings, or the
  /// carrier's name.
  final String label;

  /// The slot number as the person sees it (1, 2), when known.
  final int? slot;

  /// The colour the system shows for this SIM, as ARGB, when known.
  final int? color;

  @override
  bool operator ==(Object other) =>
      other is SimCard &&
      other.id == id &&
      other.label == label &&
      other.slot == slot &&
      other.color == color;

  @override
  int get hashCode => Object.hash(id, label, slot, color);

  @override
  String toString() => 'SimCard($id, slot $slot)';
}

/// What the app could learn about the SIMs.
@immutable
sealed class SimLookup {
  const SimLookup();
}

/// The app may not list the SIMs (no permission, or the system cannot say
/// which SIM is which). The call is placed without choosing one, and the
/// system decides.
final class SimsUnknown extends SimLookup {
  const SimsUnknown();
}

/// The SIMs that can place a call now. Empty when there is none, or in
/// flight mode.
final class SimsKnown extends SimLookup {
  SimsKnown(List<SimCard> sims) : sims = List.unmodifiable(sims);
  final List<SimCard> sims;
}
