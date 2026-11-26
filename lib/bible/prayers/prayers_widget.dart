import '/bible/bible_shell/bible_shell_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Placeholder for live prayer rooms. Joining and creating prayers are shown
/// so readers know what's coming, but stay locked until the feature ships.
class PrayersWidget extends StatelessWidget {
  const PrayersWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);

    return Scaffold(
      backgroundColor: theme.primaryBackground,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
              24.0, 16.0, 24.0, 24.0 + bibleTabBottomClearance(context)),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Prayers',
                    style: GoogleFonts.interTight(
                      color: theme.primaryText,
                      fontSize: 28.0,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10.0, vertical: 4.0),
                  decoration: BoxDecoration(
                    color: theme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20.0),
                  ),
                  child: Text(
                    'Coming soon',
                    style: GoogleFonts.inter(
                      color: theme.primary,
                      fontSize: 12.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4.0),
            Text(
              'Pray together with others in real time.',
              style: GoogleFonts.inter(
                color: theme.secondaryText,
                fontSize: 14.0,
              ),
            ),
            const SizedBox(height: 24.0),
            const _PrayerOption(
              icon: Icons.sensors_rounded,
              title: 'Join a live prayer',
              subtitle: 'Drop into prayer sessions happening right now.',
            ),
            const SizedBox(height: 12.0),
            const _PrayerOption(
              icon: Icons.add_circle_outline_rounded,
              title: 'Create a prayer',
              subtitle: 'Start a prayer and invite others to join you.',
            ),
          ],
        ),
      ),
    );
  }
}

class _PrayerOption extends StatelessWidget {
  const _PrayerOption({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);

    return Opacity(
      opacity: 0.6,
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: theme.secondaryBackground,
          borderRadius: BorderRadius.circular(18.0),
          border: Border.all(color: theme.alternate),
        ),
        child: Row(
          children: [
            Icon(icon, color: theme.primary, size: 28.0),
            const SizedBox(width: 16.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.interTight(
                      color: theme.primaryText,
                      fontSize: 16.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2.0),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      color: theme.secondaryText,
                      fontSize: 13.0,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.lock_outline_rounded, color: theme.secondaryText),
          ],
        ),
      ),
    );
  }
}
