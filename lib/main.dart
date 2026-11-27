import 'package:app_links/app_links.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/constant/user_roles.dart';
import 'package:motory_project/core/di/service_locator.dart';
import 'package:motory_project/core/localization/app_localizations.dart';
import 'package:motory_project/core/localization/locale_cubit.dart';
import 'package:motory_project/core/theme/theme_cubit.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/admin_dashboard.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view_model/service_cubit.dart';
import 'package:motory_project/features/feat_authentication/presentation/view/banned_screen.dart';
import 'package:motory_project/features/feat_authentication/presentation/view/login_screen.dart';
import 'package:motory_project/features/feat_authentication/presentation/view_model/login_cubit.dart';
import 'package:motory_project/features/feat_authentication/presentation/view_model/login_cubit_states.dart';
import 'package:motory_project/features/feat_chatting/presentation/model_view/chatting_cubit.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/view/cart_screen.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view/customer_dashboard.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view/personal_information_screen.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view/vehicle_selection_screen.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/view_model/add_to_cart_cubit.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit.dart';
import 'package:motory_project/features/feat_customer_service_screens/presentation/model_view/tickets_cubit.dart';
import 'package:motory_project/features/feat_customer_service_screens/presentation/view/cs_dashboard.dart';
import 'package:motory_project/features/feat_notification/data/cloud_messaging.dart';
import 'package:motory_project/features/feat_payment/presentation/view_model/payment_cubit.dart';
import 'package:motory_project/features/feat_payment/presentation/view/payment_result_screen.dart';
import 'package:motory_project/features/feat_splash_screen_opoarding_icon_logo/onboarding.dart';
import 'package:motory_project/features/feat_tech_screens/presentation/view/technician_screen.dart';
import 'package:motory_project/features/roadside_assistance/presentation/view/roadside_admin_screens.dart';
import 'package:motory_project/features/roadside_assistance/presentation/view/roadside_worker_screens.dart';
import 'package:motory_project/features/roadside_assistance/presentation/view_model/roadside_cubit.dart';
import 'package:motory_project/features/roadside_assistance/presentation/widgets/roadside_role_route_guard.dart';
import 'package:motory_project/features/feature_reset_password/presentation/view/password_restoring.dart';
import 'package:motory_project/features/feature_reset_password/presentation/view_model/reset_cubit.dart';
import 'package:motory_project/features/register_feature/presentation/view/sign_up_screen.dart';
import 'package:motory_project/features/register_feature/presentation/view/verification_email_screen.dart';
import 'package:motory_project/features/register_feature/presentation/view_model/register_cubit.dart';
import 'package:motory_project/firebase_options.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  configureDepencies();
  await getIt<CloudMessaging>().initialize();

  final prefs = await SharedPreferences.getInstance();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  final initialThemeIsLight = prefs.getBool('is_light_theme') ?? false;
  AppThemeDark.isLight = initialThemeIsLight;

  final initialLanguageCode = prefs.getString('selected_language_code') ?? 'en';

  String route = prefs.getString('last_route') ?? '/onboarding';
  final currentUser = FirebaseAuth.instance.currentUser;

  const validRoutes = [
    '/onboarding',
    '/login',
    '/banned',
    '/signup',
    '/forget_password',
    '/customer',
    '/tech',
    '/admin',
    '/customer_service',
    '/roadside-admin',
    '/roadside-worker',
  ];

  if (!validRoutes.contains(route)) {
    route = '/onboarding';
  }

  if (currentUser == null &&
      route != '/onboarding' &&
      route != '/login' &&
      route != '/signup' &&
      route != '/forget_password') {
    route = '/login';
  }

  runApp(
    MyApp(
      initialRoute: route,
      initialThemeIsLight: initialThemeIsLight,
      initialLanguageCode: initialLanguageCode,
    ),
  );
}

class MyApp extends StatefulWidget {
  final String initialRoute;
  final bool initialThemeIsLight;
  final String initialLanguageCode;

  const MyApp({
    super.key,
    required this.initialRoute,
    required this.initialThemeIsLight,
    this.initialLanguageCode = 'en',
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppLinks _appLinks;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    initDeepLinks();
  }

  Future<void> initDeepLinks() async {
    _appLinks = AppLinks();

    // التعامل مع الرابط لو التطبيق مفتوح أصلاً في الخلفية
    _appLinks.uriLinkStream.listen((uri) {
      handleUri(uri);
    });

    // التعامل مع الرابط لو التطبيق كان مقفول وفتح بسبب الـ Deep Link
    final initialUri = await _appLinks.getInitialLink();
    if (initialUri != null) {
      handleUri(initialUri);
    }
  }

  void handleUri(Uri uri) {
    if (uri.scheme != 'carstyle' || uri.host != 'payment-result') return;
    final orderId = uri.queryParameters['orderId'];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigatorKey.currentState?.pushNamed(
        '/payment-result',
        arguments: orderId,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(
          create: (_) {
            final cubit = ThemeCubit(widget.initialThemeIsLight);
            cubit.loadFromPrefs();
            return cubit;
          },
        ),
        BlocProvider<LocaleCubit>(
          create: (_) => LocaleCubit(Locale(widget.initialLanguageCode)),
        ),
        BlocProvider<CartCubit>(create: (_) => getIt<CartCubit>()),
        BlocProvider<LoginCupit>(create: (_) => getIt<LoginCupit>()),
        BlocProvider<OrderCubit>(create: (_) => getIt<OrderCubit>()),
        BlocProvider<RegisterCubit>(create: (_) => getIt<RegisterCubit>()),
        BlocProvider<ServiceCubit>(create: (_) => getIt<ServiceCubit>()),
        BlocProvider<TicketsCubit>(create: (_) => getIt<TicketsCubit>()),
        BlocProvider<ChattingCubit>(create: (_) => getIt<ChattingCubit>()),
        BlocProvider<PaymentCubit>(create: (_) => getIt<PaymentCubit>()),
        BlocProvider<RoadsideCubit>(create: (_) => getIt<RoadsideCubit>()),
      ],
      child: BlocListener<LoginCupit, LoginStates>(
        listener: (context, state) {
          if (state is LoginBanned) {
            Navigator.of(context).pushNamedAndRemoveUntil(
              '/banned',
              (route) => false,
              arguments: state.reason,
            );
          }
        },
        child: BlocBuilder<ThemeCubit, bool>(
          builder: (context, isLight) {
            // keep AppThemeDark in sync
            AppThemeDark.isLight = isLight;

            final primaryColor = AppThemeDark.primaryColor;
            final textColor = AppThemeDark.textColor;
            final itemColor = AppThemeDark.itemColor;

            final theme = ThemeData(
              brightness: isLight ? Brightness.light : Brightness.dark,
              scaffoldBackgroundColor: AppThemeDark.primaryColor,
              textTheme: ThemeData().textTheme.apply(
                bodyColor: textColor,
                displayColor: textColor,
              ),
              appBarTheme: AppBarTheme(
                backgroundColor: primaryColor,
                elevation: 0,
                titleTextStyle: TextStyle(
                  color: textColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                iconTheme: IconThemeData(color: textColor),
              ),
              cardColor: itemColor,
              bottomNavigationBarTheme: BottomNavigationBarThemeData(
                backgroundColor: primaryColor,
                selectedItemColor: AppThemeDark.focusAndButtonColor,
                unselectedItemColor: Colors.grey,
              ),
            );

            return BlocBuilder<LocaleCubit, Locale>(
              builder: (context, locale) {
                return MaterialApp(
                  navigatorKey: _navigatorKey,
                  debugShowCheckedModeBanner: false,
                  theme: theme,
                  locale: locale,
                  supportedLocales: const [Locale('en'), Locale('ar')],
                  localizationsDelegates: const [
                    AppLocalizations.delegate,
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                  ],
                  initialRoute: widget.initialRoute,
                  onGenerateRoute: (settings) {
                    if (settings.name == '/banned') {
                      final reason =
                          settings.arguments as String? ??
                          'Your account has been banned.';
                      return MaterialPageRoute(
                        builder: (_) => BannedScreen(reason: reason),
                      );
                    }
                    if (settings.name == '/payment-result') {
                      return MaterialPageRoute(
                        builder: (_) => PaymentResultScreen(
                          orderId: settings.arguments as String?,
                        ),
                      );
                    }
                    if (settings.name == '/verify_email') {
                      return MaterialPageRoute(
                        builder: (_) => VerificationEmailScreen(
                          email: settings.arguments as String? ?? '',
                        ),
                      );
                    }
                    return null;
                  },
                  routes: {
                    '/onboarding': (_) => const Onboarding(),
                    '/login': (_) => const LoginScreen(),
                    '/signup': (_) => const SignUpScreen(),
                    '/forget_password': (_) => BlocProvider<ResetCubit>(
                      create: (_) => getIt<ResetCubit>(),
                      child: const ForgetPasswordScreen(),
                    ),
                    '/customer': (_) => const CustomerDashboard(),
                    '/tech': (_) => const TechnicianScreen(),
                    '/admin': (_) => const AdminDashboard(),
                    '/customer_service': (_) => const CSDashboard(),
                    '/roadside-admin': (_) => RoadsideRoleRouteGuard(
                      requiredRole: UserRoles.admin,
                      child: const RoadsideAdminScreens(),
                    ),
                    '/roadside-worker': (_) => RoadsideRoleRouteGuard(
                      requiredRole: UserRoles.roadsideWorker,
                      child: const RoadsideWorkerHomeScreen(),
                    ),
                    '/personal_info': (_) => const PersonalInformationScreen(),
                    '/cart': (_) => const CartScreen(),
                    '/customer-vehicles': (_) => const VehicleSelectionScreen(),
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
