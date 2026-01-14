// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'SkyBox';

  @override
  String get homePage => 'Главная';

  @override
  String get emptyLockers => 'Свободные ячейки';

  @override
  String get myLockers => 'Мои ячейки';

  @override
  String get premiumLockers => 'Премиум';

  @override
  String get orders => 'Заказы';

  @override
  String get help => 'Помощь';

  @override
  String get support => 'Поддержка';

  @override
  String get language => 'Язык';

  @override
  String get uzbek => 'Узбекский';

  @override
  String get russian => 'Русский';

  @override
  String get english => 'Английский';

  @override
  String get sendMessagePageTitle => 'Отправить вопрос';

  @override
  String lockerTitle(Object lockerNumber) {
    return 'Locker $lockerNumber';
  }

  @override
  String get headerTitle => 'Отправьте нам вопрос';

  @override
  String get headerSubtitle => 'Мы внимательно рассмотрим все ваши вопросы';

  @override
  String get anonymousToggleTitle => 'Отправить анонимно';

  @override
  String get anonymousToggleSubtitle => 'Ваша личность останется конфиденциальной';

  @override
  String get identifiedToggleTitle => 'С информацией';

  @override
  String get identifiedToggleSubtitle => 'Мы свяжемся с вами';

  @override
  String get nameFieldLabel => 'Фамилия и имя';

  @override
  String get nameFieldHint => 'Ваше полное имя';

  @override
  String get nameFieldError => 'Фамилия и имя обязательны';

  @override
  String get emailFieldLabel => 'Email';

  @override
  String get emailFieldHint => 'example@gmail.com';

  @override
  String get emailFieldErrorRequired => 'Email обязателен';

  @override
  String get emailFieldErrorInvalid => 'Неверный формат email';

  @override
  String get phoneFieldLabel => 'Телефон (необязательно)';

  @override
  String get phoneFieldHint => '+998 90 123-45-67';

  @override
  String get messageFieldLabel => 'Ваше сообщение';

  @override
  String get messageFieldHint => 'Напишите ваш вопрос здесь...';

  @override
  String get messageFieldErrorRequired => 'Сообщение обязательно';

  @override
  String get messageFieldErrorMinLength => 'Сообщение должно содержать не менее 10 символов';

  @override
  String get anonymousInfo => 'Ваше сообщение будет отправлено анонимно. Ваша личность останется конфиденциальной.';

  @override
  String get identifiedInfo => 'Ваши данные надежно хранятся. Мы вам ответим.';

  @override
  String get sendButton => 'Отправить';

  @override
  String get successTitle => 'Успешно!';

  @override
  String get successMessage => 'Ваше сообщение отправлено. Мы скоро ответим!';

  @override
  String get okButton => 'Хорошо';

  @override
  String errorSnackbar(Object error) {
    return 'Ошибка: $error';
  }

  @override
  String get premiumLockersPageTitle => 'Премиум Локеры';

  @override
  String get searchHint => 'Поиск премиум локера...';

  @override
  String get retryButton => 'Попробовать снова';

  @override
  String get noPremiumLockers => 'Премиум локеры не найдены';

  @override
  String searchEmpty(Object query) {
    return 'По запросу \"$query\" ничего не найдено';
  }

  @override
  String get showAllPremium => 'Показать все премиум локеры';

  @override
  String get sortByNumber => 'По номеру';

  @override
  String get sortByStatus => 'По статусу';

  @override
  String get sortBySize => 'По размеру';

  @override
  String get sortLabel => 'Сортировка';

  @override
  String get ordersPageTitle => 'Заказы';

  @override
  String get newOrder => 'Новый заказ';

  @override
  String get newOrderShort => 'Новый';

  @override
  String get noOrders => 'Заказов пока нет';

  @override
  String get createFirstOrder => 'Создайте свой первый заказ';

  @override
  String get region => 'Регион';

  @override
  String get number => 'Номер';

  @override
  String get participant => 'Участник';

  @override
  String get offer => 'Предложение';

  @override
  String get remainingTime => 'Оставшееся время';

  @override
  String get status => 'Статус';

  @override
  String get createOrder => 'Новый заказ';

  @override
  String get plateNumber => 'Номер (A000AA)';

  @override
  String get offerAmount => 'Сумма предложения (сум)';

  @override
  String get offerHint => 'Например: 600000';

  @override
  String get fullName => 'Фамилия и имя';

  @override
  String get fullNameHint => 'Введите ваше полное имя';

  @override
  String get phone => 'Номер телефона';

  @override
  String get phoneHint => '+998 90 123-45-67';

  @override
  String get telegram => 'Telegram username';

  @override
  String get telegramHint => '@username';

  @override
  String get checking => 'Проверяется...';

  @override
  String get lockerReserved => 'Этот ящик уже забронирован!';

  @override
  String minPrice(Object price) {
    return 'Минимальная цена: $price';
  }

  @override
  String get cancel => 'Отмена';

  @override
  String get create => 'Создать';

  @override
  String get lockerBusy => 'Ящик занят';

  @override
  String get orderCreated => 'Заказ успешно создан!';

  @override
  String get statusPending => 'Ожидание';

  @override
  String get statusConfirmed => 'Подтверждено';

  @override
  String get statusExpired => 'Срок истек';

  @override
  String get statusRejected => 'Отклонено';

  @override
  String requiredField(Object field) {
    return '$field обязателен';
  }

  @override
  String get invalidAmount => 'Неверная сумма';

  @override
  String amountTooLow(Object minPrice) {
    return 'Сумма должна быть выше $minPrice';
  }

  @override
  String get invalidPhone => 'Введите полный номер телефона';

  @override
  String get selectRegion => 'Регион должен быть выбран';

  @override
  String get lockerPageTitle => 'Ящик';

  @override
  String get noFiles => 'Файлов пока нет';

  @override
  String get uploadFirstFile => 'Загрузите свой первый файл';

  @override
  String get uploadFile => 'Загрузить файл';

  @override
  String get uploading => 'Загружается...';

  @override
  String get opening => 'Открывается...';

  @override
  String get filesUploading => 'Файлы загружаются...';

  @override
  String filesUploaded(Object count) {
    return '$count файлов загружено';
  }

  @override
  String error(Object error) {
    return 'Ошибка: $error';
  }

  @override
  String get fileNotFound => 'Путь к файлу не найден';

  @override
  String get noFilesInCategory => 'В этой категории нет файлов';

  @override
  String get allFiles => 'Все';

  @override
  String get images => 'Изображения';

  @override
  String get documents => 'Документы';

  @override
  String get videos => 'Видео';

  @override
  String get presentations => 'Презентации';

  @override
  String get others => 'Другие';

  @override
  String get gridView => 'Сетка';

  @override
  String get listView => 'Список';

  @override
  String uploadProgress(Object percent) {
    return '$percent%';
  }

  @override
  String fileCount(Object current, Object total) {
    return '$current/$total';
  }

  @override
  String get storageUsed => 'Память';

  @override
  String get upgradeStorage => 'Увеличить память';

  @override
  String get chat => 'Чат';

  @override
  String get statusAvailable => 'Свободен';

  @override
  String get statusOccupied => 'Занят';

  @override
  String get premiumBadge => 'ПРЕМИУМ';

  @override
  String get lockerLabel => 'ящик';

  @override
  String get buyButton => 'Купить';

  @override
  String get enterButton => 'Войти';

  @override
  String get currencySuffix => 'сум';

  @override
  String priceCompact(Object price) {
    return '$priceк';
  }

  @override
  String get landingHeroBadge => 'ПРЕМИУМ БЕЗОПАСНОСТЬ';

  @override
  String get landingHeroTitle => 'Ваша Личная\nЦифровая Библиотека';

  @override
  String get landingHeroDescription => 'SkyBox — система личного облачного хранилища. Без email, номера телефона или OTP подтверждений — доступ из любой точки мира с одним паролем. Ваши файлы защищены шифрованием уровня AES-256.';

  @override
  String get landingFeaturesTitle => 'Что Мы Предлагаем?';

  @override
  String get landingFeaturesSubtitle => 'Безопасно храните ваши файлы с SkyBox и получайте к ним доступ отовсюду';

  @override
  String get landingFeature1Title => 'Конфиденциальная Защита Паролем';

  @override
  String get landingFeature1Description => 'Личный пароль для каждой ячейки. Доступ только вам и тем, кому вы доверяете.';

  @override
  String get landingFeature2Title => 'Все Устройства';

  @override
  String get landingFeature2Description => 'Доступ с телефона, компьютера, планшета - со всех устройств. Через браузер или приложение.';

  @override
  String get landingFeature3Title => 'Безопасное Облачное Хранилище';

  @override
  String get landingFeature3Description => 'Ваши файлы надежно хранятся на облачных серверах. Никогда не теряются и всегда доступны.';

  @override
  String get landingFeature4Title => 'Мгновенный Доступ';

  @override
  String get landingFeature4Description => 'Доступ за секунды с номером ячейки и паролем. Никаких сложных систем не нужно.';

  @override
  String get landingFeature5Title => 'Различные Объемы Хранилища';

  @override
  String get landingFeature5Description => 'Выбирайте от 2ГБ до 1ТБ объема хранилища. Настройте под свои потребности.';

  @override
  String get landingFeature6Title => 'Премиум Номера';

  @override
  String get landingFeature6Description => 'Специальные и запоминающиеся номера ячеек. Подарите их своим друзьям.';

  @override
  String get landingHowItWorksTitle => 'Как Это Работает?';

  @override
  String get landingHowItWorksSubtitle => 'Начните использовать SkyBox за 4 простых шага';

  @override
  String get landingStep1Title => 'Выберите Ячейку';

  @override
  String get landingStep1Description => 'Выберите понравившийся номер из доступных свободных ячеек';

  @override
  String get landingStep2Title => 'Зарегистрируйтесь';

  @override
  String get landingStep2Description => 'Зарегистрируйтесь с именем, номером телефона и надежным паролем';

  @override
  String get landingStep3Title => 'Загрузите Ваши Файлы';

  @override
  String get landingStep3Description => 'Загрузите фотографии, документы и другие файлы в вашу ячейку';

  @override
  String get landingStep4Title => 'Доступ Отовсюду';

  @override
  String get landingStep4Description => 'Доступ с любого устройства с номером ячейки и паролем';

  @override
  String get landingCtaTitle => 'Готовы Начать?';

  @override
  String get landingCtaDescription => 'Получите свою ячейку прямо сейчас и начните безопасно хранить свои файлы';

  @override
  String get landingCtaButton => 'Начать с SkyBox';

  @override
  String get landingFooterTagline => 'Система личных цифровых ячеек';

  @override
  String get landingFooterCopyright => '© 2025 SkyBox. Все права защищены.';

  @override
  String get landingIntegrationTelegramDesc => 'Просматривайте медиафайлы из всех групповых и личных чатов';

  @override
  String get landingIntegrationInstagramDesc => 'Храните посты, сторис и reels видео в одном месте';

  @override
  String get landingIntegrationGmailDesc => 'Легко находите фотографии и файлы из ваших email приложений';

  @override
  String get landingIntegrationICloudDesc => 'Все ваши фотографии с устройств Apple';

  @override
  String get landingIntegrationNotionDesc => 'Синхронизируйте медиа и файлы со страниц Notion';

  @override
  String get landingIntegrationGoogleDriveDesc => 'Синхронизируйте все файлы из Google Drive с SkyBox';

  @override
  String get landingIntegrationDropboxDesc => 'Автоматически загружайте файлы из Dropbox в SkyBox';

  @override
  String get landingIntegrationWhatsAppDesc => 'Сохраняйте фото, видео и документы из чатов WhatsApp';

  @override
  String get landingIntegrationOneDriveDesc => 'Управляйте файлами из Microsoft 365 и OneDrive';

  @override
  String get landingIntegrationSlackDesc => 'Экспортируйте файлы и медиаконтент из каналов Slack';
}
