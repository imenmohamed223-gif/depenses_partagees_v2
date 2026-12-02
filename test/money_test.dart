import 'package:flutter_test/flutter_test.dart';
import 'package:depenses_partagees/utils/money.dart';

void main() {
  test('partage égal 10,000 DT entre 3', () {
    final parts = partageEgal(10000, 3);
    expect(parts, [3334, 3333, 3333]);
    expect(parts.reduce((a, b) => a + b), 10000);
  });

  test('format', () {
    expect(formatDT(12500), '12,500 DT');
    expect(formatDT(47350), '47,350 DT');
    expect(formatDT(0), '0,000 DT');
    expect(formatDT(-500), '-0,500 DT');
  });

  test('format pour préremplir une saisie', () {
    expect(formatSaisieMontant(12500), '12,500');
    expect(formatSaisieMontant(1234), '1,234');
    expect(formatSaisieMontant(0), '0,000');
    expect(formatSaisieMontant(-500), '-0,500');
  });

  test('parse', () {
    expect(parseMillimes('12,500'), 12500);
    expect(parseMillimes('3'), 3000);
    expect(parseMillimes('abc'), null);
  });
}
