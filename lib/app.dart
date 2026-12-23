import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'presentation/screens.dart';
import 'state/grain_store.dart';

class GrainStockApp extends StatefulWidget {
  const GrainStockApp({super.key});

  @override
  State<GrainStockApp> createState() => _GrainStockAppState();
}

class _GrainStockAppState extends State<GrainStockApp>
    with WidgetsBindingObserver {
  final GrainStore _store = GrainStore();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_store.initialize());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _store.resumeMarket();
    } else {
      _store.pauseMarket();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) => MaterialApp(
        title: 'Grain Stock',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF5F7F5),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF176B43),
            primary: const Color(0xFF176B43),
            surface: Colors.white,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFF5F7F5),
            surfaceTintColor: Colors.transparent,
            elevation: 0,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xFFF5F7F5),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: Color(0xFFE9EEE9)),
            ),
          ),
        ),
        home: _store.initialized
            ? GrainStockShell(store: _store)
            : const _LoadingScreen(),
      ),
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Color(0xFF176B43),
    body: SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/grainstock_icon_foreground.png',
              width: 96,
              height: 96,
            ),
            SizedBox(height: 18),
            Text(
              'Grain Stock',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: .2,
              ),
            ),
            SizedBox(height: 24),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                color: Colors.white70,
                strokeWidth: 2,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
