import 'dart:math' as math;

import 'package:dialer_core/dialer_core.dart';
import 'package:dialer_lib/l10n/gen/app_localizations.dart';
import 'package:dialer_lib/src/ui/brand.dart';
import 'package:dialer_lib/src/ui/theme.dart';
import 'package:flutter/material.dart';

/// The logo mark: speech bubble and sound wave, drawn from [BrandGeometry].
class BrandMark extends StatelessWidget {
  const BrandMark({this.size = 48, super.key});
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _BrandPainter(
        bubble: Theme.of(context).brightness == Brightness.dark
            ? const Color(BrandColors.mist)
            : const Color(BrandColors.indigo),
        bars: Theme.of(context).colorScheme.surface,
      ),
    ),
  );
}

class _BrandPainter extends CustomPainter {
  _BrandPainter({required this.bubble, required this.bars});
  final Color bubble;
  final Color bars;

  @override
  void paint(Canvas canvas, Size size) {
    const b = BrandGeometry.markBounds;
    final scale = size.width / math.max(b.width, b.height);
    canvas
      ..save()
      ..translate(
        (size.width - b.width * scale) / 2 - b.left * scale,
        (size.height - b.height * scale) / 2 - b.top * scale,
      )
      ..scale(scale);
    final fill = Paint()..color = bubble;
    const r = BrandGeometry.bubble;
    canvas.drawRRect(
      RRect.fromLTRBR(
        r.left,
        r.top,
        r.right,
        r.bottom,
        Radius.circular(r.radius),
      ),
      fill,
    );
    final tail = Path()
      ..moveTo(BrandGeometry.tail[0].$1, BrandGeometry.tail[0].$2);
    for (final (x, y) in BrandGeometry.tail.skip(1)) {
      tail.lineTo(x, y);
    }
    canvas.drawPath(tail..close(), fill);
    for (var i = 0; i < BrandGeometry.barCentresX.length; i++) {
      final bar = BrandGeometry.bar(i);
      canvas.drawRRect(
        RRect.fromLTRBR(
          bar.left,
          bar.top,
          bar.right,
          bar.bottom,
          Radius.circular(bar.radius),
        ),
        Paint()
          ..color = i == BrandGeometry.accentBar
              ? const Color(BrandColors.amber)
              : bars,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BrandPainter old) =>
      old.bubble != bubble || old.bars != bars;
}

/// Centres its child and keeps it no wider than reads well.
class ContentWidth extends StatelessWidget {
  const ContentWidth({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Larger text gets a wider column, so lines keep their length.
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    return Align(
      alignment: AlignmentDirectional.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: Breakpoints.maxContent * (scale < 1 ? 1 : scale),
        ),
        child: child,
      ),
    );
  }
}

/// A phone number: always left to right, with Latin digits, inside any
/// right-to-left text (plan, step 6).
class PhoneNumberText extends StatelessWidget {
  const PhoneNumberText(this.number, {this.style, super.key});
  final String number;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Text(
      latinDigits(number),
      style: style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
  );
}

/// A circle with the contact's first letter, in a colour picked from its
/// key, so the same contact always looks the same.
class ContactAvatar extends StatelessWidget {
  const ContactAvatar(this.contact, {super.key});
  final Contact contact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = [
      scheme.primaryContainer,
      scheme.secondaryContainer,
      scheme.tertiaryContainer,
    ];
    final onPalette = [
      scheme.onPrimaryContainer,
      scheme.onSecondaryContainer,
      scheme.onTertiaryContainer,
    ];
    final i =
        contact.key.codeUnits.fold<int>(0, (a, b) => a + b) % palette.length;
    final name = contact.name.trim();
    final letter = name.isEmpty ? '#' : String.fromCharCode(name.runes.first);
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: 24,
        backgroundColor: palette[i],
        foregroundColor: onPalette[i],
        child: Text(
          letter.toUpperCase(),
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

/// The label of a phone number in the person's language.
String phoneLabel(AppLocalizations l10n, PhoneEntry phone) =>
    switch (phone.label) {
      PhoneLabel.mobile => l10n.phoneMobile,
      PhoneLabel.home => l10n.phoneHome,
      PhoneLabel.work => l10n.phoneWork,
      PhoneLabel.other => l10n.phoneOther,
      PhoneLabel.custom => phone.customLabel ?? l10n.phoneOther,
    };

/// A panel with an icon, a title, a text and actions: the empty, error and
/// permission states.
class MessagePanel extends StatelessWidget {
  const MessagePanel({
    required this.icon,
    required this.title,
    this.body,
    this.actions = const [],
    super.key,
  });
  final IconData icon;
  final String title;
  final String? body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: theme.colorScheme.primary),
          const SizedBox(height: 16),
          Text(
            title,
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          if (body != null) ...[
            const SizedBox(height: 8),
            Text(
              body!,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: actions,
            ),
          ],
        ],
      ),
    );
  }
}
