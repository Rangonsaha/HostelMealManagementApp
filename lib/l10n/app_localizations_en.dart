// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'package:hostel_meal/l10n/app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Meal Khata';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get tabHome => 'Home';

  @override
  String get tabMeals => 'Meals';

  @override
  String get tabMoney => 'Money';

  @override
  String get tabReports => 'Reports';

  @override
  String get hostelManagement => 'Hostel management';

  @override
  String get switchHostel => 'Switch hostel';

  @override
  String get downloadReport => 'Download monthly report (PDF)';

  @override
  String get reportSaved => 'Report saved';

  @override
  String get reportFailed => 'Could not save the report. Please try again.';

  @override
  String get reportUnavailable => 'Refresh the report before downloading.';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get save => 'Save';

  @override
  String get noConnection => 'No connection';

  @override
  String get couldNotLoad => 'Could not load this';

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get loading => 'Loading';

  @override
  String get working => 'Working';

  @override
  String get otherDate => 'Other date';

  @override
  String get amount => 'Amount';

  @override
  String get quantity => 'Quantity';

  @override
  String get less => 'Less';

  @override
  String get moreStep => 'More';

  @override
  String get moneyIn => 'Money in';

  @override
  String get moneyOut => 'Money out';

  @override
  String get thisMonth => 'This month';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String showingMonth(String month) {
    return 'Showing $month';
  }

  @override
  String dayAndDate(String day, String date) {
    return '$day, $date';
  }

  @override
  String get statusPending => 'Pending';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get codeActive => 'Active';

  @override
  String get codeUsedUp => 'Used up';

  @override
  String get codeExpired => 'Expired';

  @override
  String get codeRevoked => 'Revoked';

  @override
  String get vEnterAmount => 'Enter an amount';

  @override
  String get vTwoDecimals => 'Use a number with at most 2 decimals';

  @override
  String get vAtLeastCent => 'Must be at least 0.01';

  @override
  String get vAmountTooLarge => 'Amount is too large';

  @override
  String get vEnterQuantity => 'Enter a quantity';

  @override
  String get vQuantityMax => 'At most 99.99';

  @override
  String vMaxChars(int max) {
    final intl.NumberFormat maxNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String maxString = maxNumberFormat.format(max);

    return 'At most $maxString characters';
  }

  @override
  String get errValidation => 'Please check the form and try again.';

  @override
  String get errUnauthorized =>
      'Your session has expired. Please log in again.';

  @override
  String get errForbidden => 'You don\'t have permission to do that.';

  @override
  String get errNotFound => 'Not found.';

  @override
  String get errConflict => 'That conflicts with the current data.';

  @override
  String get errRateLimited =>
      'Too many attempts. Please try again in a minute.';

  @override
  String get errUnavailable =>
      'The service is temporarily unavailable. Please try again later.';

  @override
  String get errServer =>
      'Something went wrong on the server. Please try again.';

  @override
  String get errNetwork =>
      'Cannot reach the server. Check your connection and try again.';

  @override
  String get sessionExpired => 'Your session expired. Please log in again.';

  @override
  String get logIn => 'Log in';

  @override
  String get loginIntro => 'Use the email or phone number on your account.';

  @override
  String get emailOrPhone => 'Email or phone';

  @override
  String get enterEmailOrPhone => 'Enter your email or phone';

  @override
  String get password => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get enterPassword => 'Enter your password';

  @override
  String get noAccountRegister => 'Don\'t have an account? Register';

  @override
  String get noAccountPrompt => 'Don\'t have an account?';

  @override
  String get registerLink => 'Register';

  @override
  String get createAccount => 'Create account';

  @override
  String get registerIntro =>
      'You can join or create your hostel after registering.';

  @override
  String get fullName => 'Full name';

  @override
  String get enterYourName => 'Enter your name';

  @override
  String get email => 'Email';

  @override
  String get enterYourEmail => 'Enter your email';

  @override
  String get atLeast8 => 'At least 8 characters';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get passwordsDontMatch => 'Passwords do not match';

  @override
  String get haveAccountLogIn => 'Already have an account? Log in';

  @override
  String get cantReachServer => 'Can\'t reach the server';

  @override
  String get logOut => 'Log out';

  @override
  String get joinYourHostel => 'Join your hostel';

  @override
  String signedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get noHostelMessage =>
      'You are not in a hostel yet. Ask your hostel admin for a joining code, or create the hostel and invite the others.';

  @override
  String get joinWithCode => 'Join with a code';

  @override
  String get createAHostel => 'Create a hostel';

  @override
  String youJoined(String hostel) {
    return 'You joined $hostel.';
  }

  @override
  String get joinInvalidCode =>
      'That code is invalid, expired or already used. Ask your admin for a new one.';

  @override
  String get joinAlreadyMember => 'You are already a member of this hostel.';

  @override
  String get joinDeactivated =>
      'Your membership in this hostel was deactivated. Ask an admin to reactivate you.';

  @override
  String get joinUnavailable =>
      'Joining codes are not available on the server yet.';

  @override
  String get joinAHostel => 'Join a hostel';

  @override
  String get joinIntro =>
      'Enter the joining code your hostel admin gave you. Dashes and spaces don\'t matter.';

  @override
  String get joiningCode => 'Joining code';

  @override
  String get enterFullCode => 'Enter the full code';

  @override
  String get joinHostel => 'Join hostel';

  @override
  String hostelCreated(String hostel) {
    return '$hostel created. You are its admin.';
  }

  @override
  String get createHostelIntro =>
      'You will become its first admin and can invite members with joining codes.';

  @override
  String get hostelName => 'Hostel name';

  @override
  String get enterHostelName => 'Enter the hostel name';

  @override
  String get addressOptional => 'Address (optional)';

  @override
  String get phoneOptional => 'Phone (optional)';

  @override
  String get createHostel => 'Create hostel';

  @override
  String get addExpense => 'Add expense';

  @override
  String get recordPayment => 'Record payment';

  @override
  String get yourMeals => 'Your meals';

  @override
  String get request => 'Add';

  @override
  String get hostelThisMonth => 'Hostel this month';

  @override
  String hostelInMonth(String month) {
    return 'Hostel totals · $month';
  }

  @override
  String get recentActivity => 'Recent activity';

  @override
  String get seeAll => 'See all';

  @override
  String noBillFor(String month) {
    return 'No bill for $month';
  }

  @override
  String get nothingRecordedMonth =>
      'Nothing has been recorded for this month.';

  @override
  String noBillForYou(String month) {
    return 'No bill for you in $month';
  }

  @override
  String get noMealsOrPaymentsMonth =>
      'You have no meals or payments recorded this month.';

  @override
  String dueSoFarIn(String month) {
    return 'Due so far in $month';
  }

  @override
  String dueFor(String month) {
    return 'Due for $month';
  }

  @override
  String paidAdvanceFor(String month) {
    return 'Paid in advance for $month';
  }

  @override
  String advanceFor(String month) {
    return 'Advance for $month';
  }

  @override
  String settledFor(String month) {
    return 'Settled for $month';
  }

  @override
  String mealsRateNotSet(String meals) {
    return '$meals meals, rate not set yet';
  }

  @override
  String get sharedCosts => 'Shared costs';

  @override
  String splitWays(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Split $countString ways';
  }

  @override
  String get youPaid => 'You paid';

  @override
  String get loadingBalance => 'Loading balance';

  @override
  String get noMealsTodayTomorrow => 'No meals booked for today or tomorrow.';

  @override
  String fixedPlus(String fixed, String extra) {
    return '$fixed fixed + $extra';
  }

  @override
  String get fixedOnly => 'fixed';

  @override
  String pendingQty(String qty) {
    return '$qty pending';
  }

  @override
  String get noFiguresMonth => 'No figures for this month yet.';

  @override
  String get expenses => 'Expenses';

  @override
  String foodAndOther(String food, String other) {
    return 'Food $food, other $other';
  }

  @override
  String get meals => 'Meals';

  @override
  String get mealRate => 'Meal rate';

  @override
  String get setOnceMealsRecorded => 'Set once meals are recorded';

  @override
  String get foodExpensesPerMeal => 'Food expenses ÷ meals';

  @override
  String get depositsReceived => 'Deposits received';

  @override
  String addedBy(String name) {
    return 'Added by $name';
  }

  @override
  String get yourPayment => 'Your payment';

  @override
  String receivedBy(String name) {
    return 'Received by $name';
  }

  @override
  String noActivityIn(String month) {
    return 'No expenses or payments in $month.';
  }

  @override
  String get hostel => 'Hostel';

  @override
  String get notMemberTitle => 'You are not a member of this hostel';

  @override
  String get notMemberMessage =>
      'You may have left it, or an admin deactivated your membership.';

  @override
  String get continueLabel => 'Continue';

  @override
  String get actions => 'Actions';

  @override
  String get changeQuantity => 'Change quantity';

  @override
  String get cancelMeal => 'Cancel meal';

  @override
  String get cancelMealQ => 'Cancel meal?';

  @override
  String mealOnDate(String meal, String date) {
    return '$meal on $date';
  }

  @override
  String mealOnDateFor(String meal, String date, String name) {
    return '$meal on $date for $name';
  }

  @override
  String get mealCancelled => 'Meal cancelled.';

  @override
  String get quantityUpdated => 'Quantity updated.';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get approveMealQ => 'Approve this meal?';

  @override
  String get rejectMealQ => 'Reject this meal?';

  @override
  String get mealApproved => 'Meal approved.';

  @override
  String get mealRejected => 'Meal rejected.';

  @override
  String get approvals => 'Approvals';

  @override
  String get allCaughtUp => 'All caught up';

  @override
  String get noMealsWaiting => 'No meals are waiting for approval.';

  @override
  String get mealSentForApproval =>
      'Request sent. Your meal will count once an admin approves it.';

  @override
  String get askForMeal => 'Request a meal';

  @override
  String get submitMealRequest => 'Send request';

  @override
  String get tapToRequest => 'Tap \"Request a meal\" to send a request.';

  @override
  String get addDeposit => 'Add deposit';

  @override
  String get totalDeposits => 'Total deposits';

  @override
  String get yourCost => 'Your cost';

  @override
  String get cashBalance => 'Net balance';

  @override
  String get costBreakdown => 'Cost breakdown';

  @override
  String get mealNotifications => 'Meal notifications';

  @override
  String get noMealNotifications => 'No recent meal approvals.';

  @override
  String newMealRequest(String name) {
    return '$name requested a meal';
  }

  @override
  String get requestApproved => 'Your meal was approved';

  @override
  String mealsApproved(String count) {
    return '$count meals approved';
  }

  @override
  String get reviewRequests => 'Review requests';

  @override
  String get requestMeal => 'Add meal';

  @override
  String get myRequests => 'My meals';

  @override
  String get dailyMeals => 'Daily meals';

  @override
  String get noMealRequestsMonth => 'No meals added this month';

  @override
  String get tapRequestMeal => 'Tap \"Add meal\" to add one.';

  @override
  String requestsWaiting(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString meals are waiting for approval',
      one: '1 meal is waiting for approval',
    );
    return '$_temp0';
  }

  @override
  String get noMealsBookedMonth => 'No meals booked this month';

  @override
  String get approvedAndFixedAppear =>
      'Approved meals and fixed meals appear here.';

  @override
  String get totalMealsEveryone => 'Total meals (everyone)';

  @override
  String get myTotalMeals => 'My total meals';

  @override
  String fixedCommaRequested(String fixed, String requested) {
    return '$fixed fixed, $requested added';
  }

  @override
  String fixedPlusRequested(String fixed, String requested) {
    return '$fixed fixed + $requested added';
  }

  @override
  String get fixedCap => 'Fixed';

  @override
  String get mealBooked => 'Meal added.';

  @override
  String get alreadyBooked => 'You have already added this meal for that day.';

  @override
  String get noMealTypes =>
      'No meal types are available. Ask your admin to set them up.';

  @override
  String get meal => 'Meal';

  @override
  String get chooseMeal => 'Choose a meal';

  @override
  String get date => 'Date';

  @override
  String get sendRequest => 'Add meal';

  @override
  String get sendAndAddAnother => 'Save and add another';

  @override
  String get forMember => 'For member';

  @override
  String get loadingMembers => 'Loading members…';

  @override
  String nameMe(String name) {
    return '$name (me)';
  }

  @override
  String get expense => 'Expense';

  @override
  String get payment => 'Payment';

  @override
  String get expenseUpdated => 'Expense updated.';

  @override
  String get expenseAdded => 'Expense added.';

  @override
  String get deleteExpenseQ => 'Delete expense?';

  @override
  String deleteExpenseMessage(String category, String amount, String date) {
    return '$category, $amount on $date. This cannot be undone.';
  }

  @override
  String get delete => 'Delete';

  @override
  String get expenseDeleted => 'Expense deleted.';

  @override
  String get editExpense => 'Edit expense';

  @override
  String get category => 'Category';

  @override
  String get inactive => 'inactive';

  @override
  String get chooseCategory => 'Choose a category';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get expenseNoteHint => 'What was bought, from where';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get deleteExpense => 'Delete expense';

  @override
  String get payments => 'Payments';

  @override
  String get myPayments => 'My payments';

  @override
  String entries(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String get all => 'All';

  @override
  String get noExpensesMonth => 'No expenses this month';

  @override
  String get tapAddExpense => 'Tap \"Add expense\" to record one.';

  @override
  String get totalExpenses => 'Total expenses';

  @override
  String categoryTotal(String category) {
    return '$category total';
  }

  @override
  String get noPaymentsMonth => 'No payments this month';

  @override
  String get tapRecordPayment => 'Tap \"Record payment\" when a member pays.';

  @override
  String paidBy(String name) {
    return 'Paid by $name';
  }

  @override
  String get totalReceived => 'Total received';

  @override
  String get totalPaid => 'Total paid';

  @override
  String get paymentUpdated => 'Payment updated.';

  @override
  String get paymentRecorded => 'Payment recorded.';

  @override
  String get deletePaymentQ => 'Delete payment?';

  @override
  String deletePaymentMessage(String name, String amount, String date) {
    return '$name, $amount on $date. This cannot be undone.';
  }

  @override
  String get paymentDeleted => 'Payment deleted.';

  @override
  String get editPayment => 'Edit payment';

  @override
  String get member => 'Member';

  @override
  String get payerCantChange => 'The payer cannot be changed';

  @override
  String nameFormer(String name) {
    return '$name (former)';
  }

  @override
  String get chooseWhoPaid => 'Choose who paid';

  @override
  String get paymentNoteHint => 'e.g. bKash, cash';

  @override
  String get deletePayment => 'Delete payment';

  @override
  String get monthlyBill => 'Monthly bill';

  @override
  String get myBill => 'My bill';

  @override
  String get noBillThisMonth => 'No bill for this month';

  @override
  String get howRateIsSet => 'How the meal rate is set';

  @override
  String get members => 'Members';

  @override
  String youStillOweFor(String month) {
    return 'You still owe for $month';
  }

  @override
  String youPaidAheadFor(String month) {
    return 'You paid ahead for $month';
  }

  @override
  String nothingDueFor(String month) {
    return 'Nothing due for $month';
  }

  @override
  String get due => 'Due';

  @override
  String get advance => 'Advance';

  @override
  String get settled => 'Settled';

  @override
  String dueAmount(String amount) {
    return 'Due $amount';
  }

  @override
  String advanceAmount(String amount) {
    return 'Advance $amount';
  }

  @override
  String get myMeals => 'My meals';

  @override
  String get foodCost => 'Food cost';

  @override
  String get sharedNonFoodCost => 'Shared (non-food) cost';

  @override
  String get notShared => 'Not shared';

  @override
  String get payable => 'Payable';

  @override
  String get paid => 'Paid';

  @override
  String get foodExpenses => 'Food expenses';

  @override
  String get totalMeals => 'Total meals';

  @override
  String get noMealsYetDash => '— (no meals yet)';

  @override
  String get nonFoodExpenses => 'Non-food expenses';

  @override
  String get sharedBetween => 'Shared between';

  @override
  String countMembers(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get nonFoodShareEach => 'Non-food share each';

  @override
  String stillToCollectFrom(String amount, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount still to collect from $countString members',
      one: '$amount still to collect from 1 member',
    );
    return '$_temp0';
  }

  @override
  String mealsPayable(String meals, String amount) {
    return '$meals meals, payable $amount';
  }

  @override
  String get nonFoodShare => 'Non-food share';

  @override
  String get howBillCalculated => 'How this bill is calculated';

  @override
  String get billExplanation =>
      'Meal rate = food expenses ÷ total meals. Your food cost = your meals × meal rate. Non-food expenses are split equally between sharing members.';

  @override
  String foodCategories(String list) {
    return 'Food categories: $list';
  }

  @override
  String get expensesByCategory => 'Expenses by category';

  @override
  String get noExpensesThisMonth => 'No expenses this month.';

  @override
  String get total => 'Total';

  @override
  String get mealsByMember => 'Meals by member';

  @override
  String get noMealsThisMonth => 'No meals this month.';

  @override
  String get paymentsByMember => 'Payments by member';

  @override
  String get noPaymentsThisMonth => 'No payments this month.';

  @override
  String get showFormerMembers => 'Show former members';

  @override
  String get noMembers => 'No members';

  @override
  String get stillToCollectThisMonth => 'Still to collect this month';

  @override
  String fromMembers(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'From $countString members',
      one: 'From 1 member',
    );
    return '$_temp0';
  }

  @override
  String mealsCount(String meals) {
    return '$meals meals';
  }

  @override
  String fixedPerDay(String qty) {
    return 'fixed $qty/day';
  }

  @override
  String get admin => 'Admin';

  @override
  String get former => 'Former';

  @override
  String get changeOwnAccessQ => 'Change your own access?';

  @override
  String get changeOwnAccessMessage =>
      'You are changing your own role or status. You may lose admin access to this hostel.';

  @override
  String nameUpdated(String name) {
    return '$name updated.';
  }

  @override
  String joinedOn(String date) {
    return 'Joined $date';
  }

  @override
  String get role => 'Role';

  @override
  String get activeMember => 'Active member';

  @override
  String get canUseHostel => 'Can use the hostel';

  @override
  String get formerCanOnlySee =>
      'Former member: can only see their own past records';

  @override
  String get fixedMeal => 'Fixed meal';

  @override
  String get fixedMealType => 'Fixed meal type';

  @override
  String get noneOff => 'None (off)';

  @override
  String get perDay => 'Per day';

  @override
  String get logOutQ => 'Log out?';

  @override
  String get logOutMessage => 'You will need to log in again.';

  @override
  String leaveHostelQ(String hostel) {
    return 'Leave $hostel?';
  }

  @override
  String get leaveMessage =>
      'You will become a former member. You can still see your own past bills and payments, but to come back you need a new joining code.';

  @override
  String get leave => 'Leave';

  @override
  String youLeft(String hostel) {
    return 'You left $hostel.';
  }

  @override
  String roleOf(String role, String hostel) {
    return '$role of $hostel';
  }

  @override
  String get membersSubtitle => 'Balances, roles, status and fixed meals';

  @override
  String get joiningCodes => 'Joining codes';

  @override
  String get inviteNewMembers => 'Invite new members';

  @override
  String get generateFixedMeals => 'Generate fixed meals';

  @override
  String get generateFixedMealsSubtitle =>
      'Book every member\'s fixed meal for a day';

  @override
  String get hostelSettings => 'Hostel settings';

  @override
  String get hostelSettingsSubtitle => 'Name, address, fixed meals';

  @override
  String get account => 'Account';

  @override
  String get profile => 'Profile';

  @override
  String get changePassword => 'Change password';

  @override
  String leaveHostel(String hostel) {
    return 'Leave $hostel';
  }

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Phone\'s language';

  @override
  String languageSystemCaption(String language) {
    return 'Currently $language';
  }

  @override
  String get profileUpdated => 'Profile updated.';

  @override
  String get phoneInUse =>
      'That phone number is already used by another account.';

  @override
  String get emailCantChange => 'Your email can\'t be changed here';

  @override
  String get phoneLoginHelper => 'You can also log in with your phone number';

  @override
  String get passwordChanged => 'Password changed.';

  @override
  String get showPasswords => 'Show passwords';

  @override
  String get hidePasswords => 'Hide passwords';

  @override
  String get currentPassword => 'Current password';

  @override
  String get enterCurrentPassword => 'Enter your current password';

  @override
  String get newPassword => 'New password';

  @override
  String get chooseDifferentPassword => 'Choose a different password';

  @override
  String get confirmNewPassword => 'Confirm new password';

  @override
  String get revokeCodeQ => 'Revoke code?';

  @override
  String revokeCodeMessage(String code) {
    return 'Nobody will be able to join with $code any more.';
  }

  @override
  String get thisCode => 'this code';

  @override
  String get revoke => 'Revoke';

  @override
  String get codeRevokedSnack => 'Code revoked.';

  @override
  String get newCode => 'New code';

  @override
  String get noJoiningCodes => 'No joining codes yet';

  @override
  String get noJoiningCodesMessage =>
      'Create a code and share it with a new member so they can join.';

  @override
  String get codeGroupActive => 'Active';

  @override
  String get codeGroupPast => 'Used, expired or revoked';

  @override
  String codeNumber(int id) {
    final intl.NumberFormat idNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String idString = idNumberFormat.format(id);

    return 'Code #$idString';
  }

  @override
  String codeUsageExpires(int used, int max, String time) {
    final intl.NumberFormat usedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String usedString = usedNumberFormat.format(used);
    final intl.NumberFormat maxNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String maxString = maxNumberFormat.format(max);

    return 'Used $usedString of $maxString, expires $time';
  }

  @override
  String codeUsageExpired(int used, int max, String time) {
    final intl.NumberFormat usedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String usedString = usedNumberFormat.format(used);
    final intl.NumberFormat maxNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String maxString = maxNumberFormat.format(max);

    return 'Used $usedString of $maxString, expired $time';
  }

  @override
  String get newJoiningCode => 'New joining code';

  @override
  String codeCanBeUsed(int count, String time) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Can be used $countString times, until $time.',
      one: 'Can be used 1 time, until $time.',
    );
    return '$_temp0';
  }

  @override
  String get codeShownOnce =>
      'This code is shown only once. Copy it now and send it to the new member.';

  @override
  String get codeCopied => 'Code copied.';

  @override
  String get copy => 'Copy';

  @override
  String get done => 'Done';

  @override
  String daysCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get labelOptional => 'Label (optional)';

  @override
  String get labelHint => 'e.g. Room 204';

  @override
  String get numberOfUses => 'Number of uses';

  @override
  String get fewerUses => 'Fewer uses';

  @override
  String get moreUses => 'More uses';

  @override
  String get validFor => 'Valid for';

  @override
  String get create => 'Create';

  @override
  String get generateFixedMealsQ => 'Generate fixed meals?';

  @override
  String generateFixedMealsMessage(String date) {
    return 'Books every member\'s fixed meal for $date. Running it again for the same day is safe: it does not double-book.';
  }

  @override
  String get generate => 'Generate';

  @override
  String get fixedMealsOff =>
      'Fixed meals are turned off for this hostel. Turn them on in Hostel settings first.';

  @override
  String get fixedMeals => 'Fixed meals';

  @override
  String get fixedMealsIntro =>
      'Fixed meals are booked only when you generate them here. Each member\'s fixed meal type and quantity are set in Members.';

  @override
  String get day => 'Day';

  @override
  String fixedRowsFor(int count, String date) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString fixed meal rows for $date',
      one: '1 fixed meal row for $date',
    );
    return '$_temp0';
  }

  @override
  String get noMealsBookedDay => 'No meals were booked for this day.';

  @override
  String fixedRowCaption(String meal, String fixed, String requested) {
    return '$meal: fixed $fixed + added $requested';
  }

  @override
  String get hostelUpdated => 'Hostel updated.';

  @override
  String get address => 'Address';

  @override
  String get phone => 'Phone';

  @override
  String get useFixedMeals => 'Use fixed meals';

  @override
  String get useFixedMealsSubtitle =>
      'Book a set number of meals for members when an admin generates them';

  @override
  String get fixedMealsPerDay => 'Fixed meals per day';

  @override
  String get verifyEmailTitle => 'Verify your email';

  @override
  String verifyEmailMessage(String email) {
    return 'We sent a 6-digit code to $email. Enter it below.';
  }

  @override
  String get verificationCode => 'Verification code';

  @override
  String get verify => 'Verify';

  @override
  String get resendCode => 'Resend code';

  @override
  String resendCodeIn(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get codeSent => 'A new code is on its way.';

  @override
  String get wrongEmailSignOut => 'Wrong email? Sign out';

  @override
  String resendCodeAfter(String time) {
    return 'Resend code in $time';
  }

  @override
  String get errEmailNotVerified => 'Please verify your email address first.';

  @override
  String get errVerificationCodeInvalid => 'That code is not correct.';

  @override
  String get errVerificationCodeExpired =>
      'This code has expired. Tap Resend code for a new one.';

  @override
  String get errVerificationResendTooSoon =>
      'Please wait a moment before requesting a new code.';

  @override
  String get errVerificationDailyLimit =>
      'You\'ve reached today\'s limit of codes. Please try again later.';

  @override
  String get errEmailAlreadyVerified =>
      'Your email address is already verified.';

  @override
  String get errEmailSendFailed =>
      'We couldn\'t send the email. Try again in a minute.';

  @override
  String get errEmailVerificationUnavailable =>
      'Email verification isn\'t available right now.';

  @override
  String get forgotPasswordLink => 'Forgot password?';

  @override
  String get forgotPasswordTitle => 'Reset your password';

  @override
  String get forgotPasswordIntro =>
      'Enter your account email. We\'ll send you a 6-digit code.';

  @override
  String get sendCode => 'Send code';

  @override
  String resetCodeSentTo(String email) {
    return 'If an account exists for $email, we\'ve sent a code to it.';
  }

  @override
  String get resetPasswordButton => 'Set new password';

  @override
  String get errResetCodeInvalid =>
      'That code is wrong or has expired. Request a new one.';

  @override
  String get errPasswordResetUnavailable =>
      'Password reset isn\'t available right now. Ask your hostel admin for help.';

  @override
  String get enterValidEmail => 'Enter a valid email';

  @override
  String get resetCode => 'Reset code';

  @override
  String get backToLogin => 'Back to log in';

  @override
  String get enterResetCode => 'Enter the code from the email';

  @override
  String get dailyMealEntry => 'Daily meal entry';

  @override
  String get enterMeals => 'Enter meals';

  @override
  String get mealBreakfast => 'Breakfast';

  @override
  String get mealLunch => 'Lunch';

  @override
  String get mealDinner => 'Dinner';

  @override
  String get searchMemberHint => 'Name, ID or last 4 phone digits';

  @override
  String filterAll(String count) {
    return 'All $count';
  }

  @override
  String filterNotEntered(String count) {
    return 'Not entered $count';
  }

  @override
  String filterPending(String count) {
    return 'Waiting $count';
  }

  @override
  String filterChanged(String count) {
    return 'Changed $count';
  }

  @override
  String memberIdPhone(String id, String phone) {
    return 'ID $id · ••$phone';
  }

  @override
  String memberIdOnly(String id) {
    return 'ID $id';
  }

  @override
  String get waitingShort => 'Waiting';

  @override
  String pendingMealTitle(String name, String meal) {
    return '$name · $meal';
  }

  @override
  String oneMealMore(String name, String meal) {
    return '$name, $meal: one meal more';
  }

  @override
  String oneMealLess(String name, String meal) {
    return '$name, $meal: one meal less';
  }

  @override
  String get otherAdminLocked =>
      'Another admin\'s role and access can\'t be changed here.';

  @override
  String get slotNotEntered => 'Not entered';

  @override
  String get slotChanged => 'Changed';

  @override
  String slotFixed(String qty) {
    return 'Fixed $qty';
  }

  @override
  String requestedMeals(String qty) {
    return 'Asked for $qty';
  }

  @override
  String requestedAt(String time) {
    return 'Sent $time';
  }

  @override
  String typeTotal(String type, String qty) {
    return '$type: $qty meals';
  }

  @override
  String membersWithMeals(String count, String total) {
    return '$count of $total have meals';
  }

  @override
  String get addedMealsColumn => 'Added meals';

  @override
  String get discard => 'Discard';

  @override
  String reviewChanges(String count) {
    return 'Review changes ($count)';
  }

  @override
  String get noChanges => 'No changes';

  @override
  String get reviewTitle => 'Check before saving';

  @override
  String get reviewSubtitle => 'Match each name and number before you save.';

  @override
  String changeCount(String count) {
    return '$count changes';
  }

  @override
  String plusFixed(String qty) {
    return '+ $qty fixed';
  }

  @override
  String get editAgain => 'Edit again';

  @override
  String get confirmAndSave => 'Confirm and save';

  @override
  String get saving => 'Saving…';

  @override
  String mealsSaved(String count) {
    return 'Meal entries saved: $count';
  }

  @override
  String mealsPartlySaved(String saved, String failed) {
    return '$saved saved, $failed not saved. Check the red rows.';
  }

  @override
  String get changesDiscarded => 'Unsaved changes discarded';

  @override
  String get saveBeforeDateChange =>
      'Save or discard your changes before changing the date';

  @override
  String notTodayWarning(String date) {
    return 'Not today: you are editing $date';
  }

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String get discardChangesTitle => 'Discard unsaved changes?';

  @override
  String discardChangesMessage(String count) {
    return '$count changes are not saved yet.';
  }

  @override
  String get keepEditing => 'Keep editing';

  @override
  String mealApprovedFor(String name, String qty) {
    return '$name: $qty approved';
  }

  @override
  String mealRejectedFor(String name) {
    return '$name: request rejected';
  }

  @override
  String get noMembersMatch => 'No member matches this search';

  @override
  String get noActiveMembersYet => 'No active members yet';

  @override
  String decreaseMealFor(String name) {
    return '$name: one meal less';
  }

  @override
  String increaseMealFor(String name) {
    return '$name: one meal more';
  }

  @override
  String mealQuantityFor(String name, String type) {
    return '$name, $type meals';
  }

  @override
  String get mealsServed => 'Meals served';

  @override
  String get mealsServedHelp =>
      'Choose the meals your hostel serves. This can\'t be changed later.';

  @override
  String get chooseAtLeastOneMeal => 'Choose at least one meal';

  @override
  String get confirmMealsTitle => 'Meals can\'t be changed later';

  @override
  String confirmMealsBody(String meals) {
    return 'Your hostel will serve: $meals. Continue?';
  }

  @override
  String get mealsCannotChange =>
      'Set when the hostel was created. Can\'t be changed.';
}
