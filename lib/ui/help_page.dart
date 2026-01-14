import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class HelpPage extends StatefulWidget {
  const HelpPage({Key? key}) : super(key: key);

  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  final List<_FAQ> skyboxFaqs = [
    _FAQ(
      question: 'SkyBox nima va qanday ishlaydi?',
      answer:
      'SkyBox - bu bulutli (cloud) fayl saqlash xizmati. Siz o\'zingizga javon (locker) ijaraga olib, unga rasm, video, hujjat va boshqa har qanday fayllarni yuklay olasiz. Javon raqami va parol yordamida istalgan qurilmadan kirish mumkin.',
      icon: Icons.cloud_outlined,
    ),
    _FAQ(
      question: 'Javonni qanday ijaraga olish mumkin?',
      answer:
      'Mavjud javonlar ro\'yxatidan o\'zingizga kerakli hajmdagi javonni tanlang va "Ijaraga olish" tugmasini bosing. To\'liq ism, telefon raqami va kasbingizni kiriting, keyin xavfsizlik uchun o\'zingizga parol o\'rnating. Payme yoki Click orqali to\'lovni amalga oshiring.',
      icon: Icons.shopping_bag_outlined,
    ),
    _FAQ(
      question: 'Javon narxlari qanday belgilanadi?',
      answer:
      'Asosiy narx 5GB uchun 5,000 so\'m. Agar ko\'proq hajm kerak bo\'lsa, istalgan miqdorgacha (10GB, 20GB, 50GB va h.k.) ko\'tarish mumkin - narx ham mos ravishda oshadi. Unique (takrorlanmaydigan) javon raqamlari va premium javonlar (masalan: 111, 777, 123) auksion orqali sotiladi va ularning narxi yuqoriroq.',
      icon: Icons.price_change_outlined,
    ),
    _FAQ(
      question: 'Premium javonlar oddiy javonlardan qanday farq qiladi?',
      answer:
      'Premium javonlar - bu takrorlanuvchi yoki ketma-ket raqamlardan iborat unique javonlar (masalan: 111, 222, 123, 777). Ular auksion orqali sotiladi va esda qolish oson. Funksional jihatdan oddiy javonlardan farq qilmaydi, lekin maxsus raqam egalik his-tuyg\'usini beradi.',
      icon: Icons.star_outlined,
    ),
    _FAQ(
      question: 'Qanday to\'lov usullari qabul qilinadi?',
      answer:
      'Hozircha Payme va Click to\'lov tizimlari orqali to\'lash mumkin. Kelajakda boshqa to\'lov usullari ham qo\'shiladi. To\'lov xavfsiz va tezkor amalga oshiriladi.',
      icon: Icons.payment_outlined,
    ),
    _FAQ(
      question: 'Javonga kirish qanday amalga oshiriladi?',
      answer:
      'Javon raqami va parolni bilish kifoya. Hech qanday ortiqcha ro\'yxatdan o\'tish yoki ilova o\'rnatish shart emas. Istalgan qurilma (telefon, planshet, kompyuter) va istalgan brauzerdagi kirish mumkin. Bir vaqtning o\'zida bir nechta qurilmadan kirish imkoniyati ham mavjud.',
      icon: Icons.login_outlined,
    ),
    _FAQ(
      question: 'Ma\'lumotlarim xavfsizmi?',
      answer:
      'Ha, barcha ma\'lumotlar shifrlangan holda saqlanadi. Parolni faqat siz bilasiz - hatto biz ham uni ko\'ra olmaymiz. Agar parolni unutsangiz, hech kim javonga kira olmaydi. Yaqin kelajakda blockchain texnologiyasiga o\'tish rejalashtirilgan, bu xavfsizlikni yanada oshiradi.',
      icon: Icons.security_outlined,
    ),
    _FAQ(
      question: 'Qanday turdagi fayllarni saqlash mumkin?',
      answer:
      'Istalgan turdagi fayllarni saqlash mumkin: rasm (JPG, PNG, HEIC), video (MP4, MOV, AVI), hujjat (PDF, DOCX, XLSX), audio (MP3, WAV) va boshqa formatlar. Hajm chegarasi faqat javon sig\'imiga bog\'liq.',
      icon: Icons.file_present_outlined,
    ),
    _FAQ(
      question: 'Bitta telefon raqami bilan nechta javon olish mumkin?',
      answer:
      'Bitta telefon raqami egasi faqat bitta javonni bron qilishi mumkin. Bu javonlar chegaralangan va adolatli taqsimlanishi uchun qo\'yilgan cheklov. Agar ko\'proq hajm kerak bo\'lsa, mavjud javon hajmini istalgancha oshirishingiz mumkin.',
      icon: Icons.phone_android_outlined,
    ),
    _FAQ(
      question: 'Ijara muddati qancha?',
      answer:
      'Minimal ijara muddati 1 oy. Siz 1 oy, 3 oy, 6 oy yoki 1 yillik paketlardan birini tanlashingiz mumkin. Muddat tugashidan oldin avtomatik eslatma yuboriladi va uzaytirish imkoniyati beriladi.',
      icon: Icons.calendar_month_outlined,
    ),
    _FAQ(
      question: 'Parolni unutsam nima qilish kerak?',
      answer:
      'Afsuski, xavfsizlik sababli parolni tiklash imkoniyati yo\'q. Hatto biz ham sizning parolingizni ko\'ra olmaymiz. Shuning uchun parolni ishonchli joyda saqlashni tavsiya qilamiz. Agar parolni unutsangiz, yangi javon ijaraga olish kerak bo\'ladi.',
      icon: Icons.lock_reset_outlined,
    ),
    _FAQ(
      question: 'Javon hajmini keyinchalik oshirish mumkinmi?',
      answer:
      'Ha, istalgan vaqtda javon hajmini oshirishingiz mumkin. 5GB dan boshlab istalgan hajmgacha (10GB, 20GB, 50GB, 100GB va undan ko\'p) ko\'tarish mumkin. Narx qo\'shimcha hajmga qarab hisoblanadi va to\'lovni amalga oshirganingizdan so\'ng darhol qo\'llaniladi.',
      icon: Icons.storage_outlined,
    ),
    _FAQ(
      question: 'Javonni bekor qilish va pul qaytarish',
      answer:
      'Ha, istalgan vaqtda javonni bekor qilishingiz mumkin. Agar sizda muammo yoki norozilik bo\'lsa, qolgan kunlar uchun to\'lov qaytariladi (xizmat to\'lovi 10% hisobga olinadi). Bekor qilishdan oldin barcha fayllaringizni yuklab olishni unutmang.',
      icon: Icons.cancel_outlined,
    ),
    _FAQ(
      question: 'Bir nechta qurilmadan kirish mumkinmi?',
      answer:
      'Ha, bir vaqtning o\'zida istalgan miqdordagi qurilmalardan (telefon, kompyuter, planshet) javonga kirish mumkin. Sizga faqat javon raqami va parol kerak. Bu oila a\'zolari yoki jamoangiz bilan fayllar almashish uchun juda qulay.',
      icon: Icons.devices_outlined,
    ),
    _FAQ(
      question: 'Blockchain texnologiyasi nima beradi?',
      answer:
      'Yaqin kelajakda blockchain texnologiyasiga o\'tamiz. Bu sizning ma\'lumotlaringiz yanada xavfsiz, o\'zgarmas va decentrallashgan tarzda saqlanishini ta\'minlaydi. Hech kim, hatto tizim ma\'murlari ham sizning fayllaringizga ruxsatsiz kira olmaydi.',
      icon: Icons.link_outlined,
    ),
    _FAQ(
      question: 'Qo\'llab-quvvatlash xizmati bormi?',
      answer:
      'Ha, bizning support jamoamiz har doim yordam berishga tayyor. Telegram, telefon yoki email orqali murojaat qilishingiz mumkin. Texnik muammolar, savol-javoblar yoki takliflar uchun biz bilan bog\'laning.',
      icon: Icons.support_agent_outlined,
    ),
    _FAQ(
      question: 'Fayllarimni boshqalar ko\'ra oladimi?',
      answer:
      'Yo\'q, faqat siz ko\'ra olasiz. Barcha fayllar sizning parolingiz bilan himoyalangan. Agar javon raqami va parolni biror kishiga bermasangiz, hech kim sizning fayllaringizga kira olmaydi. Maxfiylik bizning birinchi ustuvorligimiz.',
      icon: Icons.visibility_off_outlined,
    ),
    _FAQ(
      question: 'Backup va zaxira nusxalar bormi?',
      answer:
      'Ha, barcha fayllaringiz bulutda bir nechta serverlarda zaxiralanadi. Server nosozligi yoki texnik muammolar bo\'lsa ham, sizning ma\'lumotlaringiz xavfsiz saqlanadi va yo\'qolmaydi. Avtomatik backup tizimi doimo ishlaydi.',
      icon: Icons.backup_outlined,
    ),
    _FAQ(
      question: 'Internet tezligi yuklash tezligiga ta\'sir qiladimi?',
      answer:
      'Ha, yuklash va yuklab olish tezligi sizning internet tezligingizga bog\'liq. Lekin bizning serverlarimiz yuqori tezlikni ta\'minlaydi. Yaxshi internet ulanishi bilan katta fayllar ham tez yuklanadi.',
      icon: Icons.speed_outlined,
    ),
    _FAQ(
      question: 'Mobil ilova bormi?',
      answer:
      'Ha albatta SkyBoxni App Store,Play Marketdan yuklab olishingiz mumkin.',
      icon: Icons.phone_iphone_outlined,
    ),
  ];

  final List<_ContactInfo> _contacts = [
    _ContactInfo(
      icon: Icons.phone_rounded,
      title: 'Telefon',
      value: '+998 50 002 07 13',
      color: AppColors.success,
    ),
    _ContactInfo(
      icon: Icons.email_rounded,
      title: 'Email',
      value: 'aoxunov713@gmail.com',
      color: AppColors.accent,
    ),

    _ContactInfo(
      icon: Icons.access_time_rounded,
      title: 'Ish vaqti',
      value: '24/7 Onlayn qo\'llab-quvvatlash',
      color: AppColors.warning,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 600;
    final isTablet = size.width >= 600 && size.width < 1024;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(theme, isMobile),
            SizedBox(height: isMobile ? 20 : 32),

            // Contact cards
            _buildContactSection(theme, isMobile, isTablet),
            SizedBox(height: isMobile ? 24 : 32),

            // FAQs
            _buildFAQSection(theme, isMobile),
            SizedBox(height: isMobile ? 24 : 32),


          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: AppColors.accentGradient,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withOpacity(0.4),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Icon(
                Icons.support_agent_rounded,
                color: Colors.white,
                size: isMobile ? 24 : 28,
              ),
            ),
            SizedBox(width: isMobile ? 12 : 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Yordam Markazi',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontSize: isMobile ? 24 : 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: isMobile ? 4 : 8),
                  Text(
                    'Biz sizga yordam berishga tayyormiz',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: AppColors.textMuted,
                      fontSize: isMobile ? 14 : 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildContactSection(ThemeData theme, bool isMobile, bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bog\'lanish',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: isMobile ? 18 : 20,
          ),
        ),
        SizedBox(height: isMobile ? 12 : 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isMobile ? 1 : (isTablet ? 2 : 4),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: isMobile ? 3 : 2,
          ),
          itemCount: _contacts.length,
          itemBuilder: (context, index) {
            final contact = _contacts[index];
            return _buildContactCard(contact, theme, isMobile);
          },
        ),
      ],
    );
  }

  Widget _buildContactCard(
    _ContactInfo contact,
    ThemeData theme,
    bool isMobile,
  ) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            contact.color.withOpacity(0.1),
            contact.color.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: contact.color.withOpacity(0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: contact.color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              contact.icon,
              color: contact.color,
              size: isMobile ? 20 : 24,
            ),
          ),
          SizedBox(width: isMobile ? 12 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  contact.title,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                    fontSize: isMobile ? 11 : 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  contact.value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: isMobile ? 13 : 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQSection(ThemeData theme, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ko\'p So\'raladigan Savollar',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: isMobile ? 18 : 20,
          ),
        ),
        SizedBox(height: isMobile ? 12 : 16),
        ...skyboxFaqs.map((faq) => _buildFAQItem(faq, theme, isMobile)).toList(),
      ],
    );
  }

  Widget _buildFAQItem(_FAQ faq, ThemeData theme, bool isMobile) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              faq.icon,
              color: AppColors.accent,
              size: isMobile ? 18 : 20,
            ),
          ),
          title: Text(
            faq.question,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: isMobile ? 14 : 15,
            ),
          ),
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 56 : 72,
                0,
                isMobile ? 16 : 24,
                isMobile ? 16 : 20,
              ),
              child: Text(
                faq.answer,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                  height: 1.6,
                  fontSize: isMobile ? 13 : 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }




}

class _FAQ {
  final String question;
  final String answer;
  final IconData icon;

  _FAQ({required this.question, required this.answer, required this.icon});
}

class _ContactInfo {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  _ContactInfo({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });
}
