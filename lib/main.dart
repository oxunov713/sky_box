import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';
import 'app.dart';
import 'constants/constants.dart';
import 'l10n/app_localizations.dart';
import 'services/locker_realtime_service.dart';
import 'services/supabase_api_service.dart';

// Global instance'lar (yoki GetIt/Provider ishlatishingiz mumkin)
late final SupabaseApiService apiService;
late final LockerRealtimeService realtimeService;



Future<void> initServices() async {
  setUrlStrategy(PathUrlStrategy());
  await Supabase.initialize(
    url: Constants.supabaseUrl,
    anonKey: Constants.anonKey,
  );
  final supabase = Supabase.instance.client;

  // Service'larni yaratish
  apiService = SupabaseApiService(supabase);
  realtimeService = LockerRealtimeService(supabase);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kReleaseMode) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }
  await initServices();

  runApp(SkyboxApp(apiService: apiService, realtimeService: realtimeService));
}
