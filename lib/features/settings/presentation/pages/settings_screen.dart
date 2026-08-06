import 'package:flutter/material.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/settings_service.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../media/presentation/pages/recycle_bin_screen.dart';
import '../../../media/presentation/bloc/media_bloc.dart';
import '../../../media/presentation/bloc/media_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isDark = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final dark = await SettingsService.isDarkMode();
    setState(() {
      _isDark = dark;
    });
  }

  void _toggleDarkMode(bool val) async {
    await SettingsService.setDarkMode(val);
    setState(() => _isDark = val);
  }

  void _openRecycleBinWithPassword() async {
    final hasPassword = await SettingsService.hasRecycleBinPassword();
    if (!mounted) return;

    if (!hasPassword) {
      _showCreatePasswordDialog();
    } else {
      _showVerifyPasswordDialog();
    }
  }

  void _showCreatePasswordDialog() {
    final passCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buat Kata Sandi Sampah'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Buat kata sandi untuk mengamankan Tempat Sampah (Recycle Bin).',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Kata Sandi Baru',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: confirmCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Konfirmasi Kata Sandi',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              if (passCtrl.text.isEmpty) return;
              if (passCtrl.text != confirmCtrl.text) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Kata sandi tidak cocok!')),
                  );
                }
                return;
              }
              await SettingsService.setRecycleBinPassword(passCtrl.text);
              if (ctx.mounted) {
                Navigator.pop(ctx);
              }
              if (mounted) {
                _navigateToRecycleBin();
              }
            },
            child: const Text('Simpan & Buka'),
          ),
        ],
      ),
    );
  }

  void _showVerifyPasswordDialog() {
    final passCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Masukkan Kata Sandi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Masukkan kata sandi untuk mengakses Tempat Sampah:'),
            const SizedBox(height: 16),
            TextField(
              controller: passCtrl,
              obscureText: true,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Kata Sandi',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final isValid = await SettingsService.verifyRecycleBinPassword(passCtrl.text);
              if (isValid) {
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                }
                if (mounted) {
                  _navigateToRecycleBin();
                }
              } else {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Kata sandi salah!')),
                  );
                }
              }
            },
            child: const Text('Buka'),
          ),
        ],
      ),
    );
  }

  void _navigateToRecycleBin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RecycleBinScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset(
            'assets/icons/app_icon.png',
            width: 32,
            height: 32,
            errorBuilder: (_, _, _) => CircleAvatar(
              backgroundColor: cs.primary,
              child: const Text('G', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
        title: Text(
          'Settings',
          style: tt.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: cs.onSurface,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // STORAGE Card Section (Mockup 5)
            _buildSectionHeader('STORAGE'),
            const SizedBox(height: 8),
            BlocBuilder<MediaBloc, MediaState>(
              builder: (context, state) {
                int totalBytes = 0;
                if (state is MediaLoadedState) {
                  totalBytes = state.activeItems.fold<int>(0, (sum, item) => sum + item.fileSize);
                }

                // Convert to appropriate unit
                String sizeText;
                if (totalBytes < 1024 * 1024) { // less than 1 MB
                  sizeText = '${(totalBytes / 1024).toStringAsFixed(1)} KB';
                } else if (totalBytes < 1024 * 1024 * 1024) { // less than 1 GB
                  sizeText = '${(totalBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
                } else {
                  sizeText = '${(totalBytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
                }

                final double maxBytes = 50.0 * 1024 * 1024 * 1024; // 50 GB
                // Use a visual scale: at least 1% filled so bar is visible,
                // but also show real proportion. We clamp min at 2MB to show
                // a minimum visible bar.
                final double visualTotal = totalBytes < (1 * 1024 * 1024)
                    ? 1.0 * 1024 * 1024  // if less than 1MB, show against 1MB
                    : maxBytes;
                final double progress = totalBytes == 0
                    ? 0.0
                    : (totalBytes / visualTotal).clamp(0.01, 1.0); // min 1% so it's visible

                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                sizeText,
                                style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'of 50 GB used',
                                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: Colors.grey.withValues(alpha: 0.3),
                          color: const Color(0xFF3D6FE8),
                        ),
                      ),
                    ],
                  ),
                );
              }
            ),
            const SizedBox(height: 24),

            // APPEARANCE Section
            _buildSectionHeader('APPEARANCE'),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: SwitchListTile(
                secondary: Icon(
                  _isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  color: const Color(0xFF3D6FE8),
                ),
                title: const Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(_isDark ? 'Tema Gelap aktif' : 'Tema Terang aktif'),
                value: _isDark,
                onChanged: _toggleDarkMode,
              ),
            ),
            const SizedBox(height: 24),

            // PRIVACY & RECYCLE BIN Section
            _buildSectionHeader('PRIVACY & SECURITY'),
            const SizedBox(height: 8),
            _buildSettingsItem(
              icon: Icons.delete_outline_rounded,
              title: 'Tempat Sampah (Recycle Bin)',
              subtitle: 'Media yang terhapus sementara (Dilindungi kata sandi)',
              onTap: _openRecycleBinWithPassword,
            ),
            const SizedBox(height: 8),
            _buildSettingsItem(
              icon: Icons.lock_outline_rounded,
              title: 'Pengaturan Kata Sandi Sampah',
              subtitle: 'Ubah atau buat kata sandi baru',
              onTap: _showCreatePasswordDialog,
            ),
            const SizedBox(height: 24),

            // ABOUT Section
            _buildSectionHeader('ABOUT'),
            const SizedBox(height: 8),
            _buildSettingsItem(
              icon: Icons.info_outline_rounded,
              title: 'Tentang Aplikasi',
              subtitle: 'Versi aplikasi dan pengembang',
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => Dialog(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 32,
                            backgroundColor: Colors.transparent,
                            backgroundImage: const AssetImage('assets/icons/app_icon.png'),
                            onBackgroundImageError: (_, _) {},
                            child: Image.asset('assets/icons/app_icon.png', errorBuilder: (_,_,_) => const Icon(Icons.photo_library, size: 32)),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Galeri Premium',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'v1.0.0 • 2026',
                            style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 24),
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'TIM PENGEMBANG',
                              style: TextStyle(
                                color: Colors.grey,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              children: [
                                ListTile(
                                  leading: const Icon(Icons.person, color: Color(0xFF1E293B)),
                                  title: const Text('FEBRI HAIKAL RABBANI', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                                ),
                                ListTile(
                                  leading: const Icon(Icons.person, color: Color(0xFF0F766E)),
                                  title: const Text('VANNEZIUS ELDEST', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                                ),
                                ListTile(
                                  leading: const Icon(Icons.school, color: Color(0xFFD97706)),
                                  title: const Text('XII RPL 1', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1E3A8A),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Tutup', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: TextStyle(
          color: const Color(0xFF3D6FE8),
          fontWeight: FontWeight.bold,
          fontSize: 12,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(16),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFDCE7FE),
          child: Icon(icon, color: const Color(0xFF3D6FE8)),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
