import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:device_info_plus/device_info_plus.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback onOpenVault;

  const DashboardScreen({
    super.key,
    required this.onOpenVault,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String device = "Loading...";
  String os = "Loading...";
  String ip = "Fetching...";

  final tips = [
    "Avoid public Wi-Fi for banking and payments",
    "Enable two-factor authentication everywhere",
    "Keep your OS and apps up to date",
    "Use unique passwords for every service",
    "Review app permissions regularly",
    "Disable Bluetooth when not in use",
    "Never click unknown or shortened links",
    "Install apps only from trusted sources",
  ];

  @override
  void initState() {
    super.initState();
    loadDeviceInfo();
    fetchIP();
  }

  Future<void> loadDeviceInfo() async {
    final android = await DeviceInfoPlugin().androidInfo;
    if (!mounted) return;
    setState(() {
      device = android.model;
      os = "Android ${android.version.release}";
    });
  }

  Future<void> fetchIP() async {
    try {
      final res = await http
          .get(Uri.parse("https://api.ipify.org?format=json"))
          .timeout(const Duration(seconds: 5));
      if (!mounted) return;
      setState(() => ip = jsonDecode(res.body)['ip']);
    } catch (_) {
      if (!mounted) return;
      setState(() => ip = "Unavailable");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        /// 📊 DASHBOARD CONTENT
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              /// 📱 DEVICE INFO (UNCHANGED)
              gradientCard(
                title: "📱 Device Info",
                value: "$device\n$os",
                colors: const [
                  Color(0xFF6A11CB),
                  Color(0xFF2575FC),
                ],
              ),

              /// 🌐 PUBLIC IP (REVERTED COLOR)
              gradientCard(
                title: "🌐 Public IP",
                value: ip,
                colors: const [
                  Color(0xFF141E30),
                  Color(0xFF243B55),
                ],
              ),

              const SizedBox(height: 20),

              /// 🛡 SECURITY TIPS (REVERTED UI)
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF141E30),
                      Color(0xFF243B55),
                    ],
                  ),
                ),
                child: Theme(
                  data: Theme.of(context).copyWith(
                    dividerColor: Colors.transparent,
                  ),
                  child: ExpansionTile(
                    leading: const Icon(
                      Icons.security,
                      color: Colors.cyanAccent,
                    ),
                    title: const Text(
                      "Security Tips",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    children: tips
                        .map(
                          (tip) => ListTile(
                            leading: const Icon(
                              Icons.check,
                              color: Colors.greenAccent,
                            ),
                            title: Text(
                              tip,
                              style: const TextStyle(
                                color: Colors.white70,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ],
          ),
        ),

        /// 🔐 OPEN SECURE VAULT BUTTON (BOTTOM – UNCHANGED)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF00C6FF),
                  Color(0xFF0072FF),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.blueAccent.withOpacity(0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: widget.onOpenVault,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 18),
                child: Center(
                  child: Text(
                    "Open Secure Vault",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 🔥 GRADIENT CARD (ORIGINAL)
  Widget gradientCard({
    required String title,
    required String value,
    required List<Color> colors,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white70,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
