import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/strings_es.dart';
import 'injection_container.dart';
import 'features/auth/presentation/controllers/auth_controller.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/passwords/presentation/pages/password_list_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Initialize dependencies
  await DependencyInjection.init();

  runApp(const PuntoApp());
}

/// Main application widget.
class PuntoApp extends StatefulWidget {
  const PuntoApp({super.key});

  @override
  State<PuntoApp> createState() => _PuntoAppState();
}

class _PuntoAppState extends State<PuntoApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Auto-lock when app goes to background
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      final authController = Get.find<AuthController>();
      authController.lock();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: StringsEs.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // Follows system preference
      home: const AuthWrapper(),
    );
  }
}

/// Wrapper that shows login or password list based on auth state.
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AuthController>(
      init: Get.find<AuthController>(),
      builder: (controller) {
        return Obx(() {
          if (controller.isAuthenticated) {
            return const PasswordListPage();
          }
          return const LoginPage();
        });
      },
    );
  }
}
