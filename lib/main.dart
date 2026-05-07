import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_router.dart';
import 'services/hive_service.dart';
import 'services/connectivity_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.initialize();
  await ConnectivityService().initialize();

  runApp(
    const ProviderScope(
      child: SmartResumeApp(),
    ),
  );
}

class SmartResumeApp extends ConsumerWidget {
  const SmartResumeApp({super.key});

  // iPhone 14 dimensions
  static const double _phoneWidth = 390;
  static const double _phoneHeight = 844;
  static const double _frameRadius = 40;
  static const double _framePad = 10;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Smart Resume Builder',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: AppRouter.router,
      // The builder wraps every route in the phone frame
      builder: (context, child) {
        return Scaffold(
          backgroundColor: const Color(0xFF0A0A0F),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Phone shell
                Container(
                  width: _phoneWidth + _framePad * 2,
                  height: _phoneHeight + _framePad * 2,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C1C1E),
                    borderRadius: BorderRadius.circular(_frameRadius),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.7),
                        blurRadius: 70,
                        spreadRadius: 8,
                        offset: const Offset(0, 24),
                      ),
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.04),
                        blurRadius: 1,
                        spreadRadius: 1,
                      ),
                    ],
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                      width: 1.2,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius:
                        BorderRadius.circular(_frameRadius - _framePad),
                    child: SizedBox(
                      width: _phoneWidth,
                      height: _phoneHeight,
                      child: MediaQuery(
                        // Tell Flutter widgets to use mobile-sized media queries
                        data: MediaQuery.of(context).copyWith(
                          size: const Size(_phoneWidth, _phoneHeight),
                          padding: const EdgeInsets.only(top: 44, bottom: 34),
                        ),
                        child: child ?? const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Smart Resume Builder  ·  iPhone 14  390×844',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.3),
                    fontSize: 11,
                    fontFamily: 'monospace',
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
