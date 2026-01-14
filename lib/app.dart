import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:skybox/cubits/orders_cubit.dart';
import 'package:skybox/cubits/register_cubit.dart';
import 'package:skybox/services/orders_api_service.dart';
import 'package:skybox/services/payment_repository.dart';
import 'package:skybox/services/payment_service.dart';
import 'package:skybox/services/storage_plan_service.dart';
import 'package:skybox/services/supabase_api_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'cubits/files_cubit.dart';
import 'cubits/locker_cubit.dart';
import 'cubits/locker_list_cubit.dart';
import 'cubits/locale_cubit.dart';
import 'cubits/storage_upgrade_cubit.dart';

import 'go_router.dart';
import 'l10n/app_localizations.dart';
import 'services/locker_realtime_service.dart';
import 'utils/app_theme.dart';

class SkyboxApp extends StatefulWidget {
  final LockerRealtimeService realtimeService;
  final SupabaseApiService apiService;

  const SkyboxApp({
    Key? key,
    required this.realtimeService,
    required this.apiService,
  }) : super(key: key);

  @override
  State<SkyboxApp> createState() => _SkyboxAppState();
}

class _SkyboxAppState extends State<SkyboxApp> {
  @override
  void dispose() {
    widget.realtimeService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final apiService = widget.apiService;
    final ordersApiService = OrdersApiService();
    final client = Supabase.instance.client;

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<SupabaseApiService>(create: (_) => apiService),
      ],
      child: MultiBlocProvider(
        providers: [
          RepositoryProvider(create: (context) => PaymentRepository(client)),
          RepositoryProvider(create: (context) => StoragePlanService(client)),
          // Localization Cubit - eng birinchi bo'lishi kerak
          BlocProvider<LocaleCubit>(create: (context) => LocaleCubit()),
          BlocProvider<LockerListCubit>(
            create: (context) =>
                LockerListCubit(apiService, widget.realtimeService)
                  ..loadNonPremiumLockers(),
          ),
          BlocProvider<LockerCubit>(
            create: (context) => LockerCubit(apiService),
          ),

          BlocProvider(
            create: (context) => RegisterCubit(
              apiService: context.read<SupabaseApiService>(),
              paymentRepository: context.read<PaymentRepository>(),
              supabaseClient: client,
            ),
          ),
          BlocProvider<FilesCubit>(create: (context) => FilesCubit(apiService)),
          BlocProvider<OrdersCubit>(
            create: (context) => OrdersCubit(ordersApiService),
          ),
          BlocProvider<CreateOrderCubit>(
            create: (context) => CreateOrderCubit(ordersApiService),
          ),
          BlocProvider<MinimumPriceCubit>(
            create: (context) => MinimumPriceCubit(ordersApiService),
          ),
        ],
        child: BlocBuilder<LocaleCubit, Locale>(
          builder: (context, locale) {
            return MaterialApp.router(
              title: 'Skybox - bulutli javon xizmati',
              debugShowCheckedModeBanner: false,

              // Localization setup
              locale: locale,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [
                Locale('uz'),
                Locale('ru'),
                Locale('en'),
              ],

              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: ThemeMode.dark,
              routerConfig: router,
            );
          },
        ),
      ),
    );
  }
}
