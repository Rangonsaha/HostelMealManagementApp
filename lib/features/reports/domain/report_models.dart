import 'package:hostel_meal/core/json.dart';

class BillingTotals {
  const BillingTotals({
    required this.totalMeals,
    required this.foodExpense,
    required this.nonFoodExpense,
    this.mealRate,
    required this.nonFoodSharerCount,
    this.nonFoodSharePerSharer,
  });

  final double totalMeals;
  final double foodExpense;
  final double nonFoodExpense;
  final double? mealRate;
  final int nonFoodSharerCount;
  final double? nonFoodSharePerSharer;

  factory BillingTotals.fromJson(Json json) => BillingTotals(
    totalMeals: readDouble(json['totalMeals']),
    foodExpense: readDouble(json['foodExpense']),
    nonFoodExpense: readDouble(json['nonFoodExpense']),
    mealRate: readDoubleOrNull(json['mealRate']),
    nonFoodSharerCount: readInt(json['nonFoodSharerCount']),
    nonFoodSharePerSharer: readDoubleOrNull(json['nonFoodSharePerSharer']),
  );
}

class BillingMember {
  const BillingMember({
    required this.userId,
    required this.userName,
    required this.membershipStatus,
    required this.sharesNonFood,
    required this.meals,
    required this.foodCost,
    required this.nonFoodShare,
    required this.payable,
    required this.paid,
    required this.balance,
  });

  final int userId;
  final String userName;
  final String membershipStatus;
  final bool sharesNonFood;
  final double meals;
  final double foodCost;
  final double nonFoodShare;
  final double payable;
  final double paid;

  /// payable − paid. Positive: the member still owes this much. Negative: they paid in advance (credit).
  final double balance;

  bool get owes => balance > 0.004;
  bool get hasCredit => balance < -0.004;

  factory BillingMember.fromJson(Json json) => BillingMember(
    userId: readInt(json['userId']),
    userName: readString(json['userName']),
    membershipStatus: readString(json['membershipStatus']),
    sharesNonFood: readBool(json['sharesNonFood']),
    meals: readDouble(json['meals']),
    foodCost: readDouble(json['foodCost']),
    nonFoodShare: readDouble(json['nonFoodShare']),
    payable: readDouble(json['payable']),
    paid: readDouble(json['paid']),
    balance: readDouble(json['balance']),
  );
}

class MonthlyBilling {
  const MonthlyBilling({
    required this.year,
    required this.month,
    required this.isPastPeriod,
    required this.totals,
    required this.members,
    required this.foodCategories,
    required this.roundingRule,
    required this.warnings,
    required this.limitations,
  });

  final int year;
  final int month;
  final bool isPastPeriod;
  final BillingTotals totals;
  final List<BillingMember> members;
  final List<String> foodCategories;
  final String roundingRule;
  final List<String> warnings;
  final List<String> limitations;

  factory MonthlyBilling.fromJson(Json json) => MonthlyBilling(
    year: readInt(json['year']),
    month: readInt(json['month']),
    isPastPeriod: readBool(json['isPastPeriod']),
    totals: BillingTotals.fromJson(Map<String, dynamic>.from(json['totals'] as Map)),
    members: readList(json['members'], BillingMember.fromJson),
    foodCategories: readStringList(json['foodCategories']),
    roundingRule: readString(json['roundingRule']),
    warnings: readStringList(json['warnings']),
    limitations: readStringList(json['limitations']),
  );
}

class CategoryTotal {
  const CategoryTotal({required this.categoryId, required this.categoryName, required this.totalAmount});

  final int categoryId;
  final String categoryName;
  final double totalAmount;

  factory CategoryTotal.fromJson(Json json) => CategoryTotal(
    categoryId: readInt(json['categoryId']),
    categoryName: readString(json['categoryName']),
    totalAmount: readDouble(json['totalAmount']),
  );
}

class MealSummaryRow {
  const MealSummaryRow({
    required this.userId,
    required this.userName,
    required this.mealType,
    required this.totalQuantity,
  });

  final int userId;
  final String userName;
  final String mealType;
  final double totalQuantity;

  factory MealSummaryRow.fromJson(Json json) => MealSummaryRow(
    userId: readInt(json['userId']),
    userName: readString(json['userName']),
    mealType: readString(json['mealType']),
    totalQuantity: readDouble(json['totalQuantity']),
  );
}

class PaymentSummaryRow {
  const PaymentSummaryRow({required this.userId, required this.userName, required this.totalPaid});

  final int userId;
  final String userName;
  final double totalPaid;

  factory PaymentSummaryRow.fromJson(Json json) => PaymentSummaryRow(
    userId: readInt(json['userId']),
    userName: readString(json['userName']),
    totalPaid: readDouble(json['totalPaid']),
  );
}
