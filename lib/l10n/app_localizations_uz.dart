// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppLocalizationsUz extends AppLocalizations {
  AppLocalizationsUz([String locale = 'uz']) : super(locale);

  @override
  String get appTitle => 'SkyBox';

  @override
  String get homePage => 'Bosh sahifa';

  @override
  String get emptyLockers => 'Bo\'sh javonlar';

  @override
  String get myLockers => 'Mening javonlarim';

  @override
  String get premiumLockers => 'Premium';

  @override
  String get orders => 'Buyurtmalar';

  @override
  String get help => 'Yordam';

  @override
  String get support => 'Murojaat';

  @override
  String get language => 'Til';

  @override
  String get uzbek => 'O\'zbek';

  @override
  String get russian => 'Rus';

  @override
  String get english => 'Ingliz';

  @override
  String get sendMessagePageTitle => 'Savol yuborish';

  @override
  String lockerTitle(Object lockerNumber) {
    return 'Javonz $lockerNumber';
  }

  @override
  String get headerTitle => 'Bizga savol yuboring';

  @override
  String get headerSubtitle => 'Barcha savollaringizga diqqat bilan qaraymiz';

  @override
  String get anonymousToggleTitle => 'Anonim yuborish';

  @override
  String get anonymousToggleSubtitle => 'Kimligingiz maxfiy qoladi';

  @override
  String get identifiedToggleTitle => 'Ma\'lumotlar bilan';

  @override
  String get identifiedToggleSubtitle => 'Siz bilan bog\'lanamiz';

  @override
  String get nameFieldLabel => 'Ism familiya';

  @override
  String get nameFieldHint => 'To\'liq ismingiz';

  @override
  String get nameFieldError => 'Ism familiya kiritilishi shart';

  @override
  String get emailFieldLabel => 'Email';

  @override
  String get emailFieldHint => 'example@gmail.com';

  @override
  String get emailFieldErrorRequired => 'Email kiritilishi shart';

  @override
  String get emailFieldErrorInvalid => 'Noto\'g\'ri email format';

  @override
  String get phoneFieldLabel => 'Telefon (ixtiyoriy)';

  @override
  String get phoneFieldHint => '+998 90 123-45-67';

  @override
  String get messageFieldLabel => 'Xabaringiz';

  @override
  String get messageFieldHint => 'Savolingizni bu yerga yozing...';

  @override
  String get messageFieldErrorRequired => 'Xabar kiritilishi shart';

  @override
  String get messageFieldErrorMinLength => 'Xabar kamida 10 ta belgidan iborat bo\'lishi kerak';

  @override
  String get anonymousInfo => 'Xabaringiz anonim yuboriladi. Kimligingiz maxfiy saqlanadi.';

  @override
  String get identifiedInfo => 'Ma\'lumotlaringiz xavfsiz saqlanadi. Sizga javob beramiz.';

  @override
  String get sendButton => 'Yuborish';

  @override
  String get successTitle => 'Muvaffaqiyatli!';

  @override
  String get successMessage => 'Xabaringiz yuborildi. Tez orada javob beramiz!';

  @override
  String get okButton => 'Yaxshi';

  @override
  String errorSnackbar(Object error) {
    return 'Xatolik: $error';
  }

  @override
  String get premiumLockersPageTitle => 'Premium Lockerlars';

  @override
  String get searchHint => 'Premium locker qidirish...';

  @override
  String get retryButton => 'Qayta urinish';

  @override
  String get noPremiumLockers => 'Premium locker topilmadi';

  @override
  String searchEmpty(Object query) {
    return '\"$query\" bo\'yicha topilmadi';
  }

  @override
  String get showAllPremium => 'Barcha premium lockerlarni ko\'rsatish';

  @override
  String get sortByNumber => 'Raqam bo\'yicha';

  @override
  String get sortByStatus => 'Holat bo\'yicha';

  @override
  String get sortBySize => 'O\'lcham bo\'yicha';

  @override
  String get sortLabel => 'Saralash';

  @override
  String get ordersPageTitle => 'Buyurtmalar';

  @override
  String get newOrder => 'Yangi buyurtma';

  @override
  String get newOrderShort => 'Yangi';

  @override
  String get noOrders => 'Hozircha buyurtmalar yo\'q';

  @override
  String get createFirstOrder => 'Birinchi buyurtmangizni yarating';

  @override
  String get region => 'Viloyat';

  @override
  String get number => 'Raqam';

  @override
  String get participant => 'Ishtirokchi';

  @override
  String get offer => 'Taklif';

  @override
  String get remainingTime => 'Qolgan vaqt';

  @override
  String get status => 'Holat';

  @override
  String get createOrder => 'Yangi buyurtma';

  @override
  String get plateNumber => 'Raqam (A000AA)';

  @override
  String get offerAmount => 'Taklif summasi (so\'m)';

  @override
  String get offerHint => 'Masalan: 600000';

  @override
  String get fullName => 'Ism familiya';

  @override
  String get fullNameHint => 'To\'liq ismingizni kiriting';

  @override
  String get phone => 'Telefon raqami';

  @override
  String get phoneHint => '+998 90 123-45-67';

  @override
  String get telegram => 'Telegram username';

  @override
  String get telegramHint => '@username';

  @override
  String get checking => 'Tekshirilmoqda...';

  @override
  String get lockerReserved => 'Ushbu javon allaqachon band qilingan!';

  @override
  String minPrice(Object price) {
    return 'Minimal narx: $price';
  }

  @override
  String get cancel => 'Bekor qilish';

  @override
  String get create => 'Yaratish';

  @override
  String get lockerBusy => 'Javon band';

  @override
  String get orderCreated => 'Buyurtma muvaffaqiyatli yaratildi!';

  @override
  String get statusPending => 'Kutilmoqda';

  @override
  String get statusConfirmed => 'Tasdiqlandi';

  @override
  String get statusExpired => 'Muddati tugagan';

  @override
  String get statusRejected => 'Rad etildi';

  @override
  String requiredField(Object field) {
    return '$field kiritilishi shart';
  }

  @override
  String get invalidAmount => 'Noto\'g\'ri summa';

  @override
  String amountTooLow(Object minPrice) {
    return 'Summa $minPrice dan yuqori bo\'lishi kerak';
  }

  @override
  String get invalidPhone => 'To\'liq telefon raqamini kiriting';

  @override
  String get selectRegion => 'Viloyat tanlanishi shart';

  @override
  String get lockerPageTitle => 'Javon';

  @override
  String get noFiles => 'Hozircha fayllar yo\'q';

  @override
  String get uploadFirstFile => 'Birinchi faylingizni yuklang';

  @override
  String get uploadFile => 'Fayl yuklash';

  @override
  String get uploading => 'Yuklanmoqda...';

  @override
  String get opening => 'Ochilmoqda...';

  @override
  String get filesUploading => 'Fayllar yuklanmoqda...';

  @override
  String filesUploaded(Object count) {
    return '$count ta fayl yuklandi';
  }

  @override
  String error(Object error) {
    return 'Xatolik: $error';
  }

  @override
  String get fileNotFound => 'Fayl yo\'li topilmadi';

  @override
  String get noFilesInCategory => 'Bu turkumda fayl yo\'q';

  @override
  String get allFiles => 'Barchasi';

  @override
  String get images => 'Rasmlar';

  @override
  String get documents => 'Hujjatlar';

  @override
  String get videos => 'Videolar';

  @override
  String get presentations => 'Taqdimotlar';

  @override
  String get others => 'Boshqalar';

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
  String get storageUsed => 'Xotira';

  @override
  String get upgradeStorage => 'Xotirani kengaytirish';

  @override
  String get chat => 'Chat';

  @override
  String get statusAvailable => 'Bo\'sh';

  @override
  String get statusOccupied => 'Band';

  @override
  String get premiumBadge => 'PREMIUM';

  @override
  String get lockerLabel => 'javon';

  @override
  String get buyButton => 'Sotib olish';

  @override
  String get enterButton => 'Kirish';

  @override
  String get currencySuffix => 'so\'m';

  @override
  String priceCompact(Object price) {
    return '${price}k';
  }

  @override
  String get landingHeroBadge => 'PREMIUM XAVFSIZLIK';

  @override
  String get landingHeroTitle => 'Shaxsiy Raqamli\nKutubxonangiz';

  @override
  String get landingHeroDescription => 'SkyBox — shaxsiy bulutli xotira tizimi. Hech qanday email, telefon raqami yoki OTP tasdiqlashlarsiz — dunyoning istalgan nuqtasidan yagona parol orqali kirishingiz mumkin. Fayllaringiz esa AES-256 darajasidagi shifrlash bilan himoyalangan.';

  @override
  String get landingFeaturesTitle => 'Nima Taklif Qilamiz?';

  @override
  String get landingFeaturesSubtitle => 'SkyBox bilan fayllaringizni xavfsiz saqlang va istalgan joydan kirish imkoniyatiga ega boʻling';

  @override
  String get landingFeature1Title => 'Maxfiy Parol Himoyasi';

  @override
  String get landingFeature1Description => 'Har bir javon uchun shaxsiy parol. Faqat siz va siz ishongan odamlar kirishi mumkin.';

  @override
  String get landingFeature2Title => 'Barcha Qurilmalar';

  @override
  String get landingFeature2Description => 'Telefon, kompyuter, planshet - barcha qurilmalardan kirish imkoniyati. Brauzer yoki ilova orqali.';

  @override
  String get landingFeature3Title => 'Xavfsiz Bulutli Saqlash';

  @override
  String get landingFeature3Description => 'Fayllaringiz xavfsiz bulut serverlarida saqlanadi. Hech qachon yoʻqolmaydi va doim mavjud.';

  @override
  String get landingFeature4Title => 'Bir Soniyada Kirish';

  @override
  String get landingFeature4Description => 'Javon raqami va parol bilan bir soniyada kirishingiz mumkin. Murakkab tizimlar kerak emas.';

  @override
  String get landingFeature5Title => 'Turli Xotira Hajmlari';

  @override
  String get landingFeature5Description => '2GB dan 1TB gacha turli xotira hajmlarini tanlash imkoniyati. Oʻz ehtiyojingizga moslang.';

  @override
  String get landingFeature6Title => 'Premium Raqamlar';

  @override
  String get landingFeature6Description => 'Maxsus va yaxshi koʻrinadigan raqamli javonlar. Doʻstlaringizga taqdim eting.';

  @override
  String get landingHowItWorksTitle => 'Qanday Ishlatiladi?';

  @override
  String get landingHowItWorksSubtitle => '4 ta oddiy qadamda SkyBox dan foydalanishni boshlang';

  @override
  String get landingStep1Title => 'Javon Tanlang';

  @override
  String get landingStep1Description => 'Mavjud boʻsh javonlardan oʻzingizga yoqqan raqamni tanlang';

  @override
  String get landingStep2Title => 'Roʻyxatdan Oʻting';

  @override
  String get landingStep2Description => 'Ism, telefon raqam va xavfsiz parol bilan roʻyxatdan oʻting';

  @override
  String get landingStep3Title => 'Fayllaringizni Yuklang';

  @override
  String get landingStep3Description => 'Javoningizga rasmlar, hujjatlar va boshqa fayllaringizni yuklang';

  @override
  String get landingStep4Title => 'Har Qayerdan Kirish';

  @override
  String get landingStep4Description => 'Javon raqami va parolingiz bilan istalgan qurilmadan kirish';

  @override
  String get landingCtaTitle => 'Tayyormisiz?';

  @override
  String get landingCtaDescription => 'Hoziroq oʻz javoningizni oling va fayllaringizni xavfsiz saqlashni boshlang';

  @override
  String get landingCtaButton => 'SkyBox ni Boshlash';

  @override
  String get landingFooterTagline => 'Shaxsiy raqamli box tizimi';

  @override
  String get landingFooterCopyright => '© 2025 SkyBox. Barcha huquqlar himoyalangan.';

  @override
  String get landingIntegrationTelegramDesc => 'Barcha guruh va shaxsiy chatlaringizdagi medialarni ko\'ring';

  @override
  String get landingIntegrationInstagramDesc => 'Post, story va reels videolaringizni bir joyda saqlang';

  @override
  String get landingIntegrationGmailDesc => 'Email ilovalaringizdagi rasmlar va fayllarni oson topib oling';

  @override
  String get landingIntegrationICloudDesc => 'Apple qurilmalaringizdagi barcha fotosuratlaringiz';

  @override
  String get landingIntegrationNotionDesc => 'Notion sahifalaringizdagi media va fayllarni sinxronlang';

  @override
  String get landingIntegrationGoogleDriveDesc => 'Google Drive\'dagi barcha fayllaringizni SkyBox bilan sinxronlang';

  @override
  String get landingIntegrationDropboxDesc => 'Dropbox fayllaringizni SkyBox\'ga avtomatik yuklang';

  @override
  String get landingIntegrationWhatsAppDesc => 'WhatsApp chatlaridagi rasmlar, videolar va hujjatlarni saqlang';

  @override
  String get landingIntegrationOneDriveDesc => 'Microsoft 365 va OneDrive\'dagi fayllaringizni boshqaring';

  @override
  String get landingIntegrationSlackDesc => 'Slack kanallaridagi fayllar va media kontentni eksport qiling';
}
