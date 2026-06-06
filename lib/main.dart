import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:hirehub/screens/job_dashboard_screen.dart';
import 'package:hirehub/screens/bookmarked_jobs_screen.dart';
import 'package:hirehub/theme/app_theme.dart';

import 'controllers/job_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'HireHub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      initialRoute: AppRoutes.dashboard,
      getPages: AppRoutes.pages,
      home: const JobDashboardScreen(),

      initialBinding: AppBindings(),

    );
  }
}

class AppBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<JobController>(() => JobController(), fenix: true);
  }
}

class AppRoutes {
  static const String dashboard = '/';
  static const String detail    = '/detail';
  static const String bookmarks = '/bookmarks';

  static final List<GetPage> pages = [
    GetPage(
      name: dashboard,
      page: () => const JobDashboardScreen(),
      binding: AppBindings(),
    ),
    GetPage(
      name: bookmarks,
      page: () => const BookmarkedJobsScreen(),
      binding: AppBindings(),
    ),
  ];
}
