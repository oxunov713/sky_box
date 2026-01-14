import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
    Locale('uz')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'SkyBox'**
  String get appTitle;

  /// No description provided for @homePage.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homePage;

  /// No description provided for @emptyLockers.
  ///
  /// In en, this message translates to:
  /// **'Empty Lockers'**
  String get emptyLockers;

  /// No description provided for @myLockers.
  ///
  /// In en, this message translates to:
  /// **'My Lockers'**
  String get myLockers;

  /// No description provided for @premiumLockers.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumLockers;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @uzbek.
  ///
  /// In en, this message translates to:
  /// **'Uzbek'**
  String get uzbek;

  /// No description provided for @russian.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get russian;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @sendMessagePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Send Question'**
  String get sendMessagePageTitle;

  /// No description provided for @lockerTitle.
  ///
  /// In en, this message translates to:
  /// **'Locker {lockerNumber}'**
  String lockerTitle(Object lockerNumber);

  /// No description provided for @headerTitle.
  ///
  /// In en, this message translates to:
  /// **'Send us a question'**
  String get headerTitle;

  /// No description provided for @headerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We will carefully review all your questions'**
  String get headerSubtitle;

  /// No description provided for @anonymousToggleTitle.
  ///
  /// In en, this message translates to:
  /// **'Send anonymously'**
  String get anonymousToggleTitle;

  /// No description provided for @anonymousToggleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your identity will remain confidential'**
  String get anonymousToggleSubtitle;

  /// No description provided for @identifiedToggleTitle.
  ///
  /// In en, this message translates to:
  /// **'With information'**
  String get identifiedToggleTitle;

  /// No description provided for @identifiedToggleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We will contact you'**
  String get identifiedToggleSubtitle;

  /// No description provided for @nameFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get nameFieldLabel;

  /// No description provided for @nameFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Your full name'**
  String get nameFieldHint;

  /// No description provided for @nameFieldError.
  ///
  /// In en, this message translates to:
  /// **'Full name is required'**
  String get nameFieldError;

  /// No description provided for @emailFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailFieldLabel;

  /// No description provided for @emailFieldHint.
  ///
  /// In en, this message translates to:
  /// **'example@gmail.com'**
  String get emailFieldHint;

  /// No description provided for @emailFieldErrorRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get emailFieldErrorRequired;

  /// No description provided for @emailFieldErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid email format'**
  String get emailFieldErrorInvalid;

  /// No description provided for @phoneFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get phoneFieldLabel;

  /// No description provided for @phoneFieldHint.
  ///
  /// In en, this message translates to:
  /// **'+998 90 123-45-67'**
  String get phoneFieldHint;

  /// No description provided for @messageFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Your message'**
  String get messageFieldLabel;

  /// No description provided for @messageFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Write your question here...'**
  String get messageFieldHint;

  /// No description provided for @messageFieldErrorRequired.
  ///
  /// In en, this message translates to:
  /// **'Message is required'**
  String get messageFieldErrorRequired;

  /// No description provided for @messageFieldErrorMinLength.
  ///
  /// In en, this message translates to:
  /// **'Message must be at least 10 characters long'**
  String get messageFieldErrorMinLength;

  /// No description provided for @anonymousInfo.
  ///
  /// In en, this message translates to:
  /// **'Your message will be sent anonymously. Your identity will remain confidential.'**
  String get anonymousInfo;

  /// No description provided for @identifiedInfo.
  ///
  /// In en, this message translates to:
  /// **'Your information is securely stored. We will respond to you.'**
  String get identifiedInfo;

  /// No description provided for @sendButton.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendButton;

  /// No description provided for @successTitle.
  ///
  /// In en, this message translates to:
  /// **'Success!'**
  String get successTitle;

  /// No description provided for @successMessage.
  ///
  /// In en, this message translates to:
  /// **'Your message has been sent. We will respond soon!'**
  String get successMessage;

  /// No description provided for @okButton.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get okButton;

  /// No description provided for @errorSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String errorSnackbar(Object error);

  /// No description provided for @premiumLockersPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium Lockers'**
  String get premiumLockersPageTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search premium locker...'**
  String get searchHint;

  /// No description provided for @retryButton.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get retryButton;

  /// No description provided for @noPremiumLockers.
  ///
  /// In en, this message translates to:
  /// **'No premium lockers found'**
  String get noPremiumLockers;

  /// No description provided for @searchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\"'**
  String searchEmpty(Object query);

  /// No description provided for @showAllPremium.
  ///
  /// In en, this message translates to:
  /// **'Show all premium lockers'**
  String get showAllPremium;

  /// No description provided for @sortByNumber.
  ///
  /// In en, this message translates to:
  /// **'By Number'**
  String get sortByNumber;

  /// No description provided for @sortByStatus.
  ///
  /// In en, this message translates to:
  /// **'By Status'**
  String get sortByStatus;

  /// No description provided for @sortBySize.
  ///
  /// In en, this message translates to:
  /// **'By Size'**
  String get sortBySize;

  /// No description provided for @sortLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortLabel;

  /// No description provided for @ordersPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get ordersPageTitle;

  /// No description provided for @newOrder.
  ///
  /// In en, this message translates to:
  /// **'New Order'**
  String get newOrder;

  /// No description provided for @newOrderShort.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newOrderShort;

  /// No description provided for @noOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get noOrders;

  /// No description provided for @createFirstOrder.
  ///
  /// In en, this message translates to:
  /// **'Create your first order'**
  String get createFirstOrder;

  /// No description provided for @region.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get region;

  /// No description provided for @number.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get number;

  /// No description provided for @participant.
  ///
  /// In en, this message translates to:
  /// **'Participant'**
  String get participant;

  /// No description provided for @offer.
  ///
  /// In en, this message translates to:
  /// **'Offer'**
  String get offer;

  /// No description provided for @remainingTime.
  ///
  /// In en, this message translates to:
  /// **'Remaining Time'**
  String get remainingTime;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @createOrder.
  ///
  /// In en, this message translates to:
  /// **'New Order'**
  String get createOrder;

  /// No description provided for @plateNumber.
  ///
  /// In en, this message translates to:
  /// **'Number (A000AA)'**
  String get plateNumber;

  /// No description provided for @offerAmount.
  ///
  /// In en, this message translates to:
  /// **'Offer Amount (UZS)'**
  String get offerAmount;

  /// No description provided for @offerHint.
  ///
  /// In en, this message translates to:
  /// **'Example: 600000'**
  String get offerHint;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get fullNameHint;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phone;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'+998 90 123-45-67'**
  String get phoneHint;

  /// No description provided for @telegram.
  ///
  /// In en, this message translates to:
  /// **'Telegram Username'**
  String get telegram;

  /// No description provided for @telegramHint.
  ///
  /// In en, this message translates to:
  /// **'@username'**
  String get telegramHint;

  /// No description provided for @checking.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get checking;

  /// No description provided for @lockerReserved.
  ///
  /// In en, this message translates to:
  /// **'This locker is already reserved!'**
  String get lockerReserved;

  /// No description provided for @minPrice.
  ///
  /// In en, this message translates to:
  /// **'Minimum price: {price}'**
  String minPrice(Object price);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @lockerBusy.
  ///
  /// In en, this message translates to:
  /// **'Locker Busy'**
  String get lockerBusy;

  /// No description provided for @orderCreated.
  ///
  /// In en, this message translates to:
  /// **'Order created successfully!'**
  String get orderCreated;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusConfirmed;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get statusExpired;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'{field} is required'**
  String requiredField(Object field);

  /// No description provided for @invalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Invalid amount'**
  String get invalidAmount;

  /// No description provided for @amountTooLow.
  ///
  /// In en, this message translates to:
  /// **'Amount must be higher than {minPrice}'**
  String amountTooLow(Object minPrice);

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter full phone number'**
  String get invalidPhone;

  /// No description provided for @selectRegion.
  ///
  /// In en, this message translates to:
  /// **'Region must be selected'**
  String get selectRegion;

  /// No description provided for @lockerPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Locker'**
  String get lockerPageTitle;

  /// No description provided for @noFiles.
  ///
  /// In en, this message translates to:
  /// **'No files yet'**
  String get noFiles;

  /// No description provided for @uploadFirstFile.
  ///
  /// In en, this message translates to:
  /// **'Upload your first file'**
  String get uploadFirstFile;

  /// No description provided for @uploadFile.
  ///
  /// In en, this message translates to:
  /// **'Upload File'**
  String get uploadFile;

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get uploading;

  /// No description provided for @opening.
  ///
  /// In en, this message translates to:
  /// **'Opening...'**
  String get opening;

  /// No description provided for @filesUploading.
  ///
  /// In en, this message translates to:
  /// **'Files uploading...'**
  String get filesUploading;

  /// No description provided for @filesUploaded.
  ///
  /// In en, this message translates to:
  /// **'{count} files uploaded'**
  String filesUploaded(Object count);

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String error(Object error);

  /// No description provided for @fileNotFound.
  ///
  /// In en, this message translates to:
  /// **'File path not found'**
  String get fileNotFound;

  /// No description provided for @noFilesInCategory.
  ///
  /// In en, this message translates to:
  /// **'No files in this category'**
  String get noFilesInCategory;

  /// No description provided for @allFiles.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allFiles;

  /// No description provided for @images.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get images;

  /// No description provided for @documents.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documents;

  /// No description provided for @videos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get videos;

  /// No description provided for @presentations.
  ///
  /// In en, this message translates to:
  /// **'Presentations'**
  String get presentations;

  /// No description provided for @others.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get others;

  /// No description provided for @gridView.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get gridView;

  /// No description provided for @listView.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get listView;

  /// No description provided for @uploadProgress.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String uploadProgress(Object percent);

  /// No description provided for @fileCount.
  ///
  /// In en, this message translates to:
  /// **'{current}/{total}'**
  String fileCount(Object current, Object total);

  /// No description provided for @storageUsed.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storageUsed;

  /// No description provided for @upgradeStorage.
  ///
  /// In en, this message translates to:
  /// **'Upgrade Storage'**
  String get upgradeStorage;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @statusAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get statusAvailable;

  /// No description provided for @statusOccupied.
  ///
  /// In en, this message translates to:
  /// **'Occupied'**
  String get statusOccupied;

  /// No description provided for @premiumBadge.
  ///
  /// In en, this message translates to:
  /// **'PREMIUM'**
  String get premiumBadge;

  /// No description provided for @lockerLabel.
  ///
  /// In en, this message translates to:
  /// **'locker'**
  String get lockerLabel;

  /// No description provided for @buyButton.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get buyButton;

  /// No description provided for @enterButton.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get enterButton;

  /// No description provided for @currencySuffix.
  ///
  /// In en, this message translates to:
  /// **'UZS'**
  String get currencySuffix;

  /// No description provided for @priceCompact.
  ///
  /// In en, this message translates to:
  /// **'{price}k'**
  String priceCompact(Object price);

  /// Hero section badge text
  ///
  /// In en, this message translates to:
  /// **'PREMIUM SECURITY'**
  String get landingHeroBadge;

  /// Main hero title
  ///
  /// In en, this message translates to:
  /// **'Your Personal\nDigital Library'**
  String get landingHeroTitle;

  /// Hero section description
  ///
  /// In en, this message translates to:
  /// **'SkyBox is a personal cloud storage system. No email, phone number, or OTP verification required — access from anywhere in the world with a single password. Your files are protected with AES-256 level encryption.'**
  String get landingHeroDescription;

  /// Features section title
  ///
  /// In en, this message translates to:
  /// **'What Do We Offer?'**
  String get landingFeaturesTitle;

  /// Features section subtitle
  ///
  /// In en, this message translates to:
  /// **'Securely store your files with SkyBox and access them from anywhere'**
  String get landingFeaturesSubtitle;

  /// Feature 1 title
  ///
  /// In en, this message translates to:
  /// **'Private Password Protection'**
  String get landingFeature1Title;

  /// Feature 1 description
  ///
  /// In en, this message translates to:
  /// **'Personal password for each locker. Only you and people you trust can access.'**
  String get landingFeature1Description;

  /// Feature 2 title
  ///
  /// In en, this message translates to:
  /// **'All Devices'**
  String get landingFeature2Title;

  /// Feature 2 description
  ///
  /// In en, this message translates to:
  /// **'Access from phone, computer, tablet - all devices. Via browser or app.'**
  String get landingFeature2Description;

  /// Feature 3 title
  ///
  /// In en, this message translates to:
  /// **'Secure Cloud Storage'**
  String get landingFeature3Title;

  /// Feature 3 description
  ///
  /// In en, this message translates to:
  /// **'Your files are stored securely on cloud servers. Never lost and always available.'**
  String get landingFeature3Description;

  /// Feature 4 title
  ///
  /// In en, this message translates to:
  /// **'Instant Access'**
  String get landingFeature4Title;

  /// Feature 4 description
  ///
  /// In en, this message translates to:
  /// **'Access in seconds with locker number and password. No complex systems needed.'**
  String get landingFeature4Description;

  /// Feature 5 title
  ///
  /// In en, this message translates to:
  /// **'Various Storage Sizes'**
  String get landingFeature5Title;

  /// Feature 5 description
  ///
  /// In en, this message translates to:
  /// **'Choose from 2GB to 1TB storage options. Customize to your needs.'**
  String get landingFeature5Description;

  /// Feature 6 title
  ///
  /// In en, this message translates to:
  /// **'Premium Numbers'**
  String get landingFeature6Title;

  /// Feature 6 description
  ///
  /// In en, this message translates to:
  /// **'Special and memorable number lockers. Gift them to your friends.'**
  String get landingFeature6Description;

  /// How it works section title
  ///
  /// In en, this message translates to:
  /// **'How Does It Work?'**
  String get landingHowItWorksTitle;

  /// How it works section subtitle
  ///
  /// In en, this message translates to:
  /// **'Start using SkyBox in 4 simple steps'**
  String get landingHowItWorksSubtitle;

  /// Step 1 title
  ///
  /// In en, this message translates to:
  /// **'Choose a Locker'**
  String get landingStep1Title;

  /// Step 1 description
  ///
  /// In en, this message translates to:
  /// **'Select your preferred number from available empty lockers'**
  String get landingStep1Description;

  /// Step 2 title
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get landingStep2Title;

  /// Step 2 description
  ///
  /// In en, this message translates to:
  /// **'Register with name, phone number and secure password'**
  String get landingStep2Description;

  /// Step 3 title
  ///
  /// In en, this message translates to:
  /// **'Upload Your Files'**
  String get landingStep3Title;

  /// Step 3 description
  ///
  /// In en, this message translates to:
  /// **'Upload photos, documents and other files to your locker'**
  String get landingStep3Description;

  /// Step 4 title
  ///
  /// In en, this message translates to:
  /// **'Access From Anywhere'**
  String get landingStep4Title;

  /// Step 4 description
  ///
  /// In en, this message translates to:
  /// **'Access from any device with your locker number and password'**
  String get landingStep4Description;

  /// CTA section title
  ///
  /// In en, this message translates to:
  /// **'Ready to Start?'**
  String get landingCtaTitle;

  /// CTA section description
  ///
  /// In en, this message translates to:
  /// **'Get your locker now and start storing your files securely'**
  String get landingCtaDescription;

  /// CTA button text
  ///
  /// In en, this message translates to:
  /// **'Get Started with SkyBox'**
  String get landingCtaButton;

  /// Footer tagline
  ///
  /// In en, this message translates to:
  /// **'Personal digital box system'**
  String get landingFooterTagline;

  /// Footer copyright text
  ///
  /// In en, this message translates to:
  /// **'© 2025 SkyBox. All rights reserved.'**
  String get landingFooterCopyright;

  /// Telegram integration description
  ///
  /// In en, this message translates to:
  /// **'View media from all your group and personal chats'**
  String get landingIntegrationTelegramDesc;

  /// Instagram integration description
  ///
  /// In en, this message translates to:
  /// **'Store your posts, stories and reels videos in one place'**
  String get landingIntegrationInstagramDesc;

  /// Gmail integration description
  ///
  /// In en, this message translates to:
  /// **'Easily find photos and files from your email apps'**
  String get landingIntegrationGmailDesc;

  /// iCloud integration description
  ///
  /// In en, this message translates to:
  /// **'All your photos from Apple devices'**
  String get landingIntegrationICloudDesc;

  /// Notion integration description
  ///
  /// In en, this message translates to:
  /// **'Sync media and files from your Notion pages'**
  String get landingIntegrationNotionDesc;

  /// Google Drive integration description
  ///
  /// In en, this message translates to:
  /// **'Sync all your Google Drive files with SkyBox'**
  String get landingIntegrationGoogleDriveDesc;

  /// Dropbox integration description
  ///
  /// In en, this message translates to:
  /// **'Automatically upload your Dropbox files to SkyBox'**
  String get landingIntegrationDropboxDesc;

  /// WhatsApp integration description
  ///
  /// In en, this message translates to:
  /// **'Save photos, videos and documents from WhatsApp chats'**
  String get landingIntegrationWhatsAppDesc;

  /// OneDrive integration description
  ///
  /// In en, this message translates to:
  /// **'Manage your files from Microsoft 365 and OneDrive'**
  String get landingIntegrationOneDriveDesc;

  /// Slack integration description
  ///
  /// In en, this message translates to:
  /// **'Export files and media content from Slack channels'**
  String get landingIntegrationSlackDesc;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'ru': return AppLocalizationsRu();
    case 'uz': return AppLocalizationsUz();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
