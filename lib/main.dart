import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/di/service_locator.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/admin_dashboard.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view_model/service_cubit.dart';
import 'package:motory_project/core/theme/theme_cubit.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/features/feat_authentication/presentation/view/login_screen.dart';
import 'package:motory_project/features/feat_authentication/presentation/view_model/login_cubit.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view/customer_dashboard.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view/personal_information_screen.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit.dart';
import 'package:motory_project/features/feat_notification/data/cloud_messaging.dart';
import 'package:motory_project/features/feature_reset_password/presentation/view/password_restoring.dart';
import 'package:motory_project/features/feature_reset_password/presentation/view_model/reset_cubit.dart';
import 'package:motory_project/features/register_feature/presentation/view/sign_up_screen.dart';
import 'package:motory_project/features/feat_splash_screen_opoarding_icon_logo/onboarding.dart';
import 'package:motory_project/features/feat_tech_screens/presentation/view/technician_screen.dart';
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

  String route = prefs.getString('last_route') ?? '/onboarding';
  final currentUser = FirebaseAuth.instance.currentUser;

  const validRoutes = [
    '/onboarding',
    '/login',
    '/signup',
    '/forget_password',
    '/customer',
    '/tech',
    '/admin',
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

  runApp(MyApp(initialRoute: route, initialThemeIsLight: initialThemeIsLight));
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  final bool initialThemeIsLight;

  MyApp({
    super.key,
    required this.initialRoute,
    required this.initialThemeIsLight,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(
          create: (_) {
            final cubit = ThemeCubit(initialThemeIsLight);
            cubit.loadFromPrefs();
            return cubit;
          },
        ),
        BlocProvider<LoginCupit>(create: (_) => getIt<LoginCupit>()),
        BlocProvider<OrderCubit>(create: (_) => getIt<OrderCubit>()),
        BlocProvider<RegisterCubit>(create: (_) => getIt<RegisterCubit>()),
        BlocProvider<ServiceCubit>(create: (_) => getIt<ServiceCubit>()),
      ],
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
              selectedItemColor: AppThemeDark.pink,
              unselectedItemColor: Colors.grey,
            ),
          );

          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: theme,
            initialRoute: initialRoute,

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
              '/personal_info': (_) => const PersonalInformationScreen(),
            },
          );
        },
      ),
    );
  }
}
