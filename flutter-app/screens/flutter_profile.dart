import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/api_service.dart';
import '../core/storage_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name  = '-';
  String _email = '-';
  String _role  = '-';

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final name  = await StorageService.getUserName();
    final email = await StorageService.getUserEmail();
    final role  = await StorageService.getUserRole();
    setState(() {
      _name  = name  ?? '-';
      _email = email ?? '-';
      _role  = role  ?? '-';
    });
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Apakah kamu yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              minimumSize: const Size(80, 40),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ApiService.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Profil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ── Avatar Card ──────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryDark, AppColors.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person_rounded,
                        size: 44, color: Colors.white),
                  ),
                  const SizedBox(height: 14),
                  Text(_name, style: const TextStyle(
                    fontFamily: 'Poppins', fontSize: 20,
                    fontWeight: FontWeight.w700, color: Colors.white,
                  )),
                  const SizedBox(height: 4),
                  Text(_email, style: TextStyle(
                    fontFamily: 'Poppins', fontSize: 13,
                    color: Colors.white.withOpacity(0.8),
                  )),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _role.toUpperCase(),
                      style: const TextStyle(
                        fontFamily: 'Poppins', fontSize: 11,
                        fontWeight: FontWeight.w700, color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── App Info ─────────────────────────
            _Section(title: 'Informasi Aplikasi', items: [
              _InfoRow(icon: Icons.storefront_rounded,
                  label: 'Nama Aplikasi', value: AppConstants.appName),
              _InfoRow(icon: Icons.info_outline_rounded,
                  label: 'Versi', value: AppConstants.appVersion),
              _InfoRow(icon: Icons.computer_rounded,
                  label: 'Server', value: AppConstants.baseUrl),
            ]),
            const SizedBox(height: 16),

            // ── Account ──────────────────────────
            _Section(title: 'Akun', items: [
              _InfoRow(icon: Icons.person_outline_rounded,
                  label: 'Nama', value: _name),
              _InfoRow(icon: Icons.email_outlined,
                  label: 'Email', value: _email),
              _InfoRow(icon: Icons.shield_outlined,
                  label: 'Role', value: _role),
            ]),
            const SizedBox(height: 24),

            // ── Logout Button ────────────────────
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _logout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.logout_rounded, color: Colors.white),
                label: const Text('Keluar dari Akun',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    )),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              '© 2026 MiniMarket Inventory\nWirasakti Samudra - 5230411193',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> items;
  const _Section({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.h3),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(children: items),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Text(label, style: AppTextStyles.label),
          const Spacer(),
          Flexible(
            child: Text(value,
                style: AppTextStyles.bodySmall,
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}
