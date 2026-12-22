import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:hostel_meal/core/api/api_client.dart';
import 'package:hostel_meal/core/api/api_endpoint.dart';
import 'package:hostel_meal/core/json.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';

/// A meal type or an expense category (global reference data, shared by all hostels).
class LookupItem {
  const LookupItem({required this.id, required this.name, required this.isActive});

  final int id;
  final String name;
  final bool isActive;

  factory LookupItem.fromJson(Json json) => LookupItem(
    id: readInt(json['id']),
    name: readString(json['name']),
    isActive: readBool(json['isActive'], fallback: true),
  );
}

class LookupsRepository {
  LookupsRepository(this._api);

  final ApiClient _api;

  Future<List<LookupItem>> mealTypes() async => readList(await _api.get(ApiEndpoint.mealTypes), LookupItem.fromJson);

  Future<List<LookupItem>> expenseCategories() async =>
      readList(await _api.get(ApiEndpoint.expenseCategories), LookupItem.fromJson);
}

final lookupsRepositoryProvider = Provider<LookupsRepository>((ref) => LookupsRepository(ref.watch(apiClientProvider)));

/// All meal types, including inactive ones (needed to label old records).
final mealTypesProvider = FutureProvider<List<LookupItem>>((ref) async {
  ref.watch(currentUserIdProvider);
  return ref.watch(lookupsRepositoryProvider).mealTypes();
});

/// All expense categories, including inactive ones.
final expenseCategoriesProvider = FutureProvider<List<LookupItem>>((ref) async {
  ref.watch(currentUserIdProvider);
  return ref.watch(lookupsRepositoryProvider).expenseCategories();
});

/// The active meal types a hostel serves, in the order of [all].
/// An empty [served] (an older API) means every active type.
List<LookupItem> servedMealTypes(List<LookupItem> all, List<int> served) =>
    all.where((t) => t.isActive && (served.isEmpty || served.contains(t.id))).toList();

/// The meals a hostel offers when adding, entering or fixing meals. Use [mealTypesProvider] to label old records.
final hostelMealTypesProvider = FutureProvider.autoDispose.family<List<LookupItem>, int>((ref, hostelId) async {
  final all = ref.watch(mealTypesProvider.future);
  final detail = ref.watch(hostelDetailProvider(hostelId).future);
  return servedMealTypes(await all, (await detail).mealTypeIds);
});
