import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/bible/verse_search/verse_search_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';

const kBibleContinueReadingPrefsKey = 'bible_continue_reading';

// Translation Discovery searches before the reader has opened any: the
// Berean Standard Bible, a modern public-domain translation.
const _kDefaultDiscoveryBibleId = 'bba9f40183526463-01';
const _kDefaultDiscoveryVersion = 'BSB';

class DiscoveryTopic {
  const DiscoveryTopic(this.label, this.color);
  final String label;
  final Color color;
}

// Mirrors the "browse by topic" grid pattern from other Bible apps (e.g.
// YouVersion's Discover tab) — solid-color cards standing in for
// licensed plan-cover art, which this app doesn't have. Tapping one runs
// a verse search for that topic (see searchDiscoveryTopic below). Shared
// between the Home screen's 6-card preview and the full Discovery page.
const kDiscoveryTopics = [
  DiscoveryTopic('Love', Color(0xFF2E7D8C)),
  DiscoveryTopic('Anxiety', Color(0xFFC2255C)),
  DiscoveryTopic('Anger', Color(0xFF6D6035)),
  DiscoveryTopic('Hope', Color(0xFF7A6A58)),
  DiscoveryTopic('Depression', Color(0xFF5C6B2E)),
  DiscoveryTopic('Peace', Color(0xFF2E7D5C)),
  DiscoveryTopic('Fear', Color(0xFFC9A227)),
  DiscoveryTopic('Stress', Color(0xFF8C6B4A)),
  DiscoveryTopic('Patience', Color(0xFF9C5F72)),
  DiscoveryTopic('Temptation', Color(0xFF4C8C3C)),
  DiscoveryTopic('Pride', Color(0xFF8C5A2E)),
  DiscoveryTopic('Doubt', Color(0xFF3E6E8C)),
  DiscoveryTopic('Joy', Color(0xFFD98A6B)),
  DiscoveryTopic('Jealousy', Color(0xFFD9622E)),
  DiscoveryTopic('Loss', Color(0xFF5A6B72)),
  DiscoveryTopic('Healing', Color(0xFF2E7A6E)),
];

// Derives a lighter/darker pair from each topic's single base color so the
// Discovery cards read as gradients without hand-picking a second color
// for all 16 topics.
List<Color> topicGradient(Color base) {
  final hsl = HSLColor.fromColor(base);
  return [
    hsl.withLightness((hsl.lightness + 0.14).clamp(0.0, 1.0)).toColor(),
    hsl.withLightness((hsl.lightness - 0.12).clamp(0.0, 1.0)).toColor(),
  ];
}

/// One card in a Discovery topic grid — 30% shorter than a plain 1.5
/// aspect-ratio card would be, with a gradient derived from its base color.
class DiscoveryTopicCard extends StatelessWidget {
  const DiscoveryTopicCard({super.key, required this.topic});

  final DiscoveryTopic topic;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18.0),
      onTap: () => searchDiscoveryTopic(context, topic.label),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: topicGradient(topic.color),
          ),
          borderRadius: BorderRadius.circular(18.0),
        ),
        padding: const EdgeInsets.all(14.0),
        alignment: AlignmentDirectional.bottomStart,
        child: Text(
          topic.label,
          style: GoogleFonts.interTight(
            color: Colors.white,
            fontSize: 17.0,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

// Runs a verse search for the tapped Discovery topic, reusing whichever
// translation the reader was last in (same "continue reading" prefs entry
// the Bible Explore tile used to read). With no prior reading session it
// searches the default translation (BSB).
Future<void> searchDiscoveryTopic(BuildContext context, String topic) async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString(kBibleContinueReadingPrefsKey);
  Map<String, dynamic>? continueEntry;
  if (raw != null) {
    try {
      continueEntry = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      continueEntry = null;
    }
  }
  var bibleId = continueEntry?['bibleId']?.toString();
  var version = continueEntry?['version']?.toString();
  if (bibleId == null || bibleId.isEmpty) {
    bibleId = _kDefaultDiscoveryBibleId;
    version = _kDefaultDiscoveryVersion;
  }
  if (!context.mounted) return;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      final isDark = Theme.of(sheetContext).brightness == Brightness.dark;
      final sheetBg = isDark ? const Color(0xFF1C1C1F) : Colors.white;
      final handleColor = isDark
          ? const Color(0xFF9A9AA2)
          : FlutterFlowTheme.of(sheetContext).secondaryText;
      return Padding(
        padding: MediaQuery.viewInsetsOf(sheetContext),
        child: SafeArea(
          top: false,
          child: Container(
            height: MediaQuery.sizeOf(sheetContext).height * 0.85,
            margin: const EdgeInsets.fromLTRB(12.0, 0.0, 12.0, 12.0),
            decoration: BoxDecoration(
              color: sheetBg,
              borderRadius: BorderRadius.circular(24.0),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40.0,
                      height: 4.0,
                      margin: const EdgeInsets.only(bottom: 12.0),
                      decoration: BoxDecoration(
                        color: handleColor.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(2.0),
                      ),
                    ),
                  ),
                  Expanded(
                    child: VerseSearchWidget(
                      bibleId: bibleId,
                      version: version,
                      initialQuery: topic,
                      topic: topic,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
