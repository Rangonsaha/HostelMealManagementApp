// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'package:hostel_meal/l10n/app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => 'মিল খাতা';

  @override
  String get today => 'আজ';

  @override
  String get yesterday => 'গতকাল';

  @override
  String get tomorrow => 'আগামীকাল';

  @override
  String get tabHome => 'হোম';

  @override
  String get tabMeals => 'মিল';

  @override
  String get tabMoney => 'হিসাব';

  @override
  String get tabReports => 'রিপোর্ট';

  @override
  String get hostelManagement => 'হোস্টেল ব্যবস্থাপনা';

  @override
  String get switchHostel => 'হোস্টেল বদলান';

  @override
  String get downloadReport => 'মাসিক রিপোর্ট ডাউনলোড করুন (PDF)';

  @override
  String get reportSaved => 'রিপোর্ট সেভ হয়েছে';

  @override
  String get reportFailed => 'রিপোর্ট সেভ করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get reportUnavailable => 'ডাউনলোডের আগে রিপোর্ট রিফ্রেশ করুন।';

  @override
  String get retry => 'আবার চেষ্টা করুন';

  @override
  String get cancel => 'বাতিল';

  @override
  String get confirm => 'নিশ্চিত করুন';

  @override
  String get save => 'সংরক্ষণ করুন';

  @override
  String get noConnection => 'সংযোগ নেই';

  @override
  String get couldNotLoad => 'লোড করা যায়নি';

  @override
  String get genericError => 'কিছু একটা সমস্যা হয়েছে। আবার চেষ্টা করুন।';

  @override
  String get loading => 'লোড হচ্ছে';

  @override
  String get working => 'কাজ চলছে';

  @override
  String get otherDate => 'অন্য তারিখ';

  @override
  String get amount => 'পরিমাণ';

  @override
  String get quantity => 'সংখ্যা';

  @override
  String get less => 'কম';

  @override
  String get moreStep => 'বেশি';

  @override
  String get moneyIn => 'টাকা জমা';

  @override
  String get moneyOut => 'টাকা খরচ';

  @override
  String get thisMonth => 'এই মাস';

  @override
  String get previousMonth => 'আগের মাস';

  @override
  String get nextMonth => 'পরের মাস';

  @override
  String showingMonth(String month) {
    return '$month দেখানো হচ্ছে';
  }

  @override
  String dayAndDate(String day, String date) {
    return '$day, $date';
  }

  @override
  String get statusPending => 'অপেক্ষমাণ';

  @override
  String get statusApproved => 'অনুমোদিত';

  @override
  String get statusRejected => 'প্রত্যাখ্যাত';

  @override
  String get statusCancelled => 'বাতিল';

  @override
  String get codeActive => 'সক্রিয়';

  @override
  String get codeUsedUp => 'ব্যবহার শেষ';

  @override
  String get codeExpired => 'মেয়াদ শেষ';

  @override
  String get codeRevoked => 'বাতিল করা হয়েছে';

  @override
  String get vEnterAmount => 'টাকার পরিমাণ লিখুন';

  @override
  String get vTwoDecimals => 'দশমিকের পর সর্বোচ্চ ২ ঘর পর্যন্ত লিখুন';

  @override
  String get vAtLeastCent => 'কমপক্ষে ০.০১ হতে হবে';

  @override
  String get vAmountTooLarge => 'পরিমাণটি অনেক বেশি';

  @override
  String get vEnterQuantity => 'সংখ্যা লিখুন';

  @override
  String get vQuantityMax => 'সর্বোচ্চ ৯৯.৯৯';

  @override
  String vMaxChars(int max) {
    final intl.NumberFormat maxNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String maxString = maxNumberFormat.format(max);

    return 'সর্বোচ্চ $maxString অক্ষর';
  }

  @override
  String get errValidation => 'ফর্মটি দেখে আবার চেষ্টা করুন।';

  @override
  String get errUnauthorized => 'আপনার সেশনের মেয়াদ শেষ। আবার লগ ইন করুন।';

  @override
  String get errForbidden => 'এটি করার অনুমতি আপনার নেই।';

  @override
  String get errNotFound => 'পাওয়া যায়নি।';

  @override
  String get errConflict => 'এটি বর্তমান তথ্যের সাথে মিলছে না।';

  @override
  String get errRateLimited =>
      'অনেকবার চেষ্টা করা হয়েছে। এক মিনিট পরে আবার চেষ্টা করুন।';

  @override
  String get errUnavailable =>
      'সার্ভিসটি সাময়িকভাবে বন্ধ। কিছুক্ষণ পরে আবার চেষ্টা করুন।';

  @override
  String get errServer => 'সার্ভারে সমস্যা হয়েছে। আবার চেষ্টা করুন।';

  @override
  String get errNetwork =>
      'সার্ভারে পৌঁছানো যাচ্ছে না। ইন্টারনেট সংযোগ দেখে আবার চেষ্টা করুন।';

  @override
  String get sessionExpired => 'আপনার সেশনের মেয়াদ শেষ। আবার লগ ইন করুন।';

  @override
  String get logIn => 'লগ ইন';

  @override
  String get loginIntro => 'আপনার অ্যাকাউন্টের ইমেইল বা ফোন নম্বর দিন।';

  @override
  String get emailOrPhone => 'ইমেইল বা ফোন';

  @override
  String get enterEmailOrPhone => 'ইমেইল বা ফোন নম্বর লিখুন';

  @override
  String get password => 'পাসওয়ার্ড';

  @override
  String get showPassword => 'পাসওয়ার্ড দেখান';

  @override
  String get hidePassword => 'পাসওয়ার্ড লুকান';

  @override
  String get enterPassword => 'পাসওয়ার্ড লিখুন';

  @override
  String get noAccountRegister => 'অ্যাকাউন্ট নেই? নিবন্ধন করুন';

  @override
  String get noAccountPrompt => 'অ্যাকাউন্ট নেই?';

  @override
  String get registerLink => 'নিবন্ধন করুন';

  @override
  String get createAccount => 'অ্যাকাউন্ট খুলুন';

  @override
  String get registerIntro =>
      'নিবন্ধনের পর আপনার হোস্টেলে যোগ দিতে বা নতুন হোস্টেল খুলতে পারবেন।';

  @override
  String get fullName => 'পুরো নাম';

  @override
  String get enterYourName => 'আপনার নাম লিখুন';

  @override
  String get email => 'ইমেইল';

  @override
  String get enterYourEmail => 'ইমেইল লিখুন';

  @override
  String get atLeast8 => 'কমপক্ষে ৮ অক্ষর';

  @override
  String get confirmPassword => 'পাসওয়ার্ড আবার লিখুন';

  @override
  String get passwordsDontMatch => 'পাসওয়ার্ড মিলছে না';

  @override
  String get haveAccountLogIn => 'আগে থেকেই অ্যাকাউন্ট আছে? লগ ইন করুন';

  @override
  String get cantReachServer => 'সার্ভারে পৌঁছানো যাচ্ছে না';

  @override
  String get logOut => 'লগ আউট';

  @override
  String get joinYourHostel => 'আপনার হোস্টেলে যোগ দিন';

  @override
  String signedInAs(String name) {
    return '$name হিসেবে লগ ইন করা আছে';
  }

  @override
  String get noHostelMessage =>
      'আপনি এখনো কোনো হোস্টেলে নেই। হোস্টেলের অ্যাডমিনের কাছ থেকে যোগদান কোড নিন, অথবা নিজে হোস্টেল খুলে অন্যদের আমন্ত্রণ জানান।';

  @override
  String get joinWithCode => 'কোড দিয়ে যোগ দিন';

  @override
  String get createAHostel => 'নতুন হোস্টেল খুলুন';

  @override
  String youJoined(String hostel) {
    return 'আপনি $hostel-এ যোগ দিয়েছেন।';
  }

  @override
  String get joinInvalidCode =>
      'কোডটি ভুল, মেয়াদোত্তীর্ণ বা আগেই ব্যবহার করা হয়েছে। অ্যাডমিনের কাছে নতুন কোড চান।';

  @override
  String get joinAlreadyMember => 'আপনি আগে থেকেই এই হোস্টেলের সদস্য।';

  @override
  String get joinDeactivated =>
      'এই হোস্টেলে আপনার সদস্যপদ নিষ্ক্রিয় করা হয়েছে। আবার সক্রিয় করতে অ্যাডমিনকে বলুন।';

  @override
  String get joinUnavailable => 'সার্ভারে এখনো যোগদান কোড চালু হয়নি।';

  @override
  String get joinAHostel => 'হোস্টেলে যোগ দিন';

  @override
  String get joinIntro =>
      'হোস্টেলের অ্যাডমিনের দেওয়া যোগদান কোডটি লিখুন। ড্যাশ বা স্পেস থাকলেও সমস্যা নেই।';

  @override
  String get joiningCode => 'যোগদান কোড';

  @override
  String get enterFullCode => 'পুরো কোডটি লিখুন';

  @override
  String get joinHostel => 'যোগ দিন';

  @override
  String hostelCreated(String hostel) {
    return '$hostel খোলা হয়েছে। আপনি এর অ্যাডমিন।';
  }

  @override
  String get createHostelIntro =>
      'আপনি এর প্রথম অ্যাডমিন হবেন এবং যোগদান কোড দিয়ে সদস্যদের আমন্ত্রণ জানাতে পারবেন।';

  @override
  String get hostelName => 'হোস্টেলের নাম';

  @override
  String get enterHostelName => 'হোস্টেলের নাম লিখুন';

  @override
  String get addressOptional => 'ঠিকানা (ঐচ্ছিক)';

  @override
  String get phoneOptional => 'ফোন (ঐচ্ছিক)';

  @override
  String get createHostel => 'হোস্টেল খুলুন';

  @override
  String get addExpense => 'খরচ যোগ করুন';

  @override
  String get recordPayment => 'জমা যোগ করুন';

  @override
  String get yourMeals => 'আপনার মিল';

  @override
  String get request => 'যোগ করুন';

  @override
  String get hostelThisMonth => 'এই মাসে হোস্টেলের হিসাব';

  @override
  String hostelInMonth(String month) {
    return 'হোস্টেলের হিসাব · $month';
  }

  @override
  String get recentActivity => 'সাম্প্রতিক লেনদেন';

  @override
  String get seeAll => 'সব দেখুন';

  @override
  String noBillFor(String month) {
    return '$month মাসের কোনো বিল নেই';
  }

  @override
  String get nothingRecordedMonth => 'এই মাসে এখনো কিছু যোগ করা হয়নি।';

  @override
  String noBillForYou(String month) {
    return '$month মাসে আপনার কোনো বিল নেই';
  }

  @override
  String get noMealsOrPaymentsMonth => 'এই মাসে আপনার কোনো মিল বা জমা নেই।';

  @override
  String dueSoFarIn(String month) {
    return '$month মাসে এ পর্যন্ত বকেয়া';
  }

  @override
  String dueFor(String month) {
    return '$month মাসের বকেয়া';
  }

  @override
  String paidAdvanceFor(String month) {
    return '$month মাসের জন্য অগ্রিম দেওয়া আছে';
  }

  @override
  String advanceFor(String month) {
    return '$month মাসের অগ্রিম';
  }

  @override
  String settledFor(String month) {
    return '$month মাসের হিসাব মিটে গেছে';
  }

  @override
  String mealsRateNotSet(String meals) {
    return '$meals মিল, রেট এখনো ঠিক হয়নি';
  }

  @override
  String get sharedCosts => 'ভাগের খরচ';

  @override
  String splitWays(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString জনে ভাগ';
  }

  @override
  String get youPaid => 'আপনার জমা';

  @override
  String get loadingBalance => 'ব্যালেন্স লোড হচ্ছে';

  @override
  String get noMealsTodayTomorrow =>
      'আজ বা আগামীকালের জন্য কোনো মিল বুক করা নেই।';

  @override
  String fixedPlus(String fixed, String extra) {
    return '$fixed নির্ধারিত + $extra';
  }

  @override
  String get fixedOnly => 'নির্ধারিত';

  @override
  String pendingQty(String qty) {
    return '$qty অপেক্ষমাণ';
  }

  @override
  String get noFiguresMonth => 'এই মাসে এখনো কোনো হিসাব নেই।';

  @override
  String get expenses => 'খরচ';

  @override
  String foodAndOther(String food, String other) {
    return 'খাবার $food, অন্যান্য $other';
  }

  @override
  String get meals => 'মিল';

  @override
  String get mealRate => 'মিল রেট';

  @override
  String get setOnceMealsRecorded => 'মিল যোগ হলে ঠিক হবে';

  @override
  String get foodExpensesPerMeal => 'খাবার খরচ ÷ মিল';

  @override
  String get depositsReceived => 'মোট জমা';

  @override
  String addedBy(String name) {
    return '$name যোগ করেছেন';
  }

  @override
  String get yourPayment => 'আপনার জমা';

  @override
  String receivedBy(String name) {
    return '$name গ্রহণ করেছেন';
  }

  @override
  String noActivityIn(String month) {
    return '$month মাসে কোনো খরচ বা জমা নেই।';
  }

  @override
  String get hostel => 'হোস্টেল';

  @override
  String get notMemberTitle => 'আপনি এই হোস্টেলের সদস্য নন';

  @override
  String get notMemberMessage =>
      'হয়তো আপনি হোস্টেল ছেড়ে দিয়েছেন, অথবা কোনো অ্যাডমিন আপনার সদস্যপদ নিষ্ক্রিয় করেছেন।';

  @override
  String get continueLabel => 'চালিয়ে যান';

  @override
  String get actions => 'আরও অপশন';

  @override
  String get changeQuantity => 'সংখ্যা বদলান';

  @override
  String get cancelMeal => 'মিল বাতিল করুন';

  @override
  String get cancelMealQ => 'মিল বাতিল করবেন?';

  @override
  String mealOnDate(String meal, String date) {
    return '$meal, $date';
  }

  @override
  String mealOnDateFor(String meal, String date, String name) {
    return '$meal, $date, $name-এর জন্য';
  }

  @override
  String get mealCancelled => 'মিল বাতিল করা হয়েছে।';

  @override
  String get quantityUpdated => 'সংখ্যা বদলানো হয়েছে।';

  @override
  String get approve => 'অনুমোদন করুন';

  @override
  String get reject => 'নাকচ করুন';

  @override
  String get approveMealQ => 'এই মিল অনুমোদন করবেন?';

  @override
  String get rejectMealQ => 'এই মিল নাকচ করবেন?';

  @override
  String get mealApproved => 'মিল অনুমোদন করা হয়েছে।';

  @override
  String get mealRejected => 'মিল নাকচ করা হয়েছে।';

  @override
  String get approvals => 'অনুমোদন';

  @override
  String get allCaughtUp => 'সব কাজ শেষ';

  @override
  String get noMealsWaiting => 'অনুমোদনের অপেক্ষায় কোনো মিল নেই।';

  @override
  String get mealSentForApproval =>
      'অনুরোধ পাঠানো হয়েছে। অ্যাডমিন অনুমোদন করলে মিলটি হিসাবে আসবে।';

  @override
  String get askForMeal => 'মিলের অনুরোধ করুন';

  @override
  String get submitMealRequest => 'অনুরোধ পাঠান';

  @override
  String get tapToRequest => 'নতুন মিলের জন্য \"মিলের অনুরোধ করুন\" চাপুন।';

  @override
  String get addDeposit => 'জমা যোগ করুন';

  @override
  String get totalDeposits => 'মোট জমা';

  @override
  String get yourCost => 'আপনার খরচ';

  @override
  String get cashBalance => 'জমা − খরচ';

  @override
  String get costBreakdown => 'খরচের হিসাব';

  @override
  String get mealNotifications => 'মিলের নোটিফিকেশন';

  @override
  String get noMealNotifications => 'সম্প্রতি কোনো মিল অনুমোদন হয়নি।';

  @override
  String newMealRequest(String name) {
    return '$name মিলের অনুরোধ করেছেন';
  }

  @override
  String get requestApproved => 'আপনার মিল অনুমোদিত হয়েছে';

  @override
  String mealsApproved(String count) {
    return 'আপনার $countটি মিল অনুমোদিত হয়েছে';
  }

  @override
  String get reviewRequests => 'অনুরোধগুলো দেখুন';

  @override
  String get requestMeal => 'মিল যোগ করুন';

  @override
  String get myRequests => 'আমার মিল';

  @override
  String get dailyMeals => 'দৈনিক মিল';

  @override
  String get noMealRequestsMonth => 'এই মাসে কোনো মিল যোগ করা হয়নি';

  @override
  String get tapRequestMeal => 'নতুন মিল যোগ করতে \"মিল যোগ করুন\" চাপুন।';

  @override
  String requestsWaiting(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countStringটি মিল অনুমোদনের অপেক্ষায়';
  }

  @override
  String get noMealsBookedMonth => 'এই মাসে কোনো মিল বুক করা নেই';

  @override
  String get approvedAndFixedAppear =>
      'অনুমোদিত মিল আর নির্ধারিত মিল এখানে দেখা যাবে।';

  @override
  String get totalMealsEveryone => 'মোট মিল (সবার)';

  @override
  String get myTotalMeals => 'আমার মোট মিল';

  @override
  String fixedCommaRequested(String fixed, String requested) {
    return '$fixed নির্ধারিত, $requested যোগ করা';
  }

  @override
  String fixedPlusRequested(String fixed, String requested) {
    return '$fixed নির্ধারিত + $requested যোগ করা';
  }

  @override
  String get fixedCap => 'নির্ধারিত';

  @override
  String get mealBooked => 'মিল যোগ হয়েছে।';

  @override
  String get alreadyBooked => 'ঐ দিনের জন্য এই মিলটি আগেই যোগ করা আছে।';

  @override
  String get noMealTypes => 'কোনো মিলের ধরন নেই। অ্যাডমিনকে সেট আপ করতে বলুন।';

  @override
  String get meal => 'মিল';

  @override
  String get chooseMeal => 'মিল বেছে নিন';

  @override
  String get date => 'তারিখ';

  @override
  String get sendRequest => 'মিল যোগ করুন';

  @override
  String get sendAndAddAnother => 'সেভ করে আরেকটি যোগ করুন';

  @override
  String get forMember => 'সদস্য';

  @override
  String get loadingMembers => 'সদস্যদের তালিকা লোড হচ্ছে…';

  @override
  String nameMe(String name) {
    return '$name (আমি)';
  }

  @override
  String get expense => 'খরচ';

  @override
  String get payment => 'জমা';

  @override
  String get expenseUpdated => 'খরচ আপডেট হয়েছে।';

  @override
  String get expenseAdded => 'খরচ যোগ হয়েছে।';

  @override
  String get deleteExpenseQ => 'খরচটি মুছবেন?';

  @override
  String deleteExpenseMessage(String category, String amount, String date) {
    return '$category, $amount, $date। এটি আর ফেরানো যাবে না।';
  }

  @override
  String get delete => 'মুছুন';

  @override
  String get expenseDeleted => 'খরচ মুছে ফেলা হয়েছে।';

  @override
  String get editExpense => 'খরচ সম্পাদনা';

  @override
  String get category => 'খাত';

  @override
  String get inactive => 'নিষ্ক্রিয়';

  @override
  String get chooseCategory => 'খাত বেছে নিন';

  @override
  String get noteOptional => 'নোট (ঐচ্ছিক)';

  @override
  String get expenseNoteHint => 'কী কেনা হলো, কোথা থেকে';

  @override
  String get saveChanges => 'পরিবর্তন সংরক্ষণ করুন';

  @override
  String get deleteExpense => 'খরচ মুছুন';

  @override
  String get payments => 'জমা';

  @override
  String get myPayments => 'আমার জমা';

  @override
  String entries(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countStringটি এন্ট্রি';
  }

  @override
  String get all => 'সব';

  @override
  String get noExpensesMonth => 'এই মাসে কোনো খরচ নেই';

  @override
  String get tapAddExpense => 'খরচ লিখতে \"খরচ যোগ করুন\" চাপুন।';

  @override
  String get totalExpenses => 'মোট খরচ';

  @override
  String categoryTotal(String category) {
    return 'মোট $category খরচ';
  }

  @override
  String get noPaymentsMonth => 'এই মাসে কোনো জমা নেই';

  @override
  String get tapRecordPayment => 'কোনো সদস্য টাকা দিলে \"জমা যোগ করুন\" চাপুন।';

  @override
  String paidBy(String name) {
    return '$name-এর জমা';
  }

  @override
  String get totalReceived => 'মোট গ্রহণ';

  @override
  String get totalPaid => 'মোট পরিশোধ';

  @override
  String get paymentUpdated => 'জমা আপডেট হয়েছে।';

  @override
  String get paymentRecorded => 'জমা যোগ হয়েছে।';

  @override
  String get deletePaymentQ => 'জমাটি মুছবেন?';

  @override
  String deletePaymentMessage(String name, String amount, String date) {
    return '$name, $amount, $date। এটি আর ফেরানো যাবে না।';
  }

  @override
  String get paymentDeleted => 'জমা মুছে ফেলা হয়েছে।';

  @override
  String get editPayment => 'জমা সম্পাদনা';

  @override
  String get member => 'সদস্য';

  @override
  String get payerCantChange => 'কে দিয়েছেন তা বদলানো যাবে না';

  @override
  String nameFormer(String name) {
    return '$name (সাবেক)';
  }

  @override
  String get chooseWhoPaid => 'কে দিয়েছেন বেছে নিন';

  @override
  String get paymentNoteHint => 'যেমন বিকাশ, ক্যাশ';

  @override
  String get deletePayment => 'জমা মুছুন';

  @override
  String get monthlyBill => 'মাসিক বিল';

  @override
  String get myBill => 'আমার বিল';

  @override
  String get noBillThisMonth => 'এই মাসের কোনো বিল নেই';

  @override
  String get howRateIsSet => 'মিল রেট যেভাবে ঠিক হয়';

  @override
  String get members => 'সদস্য';

  @override
  String youStillOweFor(String month) {
    return '$month মাসে আপনার এখনো বকেয়া';
  }

  @override
  String youPaidAheadFor(String month) {
    return '$month মাসের জন্য আপনি অগ্রিম দিয়েছেন';
  }

  @override
  String nothingDueFor(String month) {
    return '$month মাসে কোনো বকেয়া নেই';
  }

  @override
  String get due => 'বকেয়া';

  @override
  String get advance => 'অগ্রিম';

  @override
  String get settled => 'পরিশোধিত';

  @override
  String dueAmount(String amount) {
    return 'বকেয়া $amount';
  }

  @override
  String advanceAmount(String amount) {
    return 'অগ্রিম $amount';
  }

  @override
  String get myMeals => 'আমার মিল';

  @override
  String get foodCost => 'খাবার খরচ';

  @override
  String get sharedNonFoodCost => 'অন্যান্য খরচের ভাগ';

  @override
  String get notShared => 'ভাগে নেই';

  @override
  String get payable => 'মোট দেয়';

  @override
  String get paid => 'জমা';

  @override
  String get foodExpenses => 'খাবার খরচ';

  @override
  String get totalMeals => 'মোট মিল';

  @override
  String get noMealsYetDash => '— (এখনো কোনো মিল নেই)';

  @override
  String get nonFoodExpenses => 'অন্যান্য খরচ';

  @override
  String get sharedBetween => 'ভাগ হবে';

  @override
  String countMembers(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString জন সদস্য';
  }

  @override
  String get nonFoodShareEach => 'জনপ্রতি অন্যান্য খরচ';

  @override
  String stillToCollectFrom(String amount, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString জন সদস্যের কাছে $amount পাওনা';
  }

  @override
  String mealsPayable(String meals, String amount) {
    return '$meals মিল, দেয় $amount';
  }

  @override
  String get nonFoodShare => 'অন্যান্য খরচের ভাগ';

  @override
  String get howBillCalculated => 'এই বিল যেভাবে হিসাব হয়';

  @override
  String get billExplanation =>
      'মিল রেট = খাবার খরচ ÷ মোট মিল। আপনার খাবার খরচ = আপনার মিল × মিল রেট। অন্যান্য খরচ ভাগীদার সদস্যদের মধ্যে সমানভাবে ভাগ হয়।';

  @override
  String foodCategories(String list) {
    return 'খাবারের খাত: $list';
  }

  @override
  String get expensesByCategory => 'খাত অনুযায়ী খরচ';

  @override
  String get noExpensesThisMonth => 'এই মাসে কোনো খরচ নেই।';

  @override
  String get total => 'মোট';

  @override
  String get mealsByMember => 'সদস্য অনুযায়ী মিল';

  @override
  String get noMealsThisMonth => 'এই মাসে কোনো মিল নেই।';

  @override
  String get paymentsByMember => 'সদস্য অনুযায়ী জমা';

  @override
  String get noPaymentsThisMonth => 'এই মাসে কোনো জমা নেই।';

  @override
  String get showFormerMembers => 'সাবেক সদস্যদেরও দেখান';

  @override
  String get noMembers => 'কোনো সদস্য নেই';

  @override
  String get stillToCollectThisMonth => 'এই মাসে এখনো পাওনা';

  @override
  String fromMembers(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString জন সদস্যের কাছে';
  }

  @override
  String mealsCount(String meals) {
    return '$meals মিল';
  }

  @override
  String fixedPerDay(String qty) {
    return 'দৈনিক $qty নির্ধারিত';
  }

  @override
  String get admin => 'অ্যাডমিন';

  @override
  String get former => 'সাবেক';

  @override
  String get changeOwnAccessQ => 'নিজের অ্যাক্সেস বদলাবেন?';

  @override
  String get changeOwnAccessMessage =>
      'আপনি নিজের ভূমিকা বা অবস্থা বদলাচ্ছেন। এতে এই হোস্টেলে আপনার অ্যাডমিন অ্যাক্সেস চলে যেতে পারে।';

  @override
  String nameUpdated(String name) {
    return '$name-এর তথ্য আপডেট হয়েছে।';
  }

  @override
  String joinedOn(String date) {
    return 'যোগ দিয়েছেন $date';
  }

  @override
  String get role => 'ভূমিকা';

  @override
  String get activeMember => 'সক্রিয় সদস্য';

  @override
  String get canUseHostel => 'হোস্টেল ব্যবহার করতে পারেন';

  @override
  String get formerCanOnlySee =>
      'সাবেক সদস্য: শুধু নিজের পুরোনো হিসাব দেখতে পারেন';

  @override
  String get fixedMeal => 'নির্ধারিত মিল';

  @override
  String get fixedMealType => 'নির্ধারিত মিলের ধরন';

  @override
  String get noneOff => 'নেই (বন্ধ)';

  @override
  String get perDay => 'প্রতিদিন';

  @override
  String get logOutQ => 'লগ আউট করবেন?';

  @override
  String get logOutMessage => 'আবার লগ ইন করতে হবে।';

  @override
  String leaveHostelQ(String hostel) {
    return '$hostel ছেড়ে দেবেন?';
  }

  @override
  String get leaveMessage =>
      'আপনি সাবেক সদস্য হয়ে যাবেন। নিজের পুরোনো বিল আর জমা দেখতে পারবেন, কিন্তু ফিরে আসতে নতুন যোগদান কোড লাগবে।';

  @override
  String get leave => 'ছেড়ে দিন';

  @override
  String youLeft(String hostel) {
    return 'আপনি $hostel ছেড়ে দিয়েছেন।';
  }

  @override
  String roleOf(String role, String hostel) {
    return '$hostel-এর $role';
  }

  @override
  String get membersSubtitle => 'ব্যালেন্স, ভূমিকা, অবস্থা আর নির্ধারিত মিল';

  @override
  String get joiningCodes => 'যোগদান কোড';

  @override
  String get inviteNewMembers => 'নতুন সদস্যদের আমন্ত্রণ জানান';

  @override
  String get generateFixedMeals => 'নির্ধারিত মিল তৈরি করুন';

  @override
  String get generateFixedMealsSubtitle =>
      'একদিনের জন্য সবার নির্ধারিত মিল বুক করুন';

  @override
  String get hostelSettings => 'হোস্টেল সেটিংস';

  @override
  String get hostelSettingsSubtitle => 'নাম, ঠিকানা, নির্ধারিত মিল';

  @override
  String get account => 'অ্যাকাউন্ট';

  @override
  String get profile => 'প্রোফাইল';

  @override
  String get changePassword => 'পাসওয়ার্ড বদলান';

  @override
  String leaveHostel(String hostel) {
    return '$hostel ছেড়ে দিন';
  }

  @override
  String get language => 'ভাষা';

  @override
  String get languageSystem => 'ফোনের ভাষা';

  @override
  String languageSystemCaption(String language) {
    return 'এখন $language';
  }

  @override
  String get profileUpdated => 'প্রোফাইল আপডেট হয়েছে।';

  @override
  String get phoneInUse =>
      'এই ফোন নম্বর অন্য একটি অ্যাকাউন্টে ব্যবহার করা হচ্ছে।';

  @override
  String get emailCantChange => 'এখান থেকে ইমেইল বদলানো যায় না';

  @override
  String get phoneLoginHelper => 'ফোন নম্বর দিয়েও লগ ইন করতে পারবেন';

  @override
  String get passwordChanged => 'পাসওয়ার্ড বদলানো হয়েছে।';

  @override
  String get showPasswords => 'পাসওয়ার্ড দেখান';

  @override
  String get hidePasswords => 'পাসওয়ার্ড লুকান';

  @override
  String get currentPassword => 'বর্তমান পাসওয়ার্ড';

  @override
  String get enterCurrentPassword => 'বর্তমান পাসওয়ার্ড লিখুন';

  @override
  String get newPassword => 'নতুন পাসওয়ার্ড';

  @override
  String get chooseDifferentPassword => 'অন্য একটি পাসওয়ার্ড দিন';

  @override
  String get confirmNewPassword => 'নতুন পাসওয়ার্ড আবার লিখুন';

  @override
  String get revokeCodeQ => 'কোডটি বাতিল করবেন?';

  @override
  String revokeCodeMessage(String code) {
    return '$code দিয়ে আর কেউ যোগ দিতে পারবে না।';
  }

  @override
  String get thisCode => 'এই কোড';

  @override
  String get revoke => 'বাতিল করুন';

  @override
  String get codeRevokedSnack => 'কোড বাতিল করা হয়েছে।';

  @override
  String get newCode => 'নতুন কোড';

  @override
  String get noJoiningCodes => 'এখনো কোনো যোগদান কোড নেই';

  @override
  String get noJoiningCodesMessage =>
      'একটি কোড তৈরি করে নতুন সদস্যকে দিন, যাতে তিনি যোগ দিতে পারেন।';

  @override
  String get codeGroupActive => 'সক্রিয়';

  @override
  String get codeGroupPast => 'ব্যবহৃত, মেয়াদোত্তীর্ণ বা বাতিল';

  @override
  String codeNumber(int id) {
    final intl.NumberFormat idNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String idString = idNumberFormat.format(id);

    return 'কোড #$idString';
  }

  @override
  String codeUsageExpires(int used, int max, String time) {
    final intl.NumberFormat usedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String usedString = usedNumberFormat.format(used);
    final intl.NumberFormat maxNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String maxString = maxNumberFormat.format(max);

    return '$maxString বারের মধ্যে $usedString বার ব্যবহৃত, মেয়াদ শেষ হবে $time';
  }

  @override
  String codeUsageExpired(int used, int max, String time) {
    final intl.NumberFormat usedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String usedString = usedNumberFormat.format(used);
    final intl.NumberFormat maxNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String maxString = maxNumberFormat.format(max);

    return '$maxString বারের মধ্যে $usedString বার ব্যবহৃত, মেয়াদ শেষ হয়েছে $time';
  }

  @override
  String get newJoiningCode => 'নতুন যোগদান কোড';

  @override
  String codeCanBeUsed(int count, String time) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$time পর্যন্ত $countString বার ব্যবহার করা যাবে।';
  }

  @override
  String get codeShownOnce =>
      'এই কোড শুধু একবারই দেখানো হবে। এখনই কপি করে নতুন সদস্যকে পাঠান।';

  @override
  String get codeCopied => 'কোড কপি হয়েছে।';

  @override
  String get copy => 'কপি';

  @override
  String get done => 'ঠিক আছে';

  @override
  String daysCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString দিন';
  }

  @override
  String get labelOptional => 'লেবেল (ঐচ্ছিক)';

  @override
  String get labelHint => 'যেমন রুম ২০৪';

  @override
  String get numberOfUses => 'কতবার ব্যবহার করা যাবে';

  @override
  String get fewerUses => 'কম';

  @override
  String get moreUses => 'বেশি';

  @override
  String get validFor => 'মেয়াদ';

  @override
  String get create => 'তৈরি করুন';

  @override
  String get generateFixedMealsQ => 'নির্ধারিত মিল তৈরি করবেন?';

  @override
  String generateFixedMealsMessage(String date) {
    return '$date তারিখের জন্য সবার নির্ধারিত মিল বুক হবে। একই দিনের জন্য আবার চালালেও সমস্যা নেই, দুইবার বুক হবে না।';
  }

  @override
  String get generate => 'তৈরি করুন';

  @override
  String get fixedMealsOff =>
      'এই হোস্টেলে নির্ধারিত মিল বন্ধ আছে। আগে হোস্টেল সেটিংসে চালু করুন।';

  @override
  String get fixedMeals => 'নির্ধারিত মিল';

  @override
  String get fixedMealsIntro =>
      'এখান থেকে তৈরি করলেই কেবল নির্ধারিত মিল বুক হয়। প্রত্যেক সদস্যের নির্ধারিত মিলের ধরন আর সংখ্যা সদস্য পাতায় ঠিক করা হয়।';

  @override
  String get day => 'দিন';

  @override
  String fixedRowsFor(int count, String date) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$date তারিখে $countStringটি নির্ধারিত মিল';
  }

  @override
  String get noMealsBookedDay => 'এই দিনের জন্য কোনো মিল বুক হয়নি।';

  @override
  String fixedRowCaption(String meal, String fixed, String requested) {
    return '$meal: নির্ধারিত $fixed + যোগ করা $requested';
  }

  @override
  String get hostelUpdated => 'হোস্টেলের তথ্য আপডেট হয়েছে।';

  @override
  String get address => 'ঠিকানা';

  @override
  String get phone => 'ফোন';

  @override
  String get useFixedMeals => 'নির্ধারিত মিল চালু রাখুন';

  @override
  String get useFixedMealsSubtitle =>
      'অ্যাডমিন তৈরি করলে সদস্যদের জন্য নির্দিষ্ট সংখ্যক মিল বুক হবে';

  @override
  String get fixedMealsPerDay => 'দৈনিক নির্ধারিত মিল';

  @override
  String get verifyEmailTitle => 'ইমেইল যাচাই করুন';

  @override
  String verifyEmailMessage(String email) {
    return '$email ঠিকানায় ৬ সংখ্যার একটি কোড পাঠানো হয়েছে। নিচে কোডটি লিখুন।';
  }

  @override
  String get verificationCode => 'যাচাই কোড';

  @override
  String get verify => 'যাচাই করুন';

  @override
  String get resendCode => 'আবার কোড পাঠান';

  @override
  String resendCodeIn(int seconds) {
    return '$seconds সেকেন্ড পর আবার পাঠানো যাবে';
  }

  @override
  String get codeSent => 'নতুন কোড পাঠানো হয়েছে।';

  @override
  String get wrongEmailSignOut => 'ভুল ইমেইল? সাইন আউট করুন';

  @override
  String resendCodeAfter(String time) {
    return '$time পর আবার পাঠানো যাবে';
  }

  @override
  String get errEmailNotVerified => 'আগে আপনার ইমেইল যাচাই করুন।';

  @override
  String get errVerificationCodeInvalid => 'কোডটি সঠিক নয়।';

  @override
  String get errVerificationCodeExpired =>
      'কোডটির মেয়াদ শেষ। নতুন কোডের জন্য \"আবার কোড পাঠান\" চাপুন।';

  @override
  String get errVerificationResendTooSoon =>
      'নতুন কোড চাওয়ার আগে একটু অপেক্ষা করুন।';

  @override
  String get errVerificationDailyLimit =>
      'আজকের কোড পাঠানোর সীমা শেষ। পরে আবার চেষ্টা করুন।';

  @override
  String get errEmailAlreadyVerified => 'আপনার ইমেইল আগেই যাচাই করা হয়েছে।';

  @override
  String get errEmailSendFailed =>
      'ইমেইল পাঠানো যায়নি। এক মিনিট পরে আবার চেষ্টা করুন।';

  @override
  String get errEmailVerificationUnavailable =>
      'এই মুহূর্তে ইমেইল যাচাই করা যাচ্ছে না।';

  @override
  String get forgotPasswordLink => 'পাসওয়ার্ড ভুলে গেছেন?';

  @override
  String get forgotPasswordTitle => 'পাসওয়ার্ড রিসেট করুন';

  @override
  String get forgotPasswordIntro =>
      'আপনার অ্যাকাউন্টের ইমেইল দিন। আমরা ৬ অঙ্কের একটি কোড পাঠাব।';

  @override
  String get sendCode => 'কোড পাঠান';

  @override
  String resetCodeSentTo(String email) {
    return '$email দিয়ে কোনো অ্যাকাউন্ট থাকলে সেখানে একটি কোড পাঠানো হয়েছে।';
  }

  @override
  String get resetPasswordButton => 'নতুন পাসওয়ার্ড সেট করুন';

  @override
  String get errResetCodeInvalid => 'কোডটি ভুল অথবা মেয়াদ শেষ। নতুন কোড চান।';

  @override
  String get errPasswordResetUnavailable =>
      'এই মুহূর্তে পাসওয়ার্ড রিসেট করা যাচ্ছে না। হোস্টেল অ্যাডমিনের সাহায্য নিন।';

  @override
  String get enterValidEmail => 'সঠিক ইমেইল দিন';

  @override
  String get resetCode => 'রিসেট কোড';

  @override
  String get backToLogin => 'লগ ইনে ফিরে যান';

  @override
  String get enterResetCode => 'ইমেইলে পাওয়া কোডটি দিন';

  @override
  String get dailyMealEntry => 'দৈনিক মিল এন্ট্রি';

  @override
  String get enterMeals => 'মিল এন্ট্রি দিন';

  @override
  String get mealBreakfast => 'সকাল';

  @override
  String get mealLunch => 'দুপুর';

  @override
  String get mealDinner => 'রাত';

  @override
  String get searchMemberHint => 'নাম, আইডি বা ফোনের শেষ ৪ সংখ্যা';

  @override
  String filterAll(String count) {
    return 'সবাই $count';
  }

  @override
  String filterNotEntered(String count) {
    return 'এন্ট্রি হয়নি $count';
  }

  @override
  String filterPending(String count) {
    return 'অপেক্ষমাণ $count';
  }

  @override
  String filterChanged(String count) {
    return 'পরিবর্তিত $count';
  }

  @override
  String memberIdPhone(String id, String phone) {
    return 'আইডি $id · ••$phone';
  }

  @override
  String memberIdOnly(String id) {
    return 'আইডি $id';
  }

  @override
  String get waitingShort => 'অপেক্ষায়';

  @override
  String pendingMealTitle(String name, String meal) {
    return '$name · $meal';
  }

  @override
  String oneMealMore(String name, String meal) {
    return '$name, $meal: এক মিল বাড়ান';
  }

  @override
  String oneMealLess(String name, String meal) {
    return '$name, $meal: এক মিল কমান';
  }

  @override
  String get otherAdminLocked =>
      'অন্য অ্যাডমিনের ভূমিকা ও সক্রিয় অবস্থা এখান থেকে বদলানো যায় না।';

  @override
  String get slotNotEntered => 'এন্ট্রি হয়নি';

  @override
  String get slotChanged => 'পরিবর্তিত';

  @override
  String slotFixed(String qty) {
    return 'নির্ধারিত $qty';
  }

  @override
  String requestedMeals(String qty) {
    return '$qtyটি মিল চেয়েছেন';
  }

  @override
  String requestedAt(String time) {
    return '$time-এ পাঠিয়েছেন';
  }

  @override
  String typeTotal(String type, String qty) {
    return '$type: মোট $qty মিল';
  }

  @override
  String membersWithMeals(String count, String total) {
    return '$total জনের $count জনের মিল আছে';
  }

  @override
  String get addedMealsColumn => 'যোগ করা মিল';

  @override
  String get discard => 'বাতিল';

  @override
  String reviewChanges(String count) {
    return 'পরিবর্তন যাচাই করুন ($count)';
  }

  @override
  String get noChanges => 'কোনো পরিবর্তন নেই';

  @override
  String get reviewTitle => 'পরিবর্তনগুলো যাচাই করুন';

  @override
  String get reviewSubtitle =>
      'সেভ করার আগে সদস্যের নাম আর সংখ্যা মিলিয়ে নিন।';

  @override
  String changeCount(String count) {
    return '$countটি পরিবর্তন';
  }

  @override
  String plusFixed(String qty) {
    return '+ $qty নির্ধারিত';
  }

  @override
  String get editAgain => 'আবার এডিট';

  @override
  String get confirmAndSave => 'নিশ্চিত করে সেভ';

  @override
  String get saving => 'সেভ হচ্ছে…';

  @override
  String mealsSaved(String count) {
    return '$countটি মিল এন্ট্রি সেভ হয়েছে';
  }

  @override
  String mealsPartlySaved(String saved, String failed) {
    return '$savedটি সেভ হয়েছে, $failedটি হয়নি। লাল সারিগুলো দেখুন।';
  }

  @override
  String get changesDiscarded => 'অসংরক্ষিত পরিবর্তন বাতিল করা হয়েছে';

  @override
  String get saveBeforeDateChange =>
      'তারিখ বদলানোর আগে পরিবর্তন সেভ বা বাতিল করুন';

  @override
  String notTodayWarning(String date) {
    return 'আজকের তারিখ নয়: $date-এর হিসাব এডিট করছেন';
  }

  @override
  String get previousDay => 'আগের দিন';

  @override
  String get nextDay => 'পরের দিন';

  @override
  String get discardChangesTitle => 'অসংরক্ষিত পরিবর্তন বাতিল করবেন?';

  @override
  String discardChangesMessage(String count) {
    return '$countটি পরিবর্তন এখনো সেভ হয়নি।';
  }

  @override
  String get keepEditing => 'এডিট চালিয়ে যান';

  @override
  String mealApprovedFor(String name, String qty) {
    return '$name-এর $qtyটি মিল অনুমোদিত হয়েছে';
  }

  @override
  String mealRejectedFor(String name) {
    return '$name-এর অনুরোধ বাতিল হয়েছে';
  }

  @override
  String get noMembersMatch => 'এই খোঁজে কোনো সদস্য নেই';

  @override
  String get noActiveMembersYet => 'এখনো কোনো সক্রিয় সদস্য নেই';

  @override
  String decreaseMealFor(String name) {
    return '$name: এক মিল কমান';
  }

  @override
  String increaseMealFor(String name) {
    return '$name: এক মিল বাড়ান';
  }

  @override
  String mealQuantityFor(String name, String type) {
    return '$name, $type মিলের সংখ্যা';
  }

  @override
  String get mealsServed => 'যে বেলার খাবার দেওয়া হয়';

  @override
  String get mealsServedHelp =>
      'আপনার হোস্টেলে কোন কোন বেলার খাবার দেওয়া হয় বেছে নিন। পরে এটি বদলানো যাবে না।';

  @override
  String get chooseAtLeastOneMeal => 'অন্তত এক বেলার খাবার বেছে নিন';

  @override
  String get confirmMealsTitle => 'খাবারের বেলা পরে বদলানো যাবে না';

  @override
  String confirmMealsBody(String meals) {
    return 'আপনার হোস্টেলে দেওয়া হবে: $meals। চালিয়ে যাবেন?';
  }

  @override
  String get mealsCannotChange =>
      'হোস্টেল তৈরির সময় ঠিক করা হয়েছে। বদলানো যাবে না।';
}
