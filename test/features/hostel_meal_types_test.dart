import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_meal/features/hostels/domain/hostel_models.dart';
import 'package:hostel_meal/features/lookups/data/lookups_repository.dart';

void main() {
  const all = [
    LookupItem(id: 1, name: 'Breakfast', isActive: true),
    LookupItem(id: 2, name: 'Lunch', isActive: true),
    LookupItem(id: 3, name: 'Dinner', isActive: true),
    LookupItem(id: 9, name: 'Old supper', isActive: false),
  ];

  group('servedMealTypes', () {
    test('keeps only the meals the hostel serves, in the list order', () {
      expect(servedMealTypes(all, [3, 2]).map((t) => t.name), ['Lunch', 'Dinner']);
    });

    test('no declared meals (older API) means every active meal type', () {
      expect(servedMealTypes(all, const []).map((t) => t.name), ['Breakfast', 'Lunch', 'Dinner']);
    });

    test('an inactive meal type is never offered, even if declared', () {
      expect(servedMealTypes(all, [2, 9]).map((t) => t.name), ['Lunch']);
    });
  });

  group('HostelDetail.fromJson mealTypeIds', () {
    final base = {
      'id': 1,
      'name': 'H',
      'fixedMealEnabled': false,
      'fixedMealQuantity': 0,
      'createdAt': '2026-12-20T10:00:00+06:00',
      'yourRole': 'admin',
    };

    test('reads the served meals', () {
      expect(
          HostelDetail.fromJson({
            ...base,
            'mealTypeIds': [2, 3]
          }).mealTypeIds,
          [2, 3]);
    });

    test('missing (older API) reads as empty, which means all meals', () {
      expect(HostelDetail.fromJson(base).mealTypeIds, isEmpty);
    });
  });
}
