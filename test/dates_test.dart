import 'package:depenses_partagees/utils/dates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'dateVersIso écrit en UTC avec une précision fixe à la milliseconde',
    () {
      final date = DateTime.utc(2026, 11, 2, 18, 45, 1, 123, 456);
      expect(dateVersIso(date), '2026-11-02T18:45:01.123Z');
    },
  );

  test('dateVersIso convertit une date locale en UTC', () {
    final locale = DateTime(2026, 11, 2, 18, 45);
    expect(dateVersIso(locale), dateVersIso(locale.toUtc()));
    expect(dateVersIso(locale), endsWith('Z'));
  });

  test('dateDepuisIso relit la date en heure locale', () {
    final date = DateTime(2026, 11, 2, 18, 45, 30);
    final relue = dateDepuisIso(dateVersIso(date));

    expect(relue.isUtc, isFalse);
    expect(relue.toUtc(), date.toUtc());
  });

  test('les dates stockées se trient comme du texte', () {
    final a = dateVersIso(DateTime.utc(2026, 1, 1, 10, 0, 0, 1, 999));
    final b = dateVersIso(DateTime.utc(2026, 1, 1, 10, 0, 0, 2));

    expect(a.length, b.length);
    expect(a.compareTo(b), lessThan(0));
  });

  test('accepte les millisecondes et les DateTime déjà typés', () {
    final millis = DateTime.utc(2026, 5, 1, 8).millisecondsSinceEpoch;
    expect(dateDepuisIso(millis).toUtc(), DateTime.utc(2026, 5, 1, 8));
    expect(
      dateDepuisIso(DateTime.utc(2026, 5, 1, 8)).toUtc(),
      DateTime.utc(2026, 5, 1, 8),
    );
  });

  test('une date absente ou illisible retombe sur maintenant', () {
    final avant = DateTime.now().subtract(const Duration(seconds: 1));
    final relue = dateDepuisIso('pas une date');

    expect(relue.isAfter(avant), isTrue);
    expect(dateDepuisIso(null).isAfter(avant), isTrue);
  });

  test('dateCourte ajoute les zéros et garde le jour local', () {
    expect(dateCourte(DateTime(2026, 3, 5)), '05/03/2026');
    expect(dateCourte(DateTime(2026, 11, 16, 23, 59)), '16/11/2026');
  });
}
