import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:local_auth/local_auth.dart';
import 'package:provider/provider.dart';

import '../providers/lock_provider.dart';
import '../utils/encryption_helper.dart';

class VaultContent extends StatefulWidget {
  const VaultContent({super.key});

  @override
  State<VaultContent> createState() => _VaultContentState();
}

class _VaultContentState extends State<VaultContent>
    with TickerProviderStateMixin {
  final box = Hive.box('vault');
  final auth = LocalAuthentication();
  final Set<int> revealedIndexes = {};

  Future<void> revealItem(int index) async {
    final lockProvider = context.read<LockProvider>();
    lockProvider.startAuth();

    final success = await auth.authenticate(
      localizedReason: 'Authenticate to reveal secret',
      options: const AuthenticationOptions(biometricOnly: false),
    );

    lockProvider.endAuth();

    if (!mounted) return;
    if (success) {
      setState(() {
        revealedIndexes.add(index);
      });
    }
  }

  void openAddSheet() {
    final titleCtrl = TextEditingController();
    final secretCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          decoration: const BoxDecoration(
            color: Color(0xFF10131A),
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(26),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Add Secret Note",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: titleCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: _inputStyle("Title"),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: secretCtrl,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration: _inputStyle("Secret"),
              ),
              const SizedBox(height: 20),
              _gradientButton(
                text: "Save Secret",
                onTap: () {
                  if (titleCtrl.text.isEmpty ||
                      secretCtrl.text.isEmpty) return;

                  box.add({
                    "title": titleCtrl.text,
                    "secret":
                        EncryptionHelper.encryptText(secretCtrl.text),
                  });

                  Navigator.pop(context);
                  setState(() {});
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        /// ➕ ADD SECRET BUTTON
        Padding(
          padding: const EdgeInsets.all(16),
          child: _gradientButton(
            text: "Add a Secret Note",
            icon: Icons.add,
            onTap: openAddSheet,
          ),
        ),

        /// 🔐 VAULT LIST
        Expanded(
          child: ListView.builder(
            itemCount: box.length,
            padding: const EdgeInsets.only(bottom: 24),
            itemBuilder: (_, i) {
              final item = box.getAt(i);
              final title = item["title"];
              final encrypted = item["secret"];
              final revealed = revealedIndexes.contains(i);
              final decrypted =
                  EncryptionHelper.decryptText(encrypted);

              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: revealed
                        ? const [
                            Color(0xFF1D2B64),
                            Color(0xFF3F5EFB),
                          ]
                        : const [
                            Color(0xFF141E30),
                            Color(0xFF243B55),
                          ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// 📄 TEXT CONTENT (TOP-ALIGNED)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 10),
                            AnimatedSwitcher(
                              duration:
                                  const Duration(milliseconds: 250),
                              child: Text(
                                revealed ? decrypted : encrypted,
                                key: ValueKey(revealed),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      /// 🔘 ACTION ICONS
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (revealed)
                            IconButton(
                              icon: const Icon(
                                Icons.copy,
                                color: Colors.greenAccent,
                              ),
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(text: decrypted),
                                );
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  const SnackBar(
                                    backgroundColor: Colors.black87,
                                    content: Text(
                                      "Secret copied to clipboard",
                                      style: TextStyle(
                                          color: Colors.white),
                                    ),
                                  ),
                                );
                              },
                            ),
                          IconButton(
                            icon: Icon(
                              revealed
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.cyanAccent,
                            ),
                            onPressed: () {
                              if (revealed) {
                                setState(() {
                                  revealedIndexes.remove(i);
                                });
                              } else {
                                revealItem(i);
                              }
                            },
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.redAccent,
                            ),
                            onPressed: () {
                              box.deleteAt(i);
                              revealedIndexes.remove(i);
                              setState(() {});
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  /// 🎨 INPUT STYLE
  static InputDecoration _inputStyle(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      filled: true,
      fillColor: const Color(0xFF1A1F2C),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  /// 🌈 GRADIENT BUTTON
  Widget _gradientButton({
    required String text,
    IconData? icon,
    required VoidCallback onTap,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF00C6FF),
            Color(0xFF0072FF),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.blueAccent.withOpacity(0.45),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null)
                Icon(icon, color: Colors.white),
              if (icon != null) const SizedBox(width: 10),
              Text(
                text,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
