// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SkyBox';

  @override
  String get homePage => 'Home';

  @override
  String get emptyLockers => 'Empty Lockers';

  @override
  String get myLockers => 'My Lockers';

  @override
  String get premiumLockers => 'Premium';

  @override
  String get orders => 'Orders';

  @override
  String get help => 'Help';

  @override
  String get support => 'Support';

  @override
  String get language => 'Language';

  @override
  String get uzbek => 'Uzbek';

  @override
  String get russian => 'Russian';

  @override
  String get english => 'English';

  @override
  String get sendMessagePageTitle => 'Send Question';

  @override
  String lockerTitle(Object lockerNumber) {
    return 'Locker $lockerNumber';
  }

  @override
  String get headerTitle => 'Send us a question';

  @override
  String get headerSubtitle => 'We will carefully review all your questions';

  @override
  String get anonymousToggleTitle => 'Send anonymously';

  @override
  String get anonymousToggleSubtitle => 'Your identity will remain confidential';

  @override
  String get identifiedToggleTitle => 'With information';

  @override
  String get identifiedToggleSubtitle => 'We will contact you';

  @override
  String get nameFieldLabel => 'Full name';

  @override
  String get nameFieldHint => 'Your full name';

  @override
  String get nameFieldError => 'Full name is required';

  @override
  String get emailFieldLabel => 'Email';

  @override
  String get emailFieldHint => 'example@gmail.com';

  @override
  String get emailFieldErrorRequired => 'Email is required';

  @override
  String get emailFieldErrorInvalid => 'Invalid email format';

  @override
  String get phoneFieldLabel => 'Phone (optional)';

  @override
  String get phoneFieldHint => '+998 90 123-45-67';

  @override
  String get messageFieldLabel => 'Your message';

  @override
  String get messageFieldHint => 'Write your question here...';

  @override
  String get messageFieldErrorRequired => 'Message is required';

  @override
  String get messageFieldErrorMinLength => 'Message must be at least 10 characters long';

  @override
  String get anonymousInfo => 'Your message will be sent anonymously. Your identity will remain confidential.';

  @override
  String get identifiedInfo => 'Your information is securely stored. We will respond to you.';

  @override
  String get sendButton => 'Send';

  @override
  String get successTitle => 'Success!';

  @override
  String get successMessage => 'Your message has been sent. We will respond soon!';

  @override
  String get okButton => 'OK';

  @override
  String errorSnackbar(Object error) {
    return 'Error: $error';
  }

  @override
  String get premiumLockersPageTitle => 'Premium Lockers';

  @override
  String get searchHint => 'Search premium locker...';

  @override
  String get retryButton => 'Try Again';

  @override
  String get noPremiumLockers => 'No premium lockers found';

  @override
  String searchEmpty(Object query) {
    return 'No results for \"$query\"';
  }

  @override
  String get showAllPremium => 'Show all premium lockers';

  @override
  String get sortByNumber => 'By Number';

  @override
  String get sortByStatus => 'By Status';

  @override
  String get sortBySize => 'By Size';

  @override
  String get sortLabel => 'Sort';

  @override
  String get ordersPageTitle => 'Orders';

  @override
  String get newOrder => 'New Order';

  @override
  String get newOrderShort => 'New';

  @override
  String get noOrders => 'No orders yet';

  @override
  String get createFirstOrder => 'Create your first order';

  @override
  String get region => 'Region';

  @override
  String get number => 'Number';

  @override
  String get participant => 'Participant';

  @override
  String get offer => 'Offer';

  @override
  String get remainingTime => 'Remaining Time';

  @override
  String get status => 'Status';

  @override
  String get createOrder => 'New Order';

  @override
  String get plateNumber => 'Number (A000AA)';

  @override
  String get offerAmount => 'Offer Amount (UZS)';

  @override
  String get offerHint => 'Example: 600000';

  @override
  String get fullName => 'Full Name';

  @override
  String get fullNameHint => 'Enter your full name';

  @override
  String get phone => 'Phone Number';

  @override
  String get phoneHint => '+998 90 123-45-67';

  @override
  String get telegram => 'Telegram Username';

  @override
  String get telegramHint => '@username';

  @override
  String get checking => 'Checking...';

  @override
  String get lockerReserved => 'This locker is already reserved!';

  @override
  String minPrice(Object price) {
    return 'Minimum price: $price';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get create => 'Create';

  @override
  String get lockerBusy => 'Locker Busy';

  @override
  String get orderCreated => 'Order created successfully!';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusExpired => 'Expired';

  @override
  String get statusRejected => 'Rejected';

  @override
  String requiredField(Object field) {
    return '$field is required';
  }

  @override
  String get invalidAmount => 'Invalid amount';

  @override
  String amountTooLow(Object minPrice) {
    return 'Amount must be higher than $minPrice';
  }

  @override
  String get invalidPhone => 'Please enter full phone number';

  @override
  String get selectRegion => 'Region must be selected';

  @override
  String get lockerPageTitle => 'Locker';

  @override
  String get noFiles => 'No files yet';

  @override
  String get uploadFirstFile => 'Upload your first file';

  @override
  String get uploadFile => 'Upload File';

  @override
  String get uploading => 'Uploading...';

  @override
  String get opening => 'Opening...';

  @override
  String get filesUploading => 'Files uploading...';

  @override
  String filesUploaded(Object count) {
    return '$count files uploaded';
  }

  @override
  String error(Object error) {
    return 'Error: $error';
  }

  @override
  String get fileNotFound => 'File path not found';

  @override
  String get noFilesInCategory => 'No files in this category';

  @override
  String get allFiles => 'All';

  @override
  String get images => 'Images';

  @override
  String get documents => 'Documents';

  @override
  String get videos => 'Videos';

  @override
  String get presentations => 'Presentations';

  @override
  String get others => 'Others';

  @override
  String get gridView => 'Grid';

  @override
  String get listView => 'List';

  @override
  String uploadProgress(Object percent) {
    return '$percent%';
  }

  @override
  String fileCount(Object current, Object total) {
    return '$current/$total';
  }

  @override
  String get storageUsed => 'Storage';

  @override
  String get upgradeStorage => 'Upgrade Storage';

  @override
  String get chat => 'Chat';

  @override
  String get statusAvailable => 'Available';

  @override
  String get statusOccupied => 'Occupied';

  @override
  String get premiumBadge => 'PREMIUM';

  @override
  String get lockerLabel => 'locker';

  @override
  String get buyButton => 'Buy';

  @override
  String get enterButton => 'Enter';

  @override
  String get currencySuffix => 'UZS';

  @override
  String priceCompact(Object price) {
    return '${price}k';
  }

  @override
  String get landingHeroBadge => 'PREMIUM SECURITY';

  @override
  String get landingHeroTitle => 'Your Personal\nDigital Library';

  @override
  String get landingHeroDescription => 'SkyBox is a personal cloud storage system. No email, phone number, or OTP verification required — access from anywhere in the world with a single password. Your files are protected with AES-256 level encryption.';

  @override
  String get landingFeaturesTitle => 'What Do We Offer?';

  @override
  String get landingFeaturesSubtitle => 'Securely store your files with SkyBox and access them from anywhere';

  @override
  String get landingFeature1Title => 'Private Password Protection';

  @override
  String get landingFeature1Description => 'Personal password for each locker. Only you and people you trust can access.';

  @override
  String get landingFeature2Title => 'All Devices';

  @override
  String get landingFeature2Description => 'Access from phone, computer, tablet - all devices. Via browser or app.';

  @override
  String get landingFeature3Title => 'Secure Cloud Storage';

  @override
  String get landingFeature3Description => 'Your files are stored securely on cloud servers. Never lost and always available.';

  @override
  String get landingFeature4Title => 'Instant Access';

  @override
  String get landingFeature4Description => 'Access in seconds with locker number and password. No complex systems needed.';

  @override
  String get landingFeature5Title => 'Various Storage Sizes';

  @override
  String get landingFeature5Description => 'Choose from 2GB to 1TB storage options. Customize to your needs.';

  @override
  String get landingFeature6Title => 'Premium Numbers';

  @override
  String get landingFeature6Description => 'Special and memorable number lockers. Gift them to your friends.';

  @override
  String get landingHowItWorksTitle => 'How Does It Work?';

  @override
  String get landingHowItWorksSubtitle => 'Start using SkyBox in 4 simple steps';

  @override
  String get landingStep1Title => 'Choose a Locker';

  @override
  String get landingStep1Description => 'Select your preferred number from available empty lockers';

  @override
  String get landingStep2Title => 'Sign Up';

  @override
  String get landingStep2Description => 'Register with name, phone number and secure password';

  @override
  String get landingStep3Title => 'Upload Your Files';

  @override
  String get landingStep3Description => 'Upload photos, documents and other files to your locker';

  @override
  String get landingStep4Title => 'Access From Anywhere';

  @override
  String get landingStep4Description => 'Access from any device with your locker number and password';

  @override
  String get landingCtaTitle => 'Ready to Start?';

  @override
  String get landingCtaDescription => 'Get your locker now and start storing your files securely';

  @override
  String get landingCtaButton => 'Get Started with SkyBox';

  @override
  String get landingFooterTagline => 'Personal digital box system';

  @override
  String get landingFooterCopyright => '© 2025 SkyBox. All rights reserved.';

  @override
  String get landingIntegrationTelegramDesc => 'View media from all your group and personal chats';

  @override
  String get landingIntegrationInstagramDesc => 'Store your posts, stories and reels videos in one place';

  @override
  String get landingIntegrationGmailDesc => 'Easily find photos and files from your email apps';

  @override
  String get landingIntegrationICloudDesc => 'All your photos from Apple devices';

  @override
  String get landingIntegrationNotionDesc => 'Sync media and files from your Notion pages';

  @override
  String get landingIntegrationGoogleDriveDesc => 'Sync all your Google Drive files with SkyBox';

  @override
  String get landingIntegrationDropboxDesc => 'Automatically upload your Dropbox files to SkyBox';

  @override
  String get landingIntegrationWhatsAppDesc => 'Save photos, videos and documents from WhatsApp chats';

  @override
  String get landingIntegrationOneDriveDesc => 'Manage your files from Microsoft 365 and OneDrive';

  @override
  String get landingIntegrationSlackDesc => 'Export files and media content from Slack channels';
}
