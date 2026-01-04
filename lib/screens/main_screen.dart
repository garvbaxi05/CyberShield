import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:local_auth/local_auth.dart';

import '../providers/lock_provider.dart';
import 'dashboard_screen.dart';
import 'vault_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with WidgetsBindingObserver {
  bool showVault = false;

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

  /// 🔐 Handle app lifecycle safely
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      final lockProvider = context.read<LockProvider>();

      // 🚫 DO NOT exit vault during biometric authentication
      if (lockProvider.isAuthenticating) return;

      lockProvider.lock();
      setState(() {
        showVault = false;
      });
    }
  }

  /// 🔐 Authenticate & open vault
  Future<void> openVault() async {
    final lockProvider = context.read<LockProvider>();
    lockProvider.startAuth();

    final auth = LocalAuthentication();
    final success = await auth.authenticate(
      localizedReason: 'Authenticate to access Secure Vault',
      options: const AuthenticationOptions(biometricOnly: false),
    );

    lockProvider.endAuth();

    if (!mounted) return;

    if (success) {
      lockProvider.unlock();
      setState(() {
        showVault = true;
      });
    }
  }

  /// 🚪 Lock and exit vault manually
  void exitVault() {
    final lockProvider = context.read<LockProvider>();
    lockProvider.lock();
    setState(() {
      showVault = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lockProvider = context.watch<LockProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text("CyberShield")),
      body: showVault && !lockProvider.locked
          ? VaultScreen(
              onExitVault: exitVault,
            )
          : DashboardScreen(
              onOpenVault: openVault,
            ),
    );
  }
}
