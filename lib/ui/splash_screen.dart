import 'package:material_ui/material_ui.dart';

import 'theme.dart';

const startupScreenDuration = Duration(milliseconds: 900);

class StartupScreen extends StatelessWidget {
  const StartupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey('startup-screen'),
      backgroundColor: background,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                image: true,
                label: 'Grain Stock logo',
                child: Image.asset(
                  'assets/brand/grain_stock_icon.png',
                  key: const ValueKey('startup-logo'),
                  width: 132,
                  height: 132,
                  filterQuality: FilterQuality.high,
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Grain Stock',
                style: TextStyle(
                  color: ink,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'SIMULATED GRAIN MARKET',
                style: TextStyle(
                  color: amber,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 30),
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  semanticsLabel: 'Loading Grain Stock',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
