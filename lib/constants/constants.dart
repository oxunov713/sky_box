class Constants {
  static final String anonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImpidXJnbXpjd3NndXh6eGd4cHV6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjMzMTExOTksImV4cCI6MjA3ODg4NzE5OX0.kLbBaMhk6YY71hLXF09Iv6SOx-O6Bf_lyZxfFMV_W8o';

  static final String supabaseUrl = 'https://jburgmzcwsguxzxgxpuz.supabase.co';

  static final List<String> professions = [
    'Dasturchi / IT',
    'Talaba',
    "O'qituvchi",
    'Biznesmen',
    'Dizayner',
    'Bloger',
    'Muhandis',
    'Shifokor',
    'Uy bekasi',
    'Boshqa',
  ];

  // API sozlamalari
  static const int maxRetries = 3;
  static const Duration timeout = Duration(seconds: 30);
  static const Duration rateLimitDelay = Duration(milliseconds: 800);

  // Deep search sozlamalari
  static const int maxFilesToScan = 50;
  static const double searchTemperature = 0.2;
  static const int searchMaxTokens = 200;

  // Cache sozlamalari
  static const Duration cacheExpiry = Duration(hours: 24);
  static const int maxCacheSize = 100;
  }


