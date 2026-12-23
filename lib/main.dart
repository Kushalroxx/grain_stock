import 'package:material_ui/material_ui.dart';

import 'app_controller.dart';
import 'data/key_value_store.dart';
import 'data/state_repository.dart';
import 'domain/clock.dart';
import 'domain/pricing.dart';
import 'ui/app_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final clock = const SystemClock();
  final random = MathRandomSource();
  final repository = StateRepository(
    store: createPlatformKeyValueStore(),
    clock: clock,
    random: random,
  );
  final controller = GrainStockController(repository: repository, clock: clock);
  runApp(GrainStockApp(controller: controller));
}

class GrainStockApp extends StatefulWidget {
  final GrainStockController controller;

  const GrainStockApp({super.key, required this.controller});

  @override
  State<GrainStockApp> createState() => _GrainStockAppState();
}

class _GrainStockAppState extends State<GrainStockApp> {
  @override
  void dispose() {
    widget.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GrainStock',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: const Color(0xFF2E7D32)),
      ),
      home: AppShell(controller: widget.controller),
    );
  }
}
