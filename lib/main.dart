import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart'; // Added
import 'package:finsight/core/utils/env.dart';
// import 'package:finsight/core/services/connectivity_service.dart';

// // import 'package:finsight/core/services/sync_service.dart';
import 'package:finsight/modules/ai/ai_insight_screen.dart';
import 'package:finsight/modules/analytics/analytics_screen.dart';
import 'package:finsight/modules/budget/budget_screen.dart';
import 'package:finsight/modules/dashboard/dashboard_screen.dart';
import 'package:finsight/modules/settings/settings_screen.dart';
import 'package:finsight/core/services/supabase_service.dart';
import 'package:finsight/core/providers/settings_provider.dart';
import 'package:finsight/core/theme/app_theme.dart';
import 'package:finsight/modules/splash/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Load Environment Variables
  try {
    // On Web, assets are served from assets/ folder
    await dotenv.load(fileName: kIsWeb ? ".env" : ".env");
    // Wait, flutter_dotenv on web actually expects the asset key which is usually '.env'
    // if it's in the root of the assets.
    // However, safest way is to try both or use the one that works.
    // Actually, let's just use '.env' and ensure it's in assets.
  } catch (e) {
    debugPrint("DotEnv Load Error: $e");
  }

  // 2. Initialize Supabase
  try {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      anonKey: Env.supabaseKey,
      debug: kDebugMode,
    );
    // Link the service singleton state
    SupabaseService.instance.markAsInitialized();
  } catch (e) {
    debugPrint("Supabase Init Error: $e");
  }

  runApp(const ProviderScope(child: FinSightApp()));
}

class FinSightApp extends ConsumerStatefulWidget {
  const FinSightApp({super.key});

  @override
  ConsumerState<FinSightApp> createState() => _FinSightAppState();
}

class _FinSightAppState extends ConsumerState<FinSightApp> {
  bool _isDbReady = false;

  @override
  void initState() {
    super.initState();
    _initDb();
  }

  Future<void> _initDb() async {
    // No local database init needed for Supabase-Only
    if (mounted) {
      setState(() {
        _isDbReady = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    if (!_isDbReady) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        themeMode: settings.themeMode,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  "Initializing FinSight...",
                  style: GoogleFonts.inter(color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return MaterialApp(
      title: 'FinSight',
      debugShowCheckedModeBanner: false,
      themeMode: settings.themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}

class MainWrapper extends StatefulWidget {
  const MainWrapper({Key? key}) : super(key: key);

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const AnalyticsScreen(),
    const BudgetScreen(),
    const AIInsightScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.indigoAccent,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pie_chart_outline),
            activeIcon: Icon(Icons.pie_chart),
            label: 'Analytics',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet_outlined),
            activeIcon: Icon(Icons.account_balance_wallet),
            label: 'Budget',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.auto_awesome_outlined),
            activeIcon: Icon(Icons.auto_awesome),
            label: 'FinSight AI',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
