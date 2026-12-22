import 'package:hostel_meal/core/enums.dart';
import 'package:hostel_meal/core/json.dart';

class MealRequest {
  const MealRequest({
    required this.id,
    required this.userId,
    required this.userName,
    required this.mealTypeId,
    required this.mealType,
    required this.mealDate,
    required this.quantity,
    required this.status,
    required this.requestedAt,
    this.approvedAt,
    this.approvedBy,
  });

  final int id;
  final int userId;
  final String userName;
  final int mealTypeId;
  final String mealType;
  final DateTime mealDate;
  final double quantity;
  final MealRequestStatus status;
  final DateTime requestedAt;
  final DateTime? approvedAt;
  final int? approvedBy;

  bool get isPending => status == MealRequestStatus.pending;
  bool get isApproved => status == MealRequestStatus.approved;

  factory MealRequest.fromJson(Json json) => MealRequest(
    id: readInt(json['id']),
    userId: readInt(json['userId']),
    userName: readString(json['userName']),
    mealTypeId: readInt(json['mealTypeId']),
    mealType: readString(json['mealType']),
    mealDate: readDate(json['mealDate']),
    quantity: readDouble(json['quantity']),
    status: MealRequestStatus.parse(readString(json['status'])),
    requestedAt: readTimestamp(json['requestedAt']),
    approvedAt: readTimestampOrNull(json['approvedAt']),
    approvedBy: readIntOrNull(json['approvedBy']),
  );
}

/// What a user may do with a meal request. Mirrors the API's rules so the UI only offers
/// valid actions; the server still decides.
class MealRequestPermissions {
  const MealRequestPermissions({required this.canEdit, required this.canCancel, required this.canDecide});

  final bool canEdit;
  final bool canCancel;

  /// Approve or reject: admins only, pending meals only.
  final bool canDecide;

  bool get any => canEdit || canCancel || canDecide;

  factory MealRequestPermissions.of(
    MealRequest r, {
    required int? userId,
    required bool isAdmin,
    required DateTime today,
  }) {
    final ownFuture = r.userId == userId && !r.mealDate.isBefore(today);
    final mine = isAdmin || ownFuture;
    return MealRequestPermissions(
      // A member changes only a meal still waiting for approval; an admin may also change an approved one.
      canEdit: (r.isPending && mine) || (r.isApproved && isAdmin),
      canCancel: (r.isPending || r.isApproved) && mine,
      canDecide: r.isPending && isAdmin,
    );
  }
}

class DailyMeal {
  const DailyMeal({
    required this.id,
    required this.userId,
    required this.userName,
    required this.mealTypeId,
    required this.mealType,
    required this.mealDate,
    required this.quantity,
    required this.fixedQuantity,
    required this.manualQuantity,
  });

  final int id;
  final int userId;
  final String userName;
  final int mealTypeId;
  final String mealType;
  final DateTime mealDate;
  final double quantity;
  final double fixedQuantity;
  final double manualQuantity;

  factory DailyMeal.fromJson(Json json) => DailyMeal(
    id: readInt(json['id']),
    userId: readInt(json['userId']),
    userName: readString(json['userName']),
    mealTypeId: readInt(json['mealTypeId']),
    mealType: readString(json['mealType']),
    mealDate: readDate(json['mealDate']),
    quantity: readDouble(json['quantity']),
    fixedQuantity: readDouble(json['fixedQuantity']),
    manualQuantity: readDouble(json['manualQuantity']),
  );
}

class FixedMealsResult {
  const FixedMealsResult({
    required this.mealDate,
    required this.fixedMealRows,
    required this.meals,
    required this.notes,
  });

  final DateTime mealDate;
  final int fixedMealRows;
  final List<DailyMeal> meals;
  final List<String> notes;

  factory FixedMealsResult.fromJson(Json json) => FixedMealsResult(
    mealDate: readDate(json['mealDate']),
    fixedMealRows: readInt(json['fixedMealRows']),
    meals: readList(json['meals'], DailyMeal.fromJson),
    notes: readStringList(json['notes']),
  );
}
