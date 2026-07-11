import 'package:flutter_test/flutter_test.dart';
import 'package:replica_zone/models/product.dart';
import 'package:replica_zone/services/api_service.dart';

void main() {
  group('ApiService instant search', () {
    test('returns realistic fallback products for a query', () {
      final results = ApiService.buildInstantSearchResults('shirt');

      expect(results, isNotEmpty);
      expect(
        results.any((product) => product.name.toLowerCase().contains('shirt')),
        isTrue,
      );
      expect(results.first.price, greaterThan(0));
      expect(results.first.oldPrice, greaterThan(results.first.price));
    });

    test('returns products for saree-style searches', () {
      final results = ApiService.buildInstantSearchResults('saree');

      expect(results, isNotEmpty);
      final matched = results.firstWhere(
        (product) => product.name.toLowerCase().contains('saree'),
        orElse: () => results.first,
      );
      expect(matched.name.toLowerCase(), contains('saree'));
      expect(matched.price, greaterThan(2500));
      expect(matched.oldPrice, greaterThan(matched.price));
    });
  });
}
