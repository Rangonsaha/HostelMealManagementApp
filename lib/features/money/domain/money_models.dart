import 'package:hostel_meal/core/json.dart';

class Expense {
  const Expense({
    required this.id,
    required this.categoryId,
    required this.category,
    required this.amount,
    required this.expenseDate,
    this.description,
    required this.createdBy,
    required this.createdByName,
    required this.createdAt,
  });

  final int id;
  final int categoryId;
  final String category;
  final double amount;
  final DateTime expenseDate;
  final String? description;
  final int createdBy;
  final String createdByName;
  final DateTime createdAt;

  factory Expense.fromJson(Json json) => Expense(
    id: readInt(json['id']),
    categoryId: readInt(json['categoryId']),
    category: readString(json['category']),
    amount: readDouble(json['amount']),
    expenseDate: readDate(json['expenseDate']),
    description: readStringOrNull(json['description']),
    createdBy: readInt(json['createdBy']),
    createdByName: readString(json['createdByName']),
    createdAt: readTimestamp(json['createdAt']),
  );
}

class Payment {
  const Payment({
    required this.id,
    required this.userId,
    required this.userName,
    required this.amount,
    required this.paymentDate,
    this.description,
    required this.receivedBy,
    required this.receivedByName,
    required this.createdAt,
  });

  final int id;
  final int userId;
  final String userName;
  final double amount;
  final DateTime paymentDate;
  final String? description;
  final int receivedBy;
  final String receivedByName;
  final DateTime createdAt;

  factory Payment.fromJson(Json json) => Payment(
    id: readInt(json['id']),
    userId: readInt(json['userId']),
    userName: readString(json['userName']),
    amount: readDouble(json['amount']),
    paymentDate: readDate(json['paymentDate']),
    description: readStringOrNull(json['description']),
    receivedBy: readInt(json['receivedBy']),
    receivedByName: readString(json['receivedByName']),
    createdAt: readTimestamp(json['createdAt']),
  );
}
