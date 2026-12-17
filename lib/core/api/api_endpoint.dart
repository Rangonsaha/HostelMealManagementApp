class ApiEndpoint {
  const ApiEndpoint._();

  // Auth
  static const String login = '/api/auth/login';
  static const String register = '/api/auth/register';
  static const String me = '/api/auth/me';
  static const String verifyEmail = '/api/auth/verify-email';
  static const String resendVerification = '/api/auth/verify-email/resend';
  static const String changePassword = '/api/auth/me/password';
  static const String forgotPassword = '/api/auth/forgot-password';
  static const String resetPassword = '/api/auth/reset-password';

  // Lookups
  static const String mealTypes = '/api/meal-types';
  static const String expenseCategories = '/api/expense-categories';

  // Hostels
  static const String hostels = '/api/hostels';
  static const String joinHostel = '/api/hostels/join';
  static String hostel(int hostelId) => '$hostels/$hostelId';
  static String hostelMembers(int hostelId) => '${hostel(hostelId)}/members';
  static String leaveHostel(int hostelId) => '${hostelMembers(hostelId)}/me/leave';
  static String hostelMember(int hostelId, int userId) => '${hostelMembers(hostelId)}/$userId';
  static String memberFixedMeal(int hostelId, int userId) => '${hostelMember(hostelId, userId)}/fixed-meal';
  static String joinCodes(int hostelId) => '${hostel(hostelId)}/join-codes';
  static String revokeJoinCode(int hostelId, int codeId) => '${joinCodes(hostelId)}/$codeId/revoke';

  // Meals
  static String mealRequests(int hostelId) => '${hostel(hostelId)}/meal-requests';
  static String mealRequest(int hostelId, int requestId) => '${mealRequests(hostelId)}/$requestId';
  static String cancelMealRequest(int hostelId, int requestId) => '${mealRequest(hostelId, requestId)}/cancel';
  static String approveMealRequest(int hostelId, int requestId) => '${mealRequest(hostelId, requestId)}/approve';
  static String rejectMealRequest(int hostelId, int requestId) => '${mealRequest(hostelId, requestId)}/reject';
  static String dailyMeals(int hostelId) => '${hostel(hostelId)}/daily-meals';
  static String generateFixedMeals(int hostelId) => '${hostel(hostelId)}/fixed-meals/generate';

  // Money
  static String expenses(int hostelId) => '${hostel(hostelId)}/expenses';
  static String expense(int hostelId, int expenseId) => '${expenses(hostelId)}/$expenseId';
  static String payments(int hostelId) => '${hostel(hostelId)}/payments';
  static String payment(int hostelId, int paymentId) => '${payments(hostelId)}/$paymentId';

  // Reports
  static String billingReport(int hostelId) => '${hostel(hostelId)}/reports/billing';
  static String expenseSummaryReport(int hostelId) => '${hostel(hostelId)}/reports/expenses/summary';
  static String expenseTotalReport(int hostelId) => '${hostel(hostelId)}/reports/expenses/total';
  static String mealSummaryReport(int hostelId) => '${hostel(hostelId)}/reports/meals/summary';
  static String mealUserTotalReport(int hostelId) => '${hostel(hostelId)}/reports/meals/user-total';
  static String paymentSummaryReport(int hostelId) => '${hostel(hostelId)}/reports/payments/summary';
  static String paymentTotalReport(int hostelId) => '${hostel(hostelId)}/reports/payments/total';
}
