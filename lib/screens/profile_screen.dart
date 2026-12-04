import 'package:flutter/material.dart';
import '../components/auralyx_avatar.dart';
import '../components/auralyx_button.dart';
import '../models/mock_data.dart';
import '../models/player_state.dart';
import '../theme/app_colors.dart';
import 'error_screen.dart';

/// Não existe no Figma: segue o mesmo estilo das demais telas.
class ProfileScreen extends StatelessWidget {
  final PlayerState player;
  final VoidCallback onLogout;

  const ProfileScreen({super.key, required this.player, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: player,
      builder: (context, _) => _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          const Text(
            'Profile',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.5),
          ),
          const SizedBox(height: 22),
          const Center(child: AuralyxAvatar(size: 92, ring: true)),
          const SizedBox(height: 14),
          const Center(
            child: Text(
              AuralyxMockData.userName,
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, letterSpacing: -0.3),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AuralyxColors.accent.o(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Auralyx Hi-Fi plan',
                style: TextStyle(
                  color: AuralyxColors.accent,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: AuralyxColors.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _Stat(
                    value: '${AuralyxMockData.libraryPlaylists.length}',
                    label: 'Playlists',
                  ),
                ),
                const _StatDivider(),
                Expanded(child: _Stat(value: '${player.likedTracks.length}', label: 'Liked')),
                const _StatDivider(),
                Expanded(child: _Stat(value: '${player.recent.length}', label: 'Played')),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const _InfoTile(
            icon: Icons.graphic_eq_rounded,
            title: 'Lossless Audio',
            subtitle: 'Enabled • 24-bit / 96 kHz',
          ),
          const _InfoTile(
            icon: Icons.cloud_queue_rounded,
            title: 'Music source',
            subtitle: 'Jamendo • Creative Commons music',
          ),
          const _InfoTile(
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            subtitle: 'New releases and playlists',
          ),
          Builder(
            builder: (context) => _InfoTile(
              icon: Icons.warning_amber_rounded,
              title: 'Playback error preview',
              subtitle: 'Open the error screen',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (ctx) => ErrorScreen(
                    onRetry: () => Navigator.pop(ctx),
                    onGoToDownloads: () => Navigator.pop(ctx),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          AuralyxButton(
            label: 'Sign out',
            onPressed: onLogout,
            style: AuralyxButtonStyle.outline,
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;

  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 3),
        Text(label, style: const TextStyle(color: AuralyxColors.textMuted, fontSize: 10)),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 28, color: AuralyxColors.border);
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _InfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AuralyxColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AuralyxColors.primary.o(0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: AuralyxColors.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(color: AuralyxColors.textMuted, fontSize: 10.5),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              const Icon(Icons.chevron_right_rounded, size: 20, color: AuralyxColors.textMuted),
          ],
        ),
      ),
    );
  }
}
