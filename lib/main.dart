import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'controllers/fall_controller.dart';
import 'core/theme/app_theme.dart';
import 'core/supabase_config.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    publishableKey: SupabaseConfig.supabasePublishableKey,
  );

  runApp(const RescateAndinoApp());
}

class RescateAndinoApp extends StatefulWidget {
  const RescateAndinoApp({super.key});

  @override
  State<RescateAndinoApp> createState() => _RescateAndinoAppState();
}

class _RescateAndinoAppState extends State<RescateAndinoApp> {
  late final FallController controller;

  @override
  void initState() {
    super.initState();
    controller = FallController();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rescate Andino',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: HomeScreen(controller: controller),
    );
  }
}
