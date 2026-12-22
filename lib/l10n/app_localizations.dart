import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;
import 'package:hostel_meal/l10n/app_localizations_bn.dart';
import 'package:hostel_meal/l10n/app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Meal Khata'**
  String get appName;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabMeals.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get tabMeals;

  /// No description provided for @tabMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get tabMoney;

  /// No description provided for @tabReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get tabReports;

  /// No description provided for @hostelManagement.
  ///
  /// In en, this message translates to:
  /// **'Hostel management'**
  String get hostelManagement;

  /// No description provided for @switchHostel.
  ///
  /// In en, this message translates to:
  /// **'Switch hostel'**
  String get switchHostel;

  /// No description provided for @downloadReport.
  ///
  /// In en, this message translates to:
  /// **'Download monthly report (PDF)'**
  String get downloadReport;

  /// No description provided for @reportSaved.
  ///
  /// In en, this message translates to:
  /// **'Report saved'**
  String get reportSaved;

  /// No description provided for @reportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the report. Please try again.'**
  String get reportFailed;

  /// No description provided for @reportUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Refresh the report before downloading.'**
  String get reportUnavailable;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @noConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get noConnection;

  /// No description provided for @couldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load this'**
  String get couldNotLoad;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get genericError;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @working.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get working;

  /// No description provided for @otherDate.
  ///
  /// In en, this message translates to:
  /// **'Other date'**
  String get otherDate;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @less.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get less;

  /// No description provided for @moreStep.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreStep;

  /// No description provided for @moneyIn.
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get moneyIn;

  /// No description provided for @moneyOut.
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get moneyOut;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @showingMonth.
  ///
  /// In en, this message translates to:
  /// **'Showing {month}'**
  String showingMonth(String month);

  /// No description provided for @dayAndDate.
  ///
  /// In en, this message translates to:
  /// **'{day}, {date}'**
  String dayAndDate(String day, String date);

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get statusApproved;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @codeActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get codeActive;

  /// No description provided for @codeUsedUp.
  ///
  /// In en, this message translates to:
  /// **'Used up'**
  String get codeUsedUp;

  /// No description provided for @codeExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get codeExpired;

  /// No description provided for @codeRevoked.
  ///
  /// In en, this message translates to:
  /// **'Revoked'**
  String get codeRevoked;

  /// No description provided for @vEnterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount'**
  String get vEnterAmount;

  /// No description provided for @vTwoDecimals.
  ///
  /// In en, this message translates to:
  /// **'Use a number with at most 2 decimals'**
  String get vTwoDecimals;

  /// No description provided for @vAtLeastCent.
  ///
  /// In en, this message translates to:
  /// **'Must be at least 0.01'**
  String get vAtLeastCent;

  /// No description provided for @vAmountTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Amount is too large'**
  String get vAmountTooLarge;

  /// No description provided for @vEnterQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity'**
  String get vEnterQuantity;

  /// No description provided for @vQuantityMax.
  ///
  /// In en, this message translates to:
  /// **'At most 99.99'**
  String get vQuantityMax;

  /// No description provided for @vMaxChars.
  ///
  /// In en, this message translates to:
  /// **'At most {max} characters'**
  String vMaxChars(int max);

  /// No description provided for @errValidation.
  ///
  /// In en, this message translates to:
  /// **'Please check the form and try again.'**
  String get errValidation;

  /// No description provided for @errUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log in again.'**
  String get errUnauthorized;

  /// No description provided for @errForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do that.'**
  String get errForbidden;

  /// No description provided for @errNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found.'**
  String get errNotFound;

  /// No description provided for @errConflict.
  ///
  /// In en, this message translates to:
  /// **'That conflicts with the current data.'**
  String get errConflict;

  /// No description provided for @errRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again in a minute.'**
  String get errRateLimited;

  /// No description provided for @errUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The service is temporarily unavailable. Please try again later.'**
  String get errUnavailable;

  /// No description provided for @errServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on the server. Please try again.'**
  String get errServer;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check your connection and try again.'**
  String get errNetwork;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please log in again.'**
  String get sessionExpired;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @loginIntro.
  ///
  /// In en, this message translates to:
  /// **'Use the email or phone number on your account.'**
  String get loginIntro;

  /// No description provided for @emailOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Email or phone'**
  String get emailOrPhone;

  /// No description provided for @enterEmailOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter your email or phone'**
  String get enterEmailOrPhone;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterPassword;

  /// No description provided for @noAccountRegister.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Register'**
  String get noAccountRegister;

  /// No description provided for @noAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccountPrompt;

  /// No description provided for @registerLink.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerLink;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @registerIntro.
  ///
  /// In en, this message translates to:
  /// **'You can join or create your hostel after registering.'**
  String get registerIntro;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @enterYourName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterYourName;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @enterYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get enterYourEmail;

  /// No description provided for @atLeast8.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get atLeast8;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDontMatch;

  /// No description provided for @haveAccountLogIn.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Log in'**
  String get haveAccountLogIn;

  /// No description provided for @cantReachServer.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server'**
  String get cantReachServer;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @joinYourHostel.
  ///
  /// In en, this message translates to:
  /// **'Join your hostel'**
  String get joinYourHostel;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String signedInAs(String name);

  /// No description provided for @noHostelMessage.
  ///
  /// In en, this message translates to:
  /// **'You are not in a hostel yet. Ask your hostel admin for a joining code, or create the hostel and invite the others.'**
  String get noHostelMessage;

  /// No description provided for @joinWithCode.
  ///
  /// In en, this message translates to:
  /// **'Join with a code'**
  String get joinWithCode;

  /// No description provided for @createAHostel.
  ///
  /// In en, this message translates to:
  /// **'Create a hostel'**
  String get createAHostel;

  /// No description provided for @youJoined.
  ///
  /// In en, this message translates to:
  /// **'You joined {hostel}.'**
  String youJoined(String hostel);

  /// No description provided for @joinInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'That code is invalid, expired or already used. Ask your admin for a new one.'**
  String get joinInvalidCode;

  /// No description provided for @joinAlreadyMember.
  ///
  /// In en, this message translates to:
  /// **'You are already a member of this hostel.'**
  String get joinAlreadyMember;

  /// No description provided for @joinDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Your membership in this hostel was deactivated. Ask an admin to reactivate you.'**
  String get joinDeactivated;

  /// No description provided for @joinUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Joining codes are not available on the server yet.'**
  String get joinUnavailable;

  /// No description provided for @joinAHostel.
  ///
  /// In en, this message translates to:
  /// **'Join a hostel'**
  String get joinAHostel;

  /// No description provided for @joinIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter the joining code your hostel admin gave you. Dashes and spaces don\'t matter.'**
  String get joinIntro;

  /// No description provided for @joiningCode.
  ///
  /// In en, this message translates to:
  /// **'Joining code'**
  String get joiningCode;

  /// No description provided for @enterFullCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the full code'**
  String get enterFullCode;

  /// No description provided for @joinHostel.
  ///
  /// In en, this message translates to:
  /// **'Join hostel'**
  String get joinHostel;

  /// No description provided for @hostelCreated.
  ///
  /// In en, this message translates to:
  /// **'{hostel} created. You are its admin.'**
  String hostelCreated(String hostel);

  /// No description provided for @createHostelIntro.
  ///
  /// In en, this message translates to:
  /// **'You will become its first admin and can invite members with joining codes.'**
  String get createHostelIntro;

  /// No description provided for @hostelName.
  ///
  /// In en, this message translates to:
  /// **'Hostel name'**
  String get hostelName;

  /// No description provided for @enterHostelName.
  ///
  /// In en, this message translates to:
  /// **'Enter the hostel name'**
  String get enterHostelName;

  /// No description provided for @addressOptional.
  ///
  /// In en, this message translates to:
  /// **'Address (optional)'**
  String get addressOptional;

  /// No description provided for @phoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get phoneOptional;

  /// No description provided for @createHostel.
  ///
  /// In en, this message translates to:
  /// **'Create hostel'**
  String get createHostel;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get addExpense;

  /// No description provided for @recordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get recordPayment;

  /// No description provided for @yourMeals.
  ///
  /// In en, this message translates to:
  /// **'Your meals'**
  String get yourMeals;

  /// No description provided for @request.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get request;

  /// No description provided for @hostelThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Hostel this month'**
  String get hostelThisMonth;

  /// No description provided for @hostelInMonth.
  ///
  /// In en, this message translates to:
  /// **'Hostel totals · {month}'**
  String hostelInMonth(String month);

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get recentActivity;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @noBillFor.
  ///
  /// In en, this message translates to:
  /// **'No bill for {month}'**
  String noBillFor(String month);

  /// No description provided for @nothingRecordedMonth.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been recorded for this month.'**
  String get nothingRecordedMonth;

  /// No description provided for @noBillForYou.
  ///
  /// In en, this message translates to:
  /// **'No bill for you in {month}'**
  String noBillForYou(String month);

  /// No description provided for @noMealsOrPaymentsMonth.
  ///
  /// In en, this message translates to:
  /// **'You have no meals or payments recorded this month.'**
  String get noMealsOrPaymentsMonth;

  /// No description provided for @dueSoFarIn.
  ///
  /// In en, this message translates to:
  /// **'Due so far in {month}'**
  String dueSoFarIn(String month);

  /// No description provided for @dueFor.
  ///
  /// In en, this message translates to:
  /// **'Due for {month}'**
  String dueFor(String month);

  /// No description provided for @paidAdvanceFor.
  ///
  /// In en, this message translates to:
  /// **'Paid in advance for {month}'**
  String paidAdvanceFor(String month);

  /// No description provided for @advanceFor.
  ///
  /// In en, this message translates to:
  /// **'Advance for {month}'**
  String advanceFor(String month);

  /// No description provided for @settledFor.
  ///
  /// In en, this message translates to:
  /// **'Settled for {month}'**
  String settledFor(String month);

  /// No description provided for @mealsRateNotSet.
  ///
  /// In en, this message translates to:
  /// **'{meals} meals, rate not set yet'**
  String mealsRateNotSet(String meals);

  /// No description provided for @sharedCosts.
  ///
  /// In en, this message translates to:
  /// **'Shared costs'**
  String get sharedCosts;

  /// No description provided for @splitWays.
  ///
  /// In en, this message translates to:
  /// **'Split {count} ways'**
  String splitWays(int count);

  /// No description provided for @youPaid.
  ///
  /// In en, this message translates to:
  /// **'You paid'**
  String get youPaid;

  /// No description provided for @loadingBalance.
  ///
  /// In en, this message translates to:
  /// **'Loading balance'**
  String get loadingBalance;

  /// No description provided for @noMealsTodayTomorrow.
  ///
  /// In en, this message translates to:
  /// **'No meals booked for today or tomorrow.'**
  String get noMealsTodayTomorrow;

  /// No description provided for @fixedPlus.
  ///
  /// In en, this message translates to:
  /// **'{fixed} fixed + {extra}'**
  String fixedPlus(String fixed, String extra);

  /// No description provided for @fixedOnly.
  ///
  /// In en, this message translates to:
  /// **'fixed'**
  String get fixedOnly;

  /// No description provided for @pendingQty.
  ///
  /// In en, this message translates to:
  /// **'{qty} pending'**
  String pendingQty(String qty);

  /// No description provided for @noFiguresMonth.
  ///
  /// In en, this message translates to:
  /// **'No figures for this month yet.'**
  String get noFiguresMonth;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @foodAndOther.
  ///
  /// In en, this message translates to:
  /// **'Food {food}, other {other}'**
  String foodAndOther(String food, String other);

  /// No description provided for @meals.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get meals;

  /// No description provided for @mealRate.
  ///
  /// In en, this message translates to:
  /// **'Meal rate'**
  String get mealRate;

  /// No description provided for @setOnceMealsRecorded.
  ///
  /// In en, this message translates to:
  /// **'Set once meals are recorded'**
  String get setOnceMealsRecorded;

  /// No description provided for @foodExpensesPerMeal.
  ///
  /// In en, this message translates to:
  /// **'Food expenses ÷ meals'**
  String get foodExpensesPerMeal;

  /// No description provided for @depositsReceived.
  ///
  /// In en, this message translates to:
  /// **'Deposits received'**
  String get depositsReceived;

  /// No description provided for @addedBy.
  ///
  /// In en, this message translates to:
  /// **'Added by {name}'**
  String addedBy(String name);

  /// No description provided for @yourPayment.
  ///
  /// In en, this message translates to:
  /// **'Your payment'**
  String get yourPayment;

  /// No description provided for @receivedBy.
  ///
  /// In en, this message translates to:
  /// **'Received by {name}'**
  String receivedBy(String name);

  /// No description provided for @noActivityIn.
  ///
  /// In en, this message translates to:
  /// **'No expenses or payments in {month}.'**
  String noActivityIn(String month);

  /// No description provided for @hostel.
  ///
  /// In en, this message translates to:
  /// **'Hostel'**
  String get hostel;

  /// No description provided for @notMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'You are not a member of this hostel'**
  String get notMemberTitle;

  /// No description provided for @notMemberMessage.
  ///
  /// In en, this message translates to:
  /// **'You may have left it, or an admin deactivated your membership.'**
  String get notMemberMessage;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @actions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actions;

  /// No description provided for @changeQuantity.
  ///
  /// In en, this message translates to:
  /// **'Change quantity'**
  String get changeQuantity;

  /// No description provided for @cancelMeal.
  ///
  /// In en, this message translates to:
  /// **'Cancel meal'**
  String get cancelMeal;

  /// No description provided for @cancelMealQ.
  ///
  /// In en, this message translates to:
  /// **'Cancel meal?'**
  String get cancelMealQ;

  /// No description provided for @mealOnDate.
  ///
  /// In en, this message translates to:
  /// **'{meal} on {date}'**
  String mealOnDate(String meal, String date);

  /// No description provided for @mealOnDateFor.
  ///
  /// In en, this message translates to:
  /// **'{meal} on {date} for {name}'**
  String mealOnDateFor(String meal, String date, String name);

  /// No description provided for @mealCancelled.
  ///
  /// In en, this message translates to:
  /// **'Meal cancelled.'**
  String get mealCancelled;

  /// No description provided for @quantityUpdated.
  ///
  /// In en, this message translates to:
  /// **'Quantity updated.'**
  String get quantityUpdated;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @approveMealQ.
  ///
  /// In en, this message translates to:
  /// **'Approve this meal?'**
  String get approveMealQ;

  /// No description provided for @rejectMealQ.
  ///
  /// In en, this message translates to:
  /// **'Reject this meal?'**
  String get rejectMealQ;

  /// No description provided for @mealApproved.
  ///
  /// In en, this message translates to:
  /// **'Meal approved.'**
  String get mealApproved;

  /// No description provided for @mealRejected.
  ///
  /// In en, this message translates to:
  /// **'Meal rejected.'**
  String get mealRejected;

  /// No description provided for @approvals.
  ///
  /// In en, this message translates to:
  /// **'Approvals'**
  String get approvals;

  /// No description provided for @allCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get allCaughtUp;

  /// No description provided for @noMealsWaiting.
  ///
  /// In en, this message translates to:
  /// **'No meals are waiting for approval.'**
  String get noMealsWaiting;

  /// No description provided for @mealSentForApproval.
  ///
  /// In en, this message translates to:
  /// **'Request sent. Your meal will count once an admin approves it.'**
  String get mealSentForApproval;

  /// No description provided for @askForMeal.
  ///
  /// In en, this message translates to:
  /// **'Request a meal'**
  String get askForMeal;

  /// No description provided for @submitMealRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get submitMealRequest;

  /// No description provided for @tapToRequest.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Request a meal\" to send a request.'**
  String get tapToRequest;

  /// No description provided for @addDeposit.
  ///
  /// In en, this message translates to:
  /// **'Add deposit'**
  String get addDeposit;

  /// No description provided for @totalDeposits.
  ///
  /// In en, this message translates to:
  /// **'Total deposits'**
  String get totalDeposits;

  /// No description provided for @yourCost.
  ///
  /// In en, this message translates to:
  /// **'Your cost'**
  String get yourCost;

  /// No description provided for @cashBalance.
  ///
  /// In en, this message translates to:
  /// **'Net balance'**
  String get cashBalance;

  /// No description provided for @costBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Cost breakdown'**
  String get costBreakdown;

  /// No description provided for @mealNotifications.
  ///
  /// In en, this message translates to:
  /// **'Meal notifications'**
  String get mealNotifications;

  /// No description provided for @noMealNotifications.
  ///
  /// In en, this message translates to:
  /// **'No recent meal approvals.'**
  String get noMealNotifications;

  /// No description provided for @newMealRequest.
  ///
  /// In en, this message translates to:
  /// **'{name} requested a meal'**
  String newMealRequest(String name);

  /// No description provided for @requestApproved.
  ///
  /// In en, this message translates to:
  /// **'Your meal was approved'**
  String get requestApproved;

  /// No description provided for @mealsApproved.
  ///
  /// In en, this message translates to:
  /// **'{count} meals approved'**
  String mealsApproved(String count);

  /// No description provided for @reviewRequests.
  ///
  /// In en, this message translates to:
  /// **'Review requests'**
  String get reviewRequests;

  /// No description provided for @requestMeal.
  ///
  /// In en, this message translates to:
  /// **'Add meal'**
  String get requestMeal;

  /// No description provided for @myRequests.
  ///
  /// In en, this message translates to:
  /// **'My meals'**
  String get myRequests;

  /// No description provided for @dailyMeals.
  ///
  /// In en, this message translates to:
  /// **'Daily meals'**
  String get dailyMeals;

  /// No description provided for @noMealRequestsMonth.
  ///
  /// In en, this message translates to:
  /// **'No meals added this month'**
  String get noMealRequestsMonth;

  /// No description provided for @tapRequestMeal.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Add meal\" to add one.'**
  String get tapRequestMeal;

  /// No description provided for @requestsWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 meal is waiting for approval} other{{count} meals are waiting for approval}}'**
  String requestsWaiting(int count);

  /// No description provided for @noMealsBookedMonth.
  ///
  /// In en, this message translates to:
  /// **'No meals booked this month'**
  String get noMealsBookedMonth;

  /// No description provided for @approvedAndFixedAppear.
  ///
  /// In en, this message translates to:
  /// **'Approved meals and fixed meals appear here.'**
  String get approvedAndFixedAppear;

  /// No description provided for @totalMealsEveryone.
  ///
  /// In en, this message translates to:
  /// **'Total meals (everyone)'**
  String get totalMealsEveryone;

  /// No description provided for @myTotalMeals.
  ///
  /// In en, this message translates to:
  /// **'My total meals'**
  String get myTotalMeals;

  /// No description provided for @fixedCommaRequested.
  ///
  /// In en, this message translates to:
  /// **'{fixed} fixed, {requested} added'**
  String fixedCommaRequested(String fixed, String requested);

  /// No description provided for @fixedPlusRequested.
  ///
  /// In en, this message translates to:
  /// **'{fixed} fixed + {requested} added'**
  String fixedPlusRequested(String fixed, String requested);

  /// No description provided for @fixedCap.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get fixedCap;

  /// No description provided for @mealBooked.
  ///
  /// In en, this message translates to:
  /// **'Meal added.'**
  String get mealBooked;

  /// No description provided for @alreadyBooked.
  ///
  /// In en, this message translates to:
  /// **'You have already added this meal for that day.'**
  String get alreadyBooked;

  /// No description provided for @noMealTypes.
  ///
  /// In en, this message translates to:
  /// **'No meal types are available. Ask your admin to set them up.'**
  String get noMealTypes;

  /// No description provided for @meal.
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get meal;

  /// No description provided for @chooseMeal.
  ///
  /// In en, this message translates to:
  /// **'Choose a meal'**
  String get chooseMeal;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Add meal'**
  String get sendRequest;

  /// No description provided for @sendAndAddAnother.
  ///
  /// In en, this message translates to:
  /// **'Save and add another'**
  String get sendAndAddAnother;

  /// No description provided for @forMember.
  ///
  /// In en, this message translates to:
  /// **'For member'**
  String get forMember;

  /// No description provided for @loadingMembers.
  ///
  /// In en, this message translates to:
  /// **'Loading members…'**
  String get loadingMembers;

  /// No description provided for @nameMe.
  ///
  /// In en, this message translates to:
  /// **'{name} (me)'**
  String nameMe(String name);

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @payment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payment;

  /// No description provided for @expenseUpdated.
  ///
  /// In en, this message translates to:
  /// **'Expense updated.'**
  String get expenseUpdated;

  /// No description provided for @expenseAdded.
  ///
  /// In en, this message translates to:
  /// **'Expense added.'**
  String get expenseAdded;

  /// No description provided for @deleteExpenseQ.
  ///
  /// In en, this message translates to:
  /// **'Delete expense?'**
  String get deleteExpenseQ;

  /// No description provided for @deleteExpenseMessage.
  ///
  /// In en, this message translates to:
  /// **'{category}, {amount} on {date}. This cannot be undone.'**
  String deleteExpenseMessage(String category, String amount, String date);

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @expenseDeleted.
  ///
  /// In en, this message translates to:
  /// **'Expense deleted.'**
  String get expenseDeleted;

  /// No description provided for @editExpense.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get editExpense;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'inactive'**
  String get inactive;

  /// No description provided for @chooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get chooseCategory;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @expenseNoteHint.
  ///
  /// In en, this message translates to:
  /// **'What was bought, from where'**
  String get expenseNoteHint;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @deleteExpense.
  ///
  /// In en, this message translates to:
  /// **'Delete expense'**
  String get deleteExpense;

  /// No description provided for @payments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get payments;

  /// No description provided for @myPayments.
  ///
  /// In en, this message translates to:
  /// **'My payments'**
  String get myPayments;

  /// No description provided for @entries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{count} entries}}'**
  String entries(int count);

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @noExpensesMonth.
  ///
  /// In en, this message translates to:
  /// **'No expenses this month'**
  String get noExpensesMonth;

  /// No description provided for @tapAddExpense.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Add expense\" to record one.'**
  String get tapAddExpense;

  /// No description provided for @totalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total expenses'**
  String get totalExpenses;

  /// No description provided for @categoryTotal.
  ///
  /// In en, this message translates to:
  /// **'{category} total'**
  String categoryTotal(String category);

  /// No description provided for @noPaymentsMonth.
  ///
  /// In en, this message translates to:
  /// **'No payments this month'**
  String get noPaymentsMonth;

  /// No description provided for @tapRecordPayment.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Record payment\" when a member pays.'**
  String get tapRecordPayment;

  /// No description provided for @paidBy.
  ///
  /// In en, this message translates to:
  /// **'Paid by {name}'**
  String paidBy(String name);

  /// No description provided for @totalReceived.
  ///
  /// In en, this message translates to:
  /// **'Total received'**
  String get totalReceived;

  /// No description provided for @totalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total paid'**
  String get totalPaid;

  /// No description provided for @paymentUpdated.
  ///
  /// In en, this message translates to:
  /// **'Payment updated.'**
  String get paymentUpdated;

  /// No description provided for @paymentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded.'**
  String get paymentRecorded;

  /// No description provided for @deletePaymentQ.
  ///
  /// In en, this message translates to:
  /// **'Delete payment?'**
  String get deletePaymentQ;

  /// No description provided for @deletePaymentMessage.
  ///
  /// In en, this message translates to:
  /// **'{name}, {amount} on {date}. This cannot be undone.'**
  String deletePaymentMessage(String name, String amount, String date);

  /// No description provided for @paymentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Payment deleted.'**
  String get paymentDeleted;

  /// No description provided for @editPayment.
  ///
  /// In en, this message translates to:
  /// **'Edit payment'**
  String get editPayment;

  /// No description provided for @member.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get member;

  /// No description provided for @payerCantChange.
  ///
  /// In en, this message translates to:
  /// **'The payer cannot be changed'**
  String get payerCantChange;

  /// No description provided for @nameFormer.
  ///
  /// In en, this message translates to:
  /// **'{name} (former)'**
  String nameFormer(String name);

  /// No description provided for @chooseWhoPaid.
  ///
  /// In en, this message translates to:
  /// **'Choose who paid'**
  String get chooseWhoPaid;

  /// No description provided for @paymentNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. bKash, cash'**
  String get paymentNoteHint;

  /// No description provided for @deletePayment.
  ///
  /// In en, this message translates to:
  /// **'Delete payment'**
  String get deletePayment;

  /// No description provided for @monthlyBill.
  ///
  /// In en, this message translates to:
  /// **'Monthly bill'**
  String get monthlyBill;

  /// No description provided for @myBill.
  ///
  /// In en, this message translates to:
  /// **'My bill'**
  String get myBill;

  /// No description provided for @noBillThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No bill for this month'**
  String get noBillThisMonth;

  /// No description provided for @howRateIsSet.
  ///
  /// In en, this message translates to:
  /// **'How the meal rate is set'**
  String get howRateIsSet;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// No description provided for @youStillOweFor.
  ///
  /// In en, this message translates to:
  /// **'You still owe for {month}'**
  String youStillOweFor(String month);

  /// No description provided for @youPaidAheadFor.
  ///
  /// In en, this message translates to:
  /// **'You paid ahead for {month}'**
  String youPaidAheadFor(String month);

  /// No description provided for @nothingDueFor.
  ///
  /// In en, this message translates to:
  /// **'Nothing due for {month}'**
  String nothingDueFor(String month);

  /// No description provided for @due.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get due;

  /// No description provided for @advance.
  ///
  /// In en, this message translates to:
  /// **'Advance'**
  String get advance;

  /// No description provided for @settled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get settled;

  /// No description provided for @dueAmount.
  ///
  /// In en, this message translates to:
  /// **'Due {amount}'**
  String dueAmount(String amount);

  /// No description provided for @advanceAmount.
  ///
  /// In en, this message translates to:
  /// **'Advance {amount}'**
  String advanceAmount(String amount);

  /// No description provided for @myMeals.
  ///
  /// In en, this message translates to:
  /// **'My meals'**
  String get myMeals;

  /// No description provided for @foodCost.
  ///
  /// In en, this message translates to:
  /// **'Food cost'**
  String get foodCost;

  /// No description provided for @sharedNonFoodCost.
  ///
  /// In en, this message translates to:
  /// **'Shared (non-food) cost'**
  String get sharedNonFoodCost;

  /// No description provided for @notShared.
  ///
  /// In en, this message translates to:
  /// **'Not shared'**
  String get notShared;

  /// No description provided for @payable.
  ///
  /// In en, this message translates to:
  /// **'Payable'**
  String get payable;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @foodExpenses.
  ///
  /// In en, this message translates to:
  /// **'Food expenses'**
  String get foodExpenses;

  /// No description provided for @totalMeals.
  ///
  /// In en, this message translates to:
  /// **'Total meals'**
  String get totalMeals;

  /// No description provided for @noMealsYetDash.
  ///
  /// In en, this message translates to:
  /// **'— (no meals yet)'**
  String get noMealsYetDash;

  /// No description provided for @nonFoodExpenses.
  ///
  /// In en, this message translates to:
  /// **'Non-food expenses'**
  String get nonFoodExpenses;

  /// No description provided for @sharedBetween.
  ///
  /// In en, this message translates to:
  /// **'Shared between'**
  String get sharedBetween;

  /// No description provided for @countMembers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String countMembers(int count);

  /// No description provided for @nonFoodShareEach.
  ///
  /// In en, this message translates to:
  /// **'Non-food share each'**
  String get nonFoodShareEach;

  /// No description provided for @stillToCollectFrom.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{amount} still to collect from 1 member} other{{amount} still to collect from {count} members}}'**
  String stillToCollectFrom(String amount, int count);

  /// No description provided for @mealsPayable.
  ///
  /// In en, this message translates to:
  /// **'{meals} meals, payable {amount}'**
  String mealsPayable(String meals, String amount);

  /// No description provided for @nonFoodShare.
  ///
  /// In en, this message translates to:
  /// **'Non-food share'**
  String get nonFoodShare;

  /// No description provided for @howBillCalculated.
  ///
  /// In en, this message translates to:
  /// **'How this bill is calculated'**
  String get howBillCalculated;

  /// No description provided for @billExplanation.
  ///
  /// In en, this message translates to:
  /// **'Meal rate = food expenses ÷ total meals. Your food cost = your meals × meal rate. Non-food expenses are split equally between sharing members.'**
  String get billExplanation;

  /// No description provided for @foodCategories.
  ///
  /// In en, this message translates to:
  /// **'Food categories: {list}'**
  String foodCategories(String list);

  /// No description provided for @expensesByCategory.
  ///
  /// In en, this message translates to:
  /// **'Expenses by category'**
  String get expensesByCategory;

  /// No description provided for @noExpensesThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No expenses this month.'**
  String get noExpensesThisMonth;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @mealsByMember.
  ///
  /// In en, this message translates to:
  /// **'Meals by member'**
  String get mealsByMember;

  /// No description provided for @noMealsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No meals this month.'**
  String get noMealsThisMonth;

  /// No description provided for @paymentsByMember.
  ///
  /// In en, this message translates to:
  /// **'Payments by member'**
  String get paymentsByMember;

  /// No description provided for @noPaymentsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No payments this month.'**
  String get noPaymentsThisMonth;

  /// No description provided for @showFormerMembers.
  ///
  /// In en, this message translates to:
  /// **'Show former members'**
  String get showFormerMembers;

  /// No description provided for @noMembers.
  ///
  /// In en, this message translates to:
  /// **'No members'**
  String get noMembers;

  /// No description provided for @stillToCollectThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Still to collect this month'**
  String get stillToCollectThisMonth;

  /// No description provided for @fromMembers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{From 1 member} other{From {count} members}}'**
  String fromMembers(int count);

  /// No description provided for @mealsCount.
  ///
  /// In en, this message translates to:
  /// **'{meals} meals'**
  String mealsCount(String meals);

  /// No description provided for @fixedPerDay.
  ///
  /// In en, this message translates to:
  /// **'fixed {qty}/day'**
  String fixedPerDay(String qty);

  /// No description provided for @admin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get admin;

  /// No description provided for @former.
  ///
  /// In en, this message translates to:
  /// **'Former'**
  String get former;

  /// No description provided for @changeOwnAccessQ.
  ///
  /// In en, this message translates to:
  /// **'Change your own access?'**
  String get changeOwnAccessQ;

  /// No description provided for @changeOwnAccessMessage.
  ///
  /// In en, this message translates to:
  /// **'You are changing your own role or status. You may lose admin access to this hostel.'**
  String get changeOwnAccessMessage;

  /// No description provided for @nameUpdated.
  ///
  /// In en, this message translates to:
  /// **'{name} updated.'**
  String nameUpdated(String name);

  /// No description provided for @joinedOn.
  ///
  /// In en, this message translates to:
  /// **'Joined {date}'**
  String joinedOn(String date);

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @activeMember.
  ///
  /// In en, this message translates to:
  /// **'Active member'**
  String get activeMember;

  /// No description provided for @canUseHostel.
  ///
  /// In en, this message translates to:
  /// **'Can use the hostel'**
  String get canUseHostel;

  /// No description provided for @formerCanOnlySee.
  ///
  /// In en, this message translates to:
  /// **'Former member: can only see their own past records'**
  String get formerCanOnlySee;

  /// No description provided for @fixedMeal.
  ///
  /// In en, this message translates to:
  /// **'Fixed meal'**
  String get fixedMeal;

  /// No description provided for @fixedMealType.
  ///
  /// In en, this message translates to:
  /// **'Fixed meal type'**
  String get fixedMealType;

  /// No description provided for @noneOff.
  ///
  /// In en, this message translates to:
  /// **'None (off)'**
  String get noneOff;

  /// No description provided for @perDay.
  ///
  /// In en, this message translates to:
  /// **'Per day'**
  String get perDay;

  /// No description provided for @logOutQ.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logOutQ;

  /// No description provided for @logOutMessage.
  ///
  /// In en, this message translates to:
  /// **'You will need to log in again.'**
  String get logOutMessage;

  /// No description provided for @leaveHostelQ.
  ///
  /// In en, this message translates to:
  /// **'Leave {hostel}?'**
  String leaveHostelQ(String hostel);

  /// No description provided for @leaveMessage.
  ///
  /// In en, this message translates to:
  /// **'You will become a former member. You can still see your own past bills and payments, but to come back you need a new joining code.'**
  String get leaveMessage;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @youLeft.
  ///
  /// In en, this message translates to:
  /// **'You left {hostel}.'**
  String youLeft(String hostel);

  /// No description provided for @roleOf.
  ///
  /// In en, this message translates to:
  /// **'{role} of {hostel}'**
  String roleOf(String role, String hostel);

  /// No description provided for @membersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Balances, roles, status and fixed meals'**
  String get membersSubtitle;

  /// No description provided for @joiningCodes.
  ///
  /// In en, this message translates to:
  /// **'Joining codes'**
  String get joiningCodes;

  /// No description provided for @inviteNewMembers.
  ///
  /// In en, this message translates to:
  /// **'Invite new members'**
  String get inviteNewMembers;

  /// No description provided for @generateFixedMeals.
  ///
  /// In en, this message translates to:
  /// **'Generate fixed meals'**
  String get generateFixedMeals;

  /// No description provided for @generateFixedMealsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Book every member\'s fixed meal for a day'**
  String get generateFixedMealsSubtitle;

  /// No description provided for @hostelSettings.
  ///
  /// In en, this message translates to:
  /// **'Hostel settings'**
  String get hostelSettings;

  /// No description provided for @hostelSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Name, address, fixed meals'**
  String get hostelSettingsSubtitle;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @leaveHostel.
  ///
  /// In en, this message translates to:
  /// **'Leave {hostel}'**
  String leaveHostel(String hostel);

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Phone\'s language'**
  String get languageSystem;

  /// No description provided for @languageSystemCaption.
  ///
  /// In en, this message translates to:
  /// **'Currently {language}'**
  String languageSystemCaption(String language);

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated.'**
  String get profileUpdated;

  /// No description provided for @phoneInUse.
  ///
  /// In en, this message translates to:
  /// **'That phone number is already used by another account.'**
  String get phoneInUse;

  /// No description provided for @emailCantChange.
  ///
  /// In en, this message translates to:
  /// **'Your email can\'t be changed here'**
  String get emailCantChange;

  /// No description provided for @phoneLoginHelper.
  ///
  /// In en, this message translates to:
  /// **'You can also log in with your phone number'**
  String get phoneLoginHelper;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed.'**
  String get passwordChanged;

  /// No description provided for @showPasswords.
  ///
  /// In en, this message translates to:
  /// **'Show passwords'**
  String get showPasswords;

  /// No description provided for @hidePasswords.
  ///
  /// In en, this message translates to:
  /// **'Hide passwords'**
  String get hidePasswords;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @enterCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password'**
  String get enterCurrentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @chooseDifferentPassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a different password'**
  String get chooseDifferentPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPassword;

  /// No description provided for @revokeCodeQ.
  ///
  /// In en, this message translates to:
  /// **'Revoke code?'**
  String get revokeCodeQ;

  /// No description provided for @revokeCodeMessage.
  ///
  /// In en, this message translates to:
  /// **'Nobody will be able to join with {code} any more.'**
  String revokeCodeMessage(String code);

  /// No description provided for @thisCode.
  ///
  /// In en, this message translates to:
  /// **'this code'**
  String get thisCode;

  /// No description provided for @revoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get revoke;

  /// No description provided for @codeRevokedSnack.
  ///
  /// In en, this message translates to:
  /// **'Code revoked.'**
  String get codeRevokedSnack;

  /// No description provided for @newCode.
  ///
  /// In en, this message translates to:
  /// **'New code'**
  String get newCode;

  /// No description provided for @noJoiningCodes.
  ///
  /// In en, this message translates to:
  /// **'No joining codes yet'**
  String get noJoiningCodes;

  /// No description provided for @noJoiningCodesMessage.
  ///
  /// In en, this message translates to:
  /// **'Create a code and share it with a new member so they can join.'**
  String get noJoiningCodesMessage;

  /// No description provided for @codeGroupActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get codeGroupActive;

  /// No description provided for @codeGroupPast.
  ///
  /// In en, this message translates to:
  /// **'Used, expired or revoked'**
  String get codeGroupPast;

  /// No description provided for @codeNumber.
  ///
  /// In en, this message translates to:
  /// **'Code #{id}'**
  String codeNumber(int id);

  /// No description provided for @codeUsageExpires.
  ///
  /// In en, this message translates to:
  /// **'Used {used} of {max}, expires {time}'**
  String codeUsageExpires(int used, int max, String time);

  /// No description provided for @codeUsageExpired.
  ///
  /// In en, this message translates to:
  /// **'Used {used} of {max}, expired {time}'**
  String codeUsageExpired(int used, int max, String time);

  /// No description provided for @newJoiningCode.
  ///
  /// In en, this message translates to:
  /// **'New joining code'**
  String get newJoiningCode;

  /// No description provided for @codeCanBeUsed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Can be used 1 time, until {time}.} other{Can be used {count} times, until {time}.}}'**
  String codeCanBeUsed(int count, String time);

  /// No description provided for @codeShownOnce.
  ///
  /// In en, this message translates to:
  /// **'This code is shown only once. Copy it now and send it to the new member.'**
  String get codeShownOnce;

  /// No description provided for @codeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied.'**
  String get codeCopied;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String daysCount(int count);

  /// No description provided for @labelOptional.
  ///
  /// In en, this message translates to:
  /// **'Label (optional)'**
  String get labelOptional;

  /// No description provided for @labelHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Room 204'**
  String get labelHint;

  /// No description provided for @numberOfUses.
  ///
  /// In en, this message translates to:
  /// **'Number of uses'**
  String get numberOfUses;

  /// No description provided for @fewerUses.
  ///
  /// In en, this message translates to:
  /// **'Fewer uses'**
  String get fewerUses;

  /// No description provided for @moreUses.
  ///
  /// In en, this message translates to:
  /// **'More uses'**
  String get moreUses;

  /// No description provided for @validFor.
  ///
  /// In en, this message translates to:
  /// **'Valid for'**
  String get validFor;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @generateFixedMealsQ.
  ///
  /// In en, this message translates to:
  /// **'Generate fixed meals?'**
  String get generateFixedMealsQ;

  /// No description provided for @generateFixedMealsMessage.
  ///
  /// In en, this message translates to:
  /// **'Books every member\'s fixed meal for {date}. Running it again for the same day is safe: it does not double-book.'**
  String generateFixedMealsMessage(String date);

  /// No description provided for @generate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get generate;

  /// No description provided for @fixedMealsOff.
  ///
  /// In en, this message translates to:
  /// **'Fixed meals are turned off for this hostel. Turn them on in Hostel settings first.'**
  String get fixedMealsOff;

  /// No description provided for @fixedMeals.
  ///
  /// In en, this message translates to:
  /// **'Fixed meals'**
  String get fixedMeals;

  /// No description provided for @fixedMealsIntro.
  ///
  /// In en, this message translates to:
  /// **'Fixed meals are booked only when you generate them here. Each member\'s fixed meal type and quantity are set in Members.'**
  String get fixedMealsIntro;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @fixedRowsFor.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 fixed meal row for {date}} other{{count} fixed meal rows for {date}}}'**
  String fixedRowsFor(int count, String date);

  /// No description provided for @noMealsBookedDay.
  ///
  /// In en, this message translates to:
  /// **'No meals were booked for this day.'**
  String get noMealsBookedDay;

  /// No description provided for @fixedRowCaption.
  ///
  /// In en, this message translates to:
  /// **'{meal}: fixed {fixed} + added {requested}'**
  String fixedRowCaption(String meal, String fixed, String requested);

  /// No description provided for @hostelUpdated.
  ///
  /// In en, this message translates to:
  /// **'Hostel updated.'**
  String get hostelUpdated;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @useFixedMeals.
  ///
  /// In en, this message translates to:
  /// **'Use fixed meals'**
  String get useFixedMeals;

  /// No description provided for @useFixedMealsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Book a set number of meals for members when an admin generates them'**
  String get useFixedMealsSubtitle;

  /// No description provided for @fixedMealsPerDay.
  ///
  /// In en, this message translates to:
  /// **'Fixed meals per day'**
  String get fixedMealsPerDay;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailMessage.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {email}. Enter it below.'**
  String verifyEmailMessage(String email);

  /// No description provided for @verificationCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get verificationCode;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @resendCodeIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String resendCodeIn(int seconds);

  /// No description provided for @codeSent.
  ///
  /// In en, this message translates to:
  /// **'A new code is on its way.'**
  String get codeSent;

  /// No description provided for @wrongEmailSignOut.
  ///
  /// In en, this message translates to:
  /// **'Wrong email? Sign out'**
  String get wrongEmailSignOut;

  /// No description provided for @resendCodeAfter.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {time}'**
  String resendCodeAfter(String time);

  /// No description provided for @errEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Please verify your email address first.'**
  String get errEmailNotVerified;

  /// No description provided for @errVerificationCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code is not correct.'**
  String get errVerificationCodeInvalid;

  /// No description provided for @errVerificationCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Tap Resend code for a new one.'**
  String get errVerificationCodeExpired;

  /// No description provided for @errVerificationResendTooSoon.
  ///
  /// In en, this message translates to:
  /// **'Please wait a moment before requesting a new code.'**
  String get errVerificationResendTooSoon;

  /// No description provided for @errVerificationDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached today\'s limit of codes. Please try again later.'**
  String get errVerificationDailyLimit;

  /// No description provided for @errEmailAlreadyVerified.
  ///
  /// In en, this message translates to:
  /// **'Your email address is already verified.'**
  String get errEmailAlreadyVerified;

  /// No description provided for @errEmailSendFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send the email. Try again in a minute.'**
  String get errEmailSendFailed;

  /// No description provided for @errEmailVerificationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Email verification isn\'t available right now.'**
  String get errEmailVerificationUnavailable;

  /// No description provided for @forgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordLink;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter your account email. We\'ll send you a 6-digit code.'**
  String get forgotPasswordIntro;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @resetCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for {email}, we\'ve sent a code to it.'**
  String resetCodeSentTo(String email);

  /// No description provided for @resetPasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Set new password'**
  String get resetPasswordButton;

  /// No description provided for @errResetCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code is wrong or has expired. Request a new one.'**
  String get errResetCodeInvalid;

  /// No description provided for @errPasswordResetUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Password reset isn\'t available right now. Ask your hostel admin for help.'**
  String get errPasswordResetUnavailable;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get enterValidEmail;

  /// No description provided for @resetCode.
  ///
  /// In en, this message translates to:
  /// **'Reset code'**
  String get resetCode;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to log in'**
  String get backToLogin;

  /// No description provided for @enterResetCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the code from the email'**
  String get enterResetCode;

  /// No description provided for @dailyMealEntry.
  ///
  /// In en, this message translates to:
  /// **'Daily meal entry'**
  String get dailyMealEntry;

  /// No description provided for @enterMeals.
  ///
  /// In en, this message translates to:
  /// **'Enter meals'**
  String get enterMeals;

  /// No description provided for @mealBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get mealBreakfast;

  /// No description provided for @mealLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get mealLunch;

  /// No description provided for @mealDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get mealDinner;

  /// No description provided for @searchMemberHint.
  ///
  /// In en, this message translates to:
  /// **'Name, ID or last 4 phone digits'**
  String get searchMemberHint;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String filterAll(String count);

  /// No description provided for @filterNotEntered.
  ///
  /// In en, this message translates to:
  /// **'Not entered {count}'**
  String filterNotEntered(String count);

  /// No description provided for @filterPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting {count}'**
  String filterPending(String count);

  /// No description provided for @filterChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed {count}'**
  String filterChanged(String count);

  /// No description provided for @memberIdPhone.
  ///
  /// In en, this message translates to:
  /// **'ID {id} · ••{phone}'**
  String memberIdPhone(String id, String phone);

  /// No description provided for @memberIdOnly.
  ///
  /// In en, this message translates to:
  /// **'ID {id}'**
  String memberIdOnly(String id);

  /// No description provided for @waitingShort.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get waitingShort;

  /// No description provided for @pendingMealTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} · {meal}'**
  String pendingMealTitle(String name, String meal);

  /// No description provided for @oneMealMore.
  ///
  /// In en, this message translates to:
  /// **'{name}, {meal}: one meal more'**
  String oneMealMore(String name, String meal);

  /// No description provided for @oneMealLess.
  ///
  /// In en, this message translates to:
  /// **'{name}, {meal}: one meal less'**
  String oneMealLess(String name, String meal);

  /// No description provided for @otherAdminLocked.
  ///
  /// In en, this message translates to:
  /// **'Another admin\'s role and access can\'t be changed here.'**
  String get otherAdminLocked;

  /// No description provided for @slotNotEntered.
  ///
  /// In en, this message translates to:
  /// **'Not entered'**
  String get slotNotEntered;

  /// No description provided for @slotChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get slotChanged;

  /// No description provided for @slotFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed {qty}'**
  String slotFixed(String qty);

  /// No description provided for @requestedMeals.
  ///
  /// In en, this message translates to:
  /// **'Asked for {qty}'**
  String requestedMeals(String qty);

  /// No description provided for @requestedAt.
  ///
  /// In en, this message translates to:
  /// **'Sent {time}'**
  String requestedAt(String time);

  /// No description provided for @typeTotal.
  ///
  /// In en, this message translates to:
  /// **'{type}: {qty} meals'**
  String typeTotal(String type, String qty);

  /// No description provided for @membersWithMeals.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} have meals'**
  String membersWithMeals(String count, String total);

  /// No description provided for @addedMealsColumn.
  ///
  /// In en, this message translates to:
  /// **'Added meals'**
  String get addedMealsColumn;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @reviewChanges.
  ///
  /// In en, this message translates to:
  /// **'Review changes ({count})'**
  String reviewChanges(String count);

  /// No description provided for @noChanges.
  ///
  /// In en, this message translates to:
  /// **'No changes'**
  String get noChanges;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Check before saving'**
  String get reviewTitle;

  /// No description provided for @reviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Match each name and number before you save.'**
  String get reviewSubtitle;

  /// No description provided for @changeCount.
  ///
  /// In en, this message translates to:
  /// **'{count} changes'**
  String changeCount(String count);

  /// No description provided for @plusFixed.
  ///
  /// In en, this message translates to:
  /// **'+ {qty} fixed'**
  String plusFixed(String qty);

  /// No description provided for @editAgain.
  ///
  /// In en, this message translates to:
  /// **'Edit again'**
  String get editAgain;

  /// No description provided for @confirmAndSave.
  ///
  /// In en, this message translates to:
  /// **'Confirm and save'**
  String get confirmAndSave;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @mealsSaved.
  ///
  /// In en, this message translates to:
  /// **'Meal entries saved: {count}'**
  String mealsSaved(String count);

  /// No description provided for @mealsPartlySaved.
  ///
  /// In en, this message translates to:
  /// **'{saved} saved, {failed} not saved. Check the red rows.'**
  String mealsPartlySaved(String saved, String failed);

  /// No description provided for @changesDiscarded.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes discarded'**
  String get changesDiscarded;

  /// No description provided for @saveBeforeDateChange.
  ///
  /// In en, this message translates to:
  /// **'Save or discard your changes before changing the date'**
  String get saveBeforeDateChange;

  /// No description provided for @notTodayWarning.
  ///
  /// In en, this message translates to:
  /// **'Not today: you are editing {date}'**
  String notTodayWarning(String date);

  /// No description provided for @previousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get nextDay;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard unsaved changes?'**
  String get discardChangesTitle;

  /// No description provided for @discardChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'{count} changes are not saved yet.'**
  String discardChangesMessage(String count);

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @mealApprovedFor.
  ///
  /// In en, this message translates to:
  /// **'{name}: {qty} approved'**
  String mealApprovedFor(String name, String qty);

  /// No description provided for @mealRejectedFor.
  ///
  /// In en, this message translates to:
  /// **'{name}: request rejected'**
  String mealRejectedFor(String name);

  /// No description provided for @noMembersMatch.
  ///
  /// In en, this message translates to:
  /// **'No member matches this search'**
  String get noMembersMatch;

  /// No description provided for @noActiveMembersYet.
  ///
  /// In en, this message translates to:
  /// **'No active members yet'**
  String get noActiveMembersYet;

  /// No description provided for @decreaseMealFor.
  ///
  /// In en, this message translates to:
  /// **'{name}: one meal less'**
  String decreaseMealFor(String name);

  /// No description provided for @increaseMealFor.
  ///
  /// In en, this message translates to:
  /// **'{name}: one meal more'**
  String increaseMealFor(String name);

  /// No description provided for @mealQuantityFor.
  ///
  /// In en, this message translates to:
  /// **'{name}, {type} meals'**
  String mealQuantityFor(String name, String type);

  /// No description provided for @mealsServed.
  ///
  /// In en, this message translates to:
  /// **'Meals served'**
  String get mealsServed;

  /// No description provided for @mealsServedHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose the meals your hostel serves. This can\'t be changed later.'**
  String get mealsServedHelp;

  /// No description provided for @chooseAtLeastOneMeal.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one meal'**
  String get chooseAtLeastOneMeal;

  /// No description provided for @confirmMealsTitle.
  ///
  /// In en, this message translates to:
  /// **'Meals can\'t be changed later'**
  String get confirmMealsTitle;

  /// No description provided for @confirmMealsBody.
  ///
  /// In en, this message translates to:
  /// **'Your hostel will serve: {meals}. Continue?'**
  String confirmMealsBody(String meals);

  /// No description provided for @mealsCannotChange.
  ///
  /// In en, this message translates to:
  /// **'Set when the hostel was created. Can\'t be changed.'**
  String get mealsCannotChange;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
