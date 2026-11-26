import '/auth/supabase_auth/auth_util.dart';
import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

enum _DateFilter { all, today, yesterday, lastWeek, lastMonth, custom }

class _RecentVerse {
  const _RecentVerse({
    required this.key,
    required this.bibleId,
    required this.version,
    required this.chapterId,
    required this.verseNumber,
    required this.reference,
    required this.text,
    required this.color,
    required this.highlightedAt,
  });

  final String key;
  final String? bibleId;
  final String? version;
  final String chapterId;
  final String verseNumber;
  final String reference;
  final String text;
  final Color? color;
  final int highlightedAt;

  factory _RecentVerse.fromRow(VerseHighlightsRow row) {
    return _RecentVerse(
      key: row.verseKey,
      bibleId: row.bibleId,
      version: row.version,
      chapterId: row.chapterId ?? '',
      verseNumber: row.verseNumber ?? '',
      reference: row.reference ?? '',
      text: row.verseText ?? '',
      color: row.color == null ? null : Color(row.color!),
      highlightedAt: row.highlightedAt.millisecondsSinceEpoch,
    );
  }
}

/// Lists every verse highlighted from the Bible reader (see the highlighter
/// swatches in chapter_data_widget.dart's verse-action sheet), letting the
/// reader jump back to one in its original translation or clear the mark.
class RecentVersesWidget extends StatefulWidget {
  const RecentVersesWidget({super.key});

  static String routeName = 'RecentVerses';
  static String routePath = '/recentVerses';

  @override
  State<RecentVersesWidget> createState() => _RecentVersesWidgetState();
}

class _RecentVersesWidgetState extends State<RecentVersesWidget> {
  List<_RecentVerse> _verses = [];
  bool _loading = true;
  _DateFilter _filter = _DateFilter.all;
  DateTimeRange? _customRange;

  DateTime get _startOfToday {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  bool _matchesFilter(_RecentVerse verse) {
    if (_filter == _DateFilter.all) return true;
    final highlighted =
        DateTime.fromMillisecondsSinceEpoch(verse.highlightedAt);
    switch (_filter) {
      case _DateFilter.all:
        return true;
      case _DateFilter.today:
        return !highlighted.isBefore(_startOfToday);
      case _DateFilter.yesterday:
        final startOfYesterday =
            _startOfToday.subtract(const Duration(days: 1));
        return !highlighted.isBefore(startOfYesterday) &&
            highlighted.isBefore(_startOfToday);
      case _DateFilter.lastWeek:
        final start = _startOfToday.subtract(const Duration(days: 7));
        return !highlighted.isBefore(start);
      case _DateFilter.lastMonth:
        final start = _startOfToday.subtract(const Duration(days: 30));
        return !highlighted.isBefore(start);
      case _DateFilter.custom:
        final range = _customRange;
        if (range == null) return true;
        final start = DateTime(
            range.start.year, range.start.month, range.start.day);
        final end = DateTime(range.end.year, range.end.month, range.end.day,
            23, 59, 59, 999);
        return !highlighted.isBefore(start) && !highlighted.isAfter(end);
    }
  }

  List<_RecentVerse> get _filteredVerses =>
      _verses.where(_matchesFilter).toList();

  Future<void> _selectFilter(_DateFilter filter) async {
    if (filter == _DateFilter.custom) {
      final now = DateTime.now();
      final picked = await _showGlassDateRangeSheet(
        context,
        initialRange: _customRange ??
            DateTimeRange(
                start: now.subtract(const Duration(days: 7)), end: now),
      );
      if (picked == null || !mounted) return;
      setState(() {
        _customRange = picked;
        _filter = _DateFilter.custom;
      });
      return;
    }
    // Tapping the already-active filter again clears it back to "all",
    // matching the toggle pattern the highlighter swatches already use.
    setState(() => _filter = _filter == filter ? _DateFilter.all : filter);
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    var verses = <_RecentVerse>[];
    if (currentUserUid.isNotEmpty) {
      try {
        final rows = await VerseHighlightsTable().queryRows(
          queryFn: (q) => q
              .eq('user_id', currentUserUid)
              .order('highlighted_at', ascending: false),
        );
        verses = rows.map(_RecentVerse.fromRow).toList();
      } catch (e) {
        // Offline or the "VerseHighlights" table isn't set up yet; show an
        // empty list rather than an error.
        debugPrint('[VerseHighlights] RecentVerses load failed: $e');
      }
    }
    if (!mounted) return;
    setState(() {
      _verses = verses;
      _loading = false;
    });
  }

  Future<void> _remove(_RecentVerse verse) async {
    if (currentUserUid.isNotEmpty) {
      try {
        await VerseHighlightsTable().delete(
          matchingRows: (q) => q
              .eq('user_id', currentUserUid)
              .eq('verse_key', verse.key),
        );
      } catch (_) {
        return;
      }
    }
    if (!mounted) return;
    setState(() => _verses.removeWhere((v) => v.key == verse.key));
  }

  void _openVerse(_RecentVerse verse) {
    context.pushNamed(
      ChapterDataWidget.routeName,
      queryParameters: {
        'title': serializeParam(verse.reference, ParamType.String),
        'bibleid': serializeParam(verse.bibleId, ParamType.String),
        'chapterid': serializeParam(verse.chapterId, ParamType.String),
        'version': serializeParam(verse.version, ParamType.String),
        'verse': serializeParam(
            verse.verseNumber.isEmpty ? null : verse.verseNumber,
            ParamType.String),
      }.withoutNulls,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? Colors.white : FlutterFlowTheme.of(context).primaryText;
    final secondaryTextColor = isDark
        ? const Color(0xFF9A9AA2)
        : FlutterFlowTheme.of(context).secondaryText;
    final tileBg = isDark ? const Color(0xFF1C1C1F) : const Color(0xFFECECEC);

    return Scaffold(
      backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
      appBar: AppBar(
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        elevation: 0.0,
        iconTheme: IconThemeData(color: textColor),
        title: Text(
          'Recent Verses',
          style: GoogleFonts.interTight(
            color: textColor,
            fontSize: 18.0,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 4.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: 'Today',
                    selected: _filter == _DateFilter.today,
                    onTap: () => _selectFilter(_DateFilter.today),
                  ),
                  const SizedBox(width: 10.0),
                  _FilterChip(
                    label: 'Yesterday',
                    selected: _filter == _DateFilter.yesterday,
                    onTap: () => _selectFilter(_DateFilter.yesterday),
                  ),
                  const SizedBox(width: 10.0),
                  _FilterChip(
                    label: 'Last Week',
                    selected: _filter == _DateFilter.lastWeek,
                    onTap: () => _selectFilter(_DateFilter.lastWeek),
                  ),
                  const SizedBox(width: 10.0),
                  _FilterChip(
                    label: 'Last Month',
                    selected: _filter == _DateFilter.lastMonth,
                    onTap: () => _selectFilter(_DateFilter.lastMonth),
                  ),
                  const SizedBox(width: 10.0),
                  _FilterChip(
                    label: _filter == _DateFilter.custom &&
                            _customRange != null
                        ? '${DateFormat.MMMd().format(_customRange!.start)} - ${DateFormat.MMMd().format(_customRange!.end)}'
                        : 'Custom',
                    selected: _filter == _DateFilter.custom,
                    onTap: () => _selectFilter(_DateFilter.custom),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        FlutterFlowTheme.of(context).primary,
                      ),
                    ),
                  )
                : _verses.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Text(
                            'Verses you highlight in the Bible reader will show up here.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              color: secondaryTextColor,
                              fontSize: 15.0,
                            ),
                          ),
                        ),
                      )
                    : _filteredVerses.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32.0),
                              child: Text(
                                'No highlighted verses in this range.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  color: secondaryTextColor,
                                  fontSize: 15.0,
                                ),
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(16.0),
                            itemCount: _filteredVerses.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12.0),
                            itemBuilder: (context, index) {
                              final verse = _filteredVerses[index];
                    return InkWell(
                      onTap: () => _openVerse(verse),
                      borderRadius: BorderRadius.circular(16.0),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          color: tileBg,
                          borderRadius: BorderRadius.circular(16.0),
                          border: Border(
                            left: BorderSide(
                              color: verse.color ??
                                  FlutterFlowTheme.of(context).alternate,
                              width: 4.0,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${verse.reference}:${verse.verseNumber}'
                                    '${(verse.version ?? '').isNotEmpty ? ' (${verse.version})' : ''}',
                                    style: GoogleFonts.interTight(
                                      color:
                                          FlutterFlowTheme.of(context).primary,
                                      fontSize: 14.0,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () => _remove(verse),
                                  borderRadius: BorderRadius.circular(20.0),
                                  child: Padding(
                                    padding: const EdgeInsets.all(4.0),
                                    child: Icon(
                                      Icons.close_rounded,
                                      color: secondaryTextColor,
                                      size: 18.0,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8.0),
                            Text(
                              verse.text,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.notoSerif(
                                color: textColor,
                                fontSize: 14.5,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = FlutterFlowTheme.of(context).primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unselectedBg = isDark ? const Color(0xFF1C1C1F) : Colors.white;
    final unselectedBorder = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : accent.withValues(alpha: 0.30);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 9.0),
        decoration: BoxDecoration(
          color: selected ? accent : unselectedBg,
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(
            color: selected ? accent : unselectedBorder,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            color: selected
                ? Colors.white
                : FlutterFlowTheme.of(context).primaryText,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

Future<DateTimeRange?> _showGlassDateRangeSheet(
  BuildContext context, {
  required DateTimeRange initialRange,
}) {
  return showModalBottomSheet<DateTimeRange>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => _GlassDateRangeSheet(initialRange: initialRange),
  );
}

/// Custom-range picker for the Recent Verses date filter — a liquid-glass
/// sheet with Cupertino date wheels, matching the app's iOS-native look
/// instead of Flutter Material's Android-styled showDateRangePicker.
class _GlassDateRangeSheet extends StatefulWidget {
  const _GlassDateRangeSheet({required this.initialRange});

  final DateTimeRange initialRange;

  @override
  State<_GlassDateRangeSheet> createState() => _GlassDateRangeSheetState();
}

class _GlassDateRangeSheetState extends State<_GlassDateRangeSheet> {
  late DateTime _start = _dateOnly(widget.initialRange.start);
  late DateTime _end = _dateOnly(widget.initialRange.end);

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? Colors.white : FlutterFlowTheme.of(context).primaryText;
    final secondaryTextColor = isDark
        ? const Color(0xFF9A9AA2)
        : FlutterFlowTheme.of(context).secondaryText;
    final cardBg = isDark ? const Color(0xFF12161F) : Colors.white;
    final cardBgAlpha = isDark ? 0.65 : 0.85;
    final accent = FlutterFlowTheme.of(context).primary;
    final now = DateTime.now();

    final pickerTheme = CupertinoThemeData(
      brightness: isDark ? Brightness.dark : Brightness.light,
      textTheme: CupertinoTextThemeData(
        dateTimePickerTextStyle: GoogleFonts.inter(
          color: textColor,
          fontSize: 20.0,
        ),
      ),
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12.0, 0.0, 12.0, 12.0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24.0),
          child: GlassCard(
            padding: EdgeInsets.zero,
            useOwnLayer: true,
            quality: GlassQuality.standard,
            shape: const LiquidRoundedRectangle(borderRadius: 24.0),
            settings: LiquidGlassSettings(
              glassColor: cardBg.withValues(alpha: cardBgAlpha),
              standardOpacityMultiplier: 1.0,
              thickness: 40,
              blur: 20.0,
              whitenStrength: 0.0,
              glowIntensity: 0.0,
              fresnelStrength: 0.2,
              ambientRim: 0.05,
              lightIntensity: 0.6,
              refractiveIndex: 1.3,
              shadowElevation: 0.0,
            ),
            child: Material(
              color: Colors.transparent,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20.0, 12.0, 20.0, 20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40.0,
                        height: 4.0,
                        margin: const EdgeInsets.only(bottom: 14.0),
                        decoration: BoxDecoration(
                          color: secondaryTextColor.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(2.0),
                        ),
                      ),
                    ),
                    Text(
                      'Custom Range',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.interTight(
                        color: textColor,
                        fontSize: 17.0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 18.0),
                    Text(
                      'FROM',
                      style: GoogleFonts.inter(
                        color: secondaryTextColor,
                        fontSize: 12.0,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    SizedBox(
                      height: 160.0,
                      child: CupertinoTheme(
                        data: pickerTheme,
                        child: CupertinoDatePicker(
                          mode: CupertinoDatePickerMode.date,
                          initialDateTime: _start,
                          minimumDate: DateTime(now.year - 5),
                          maximumDate: _end,
                          onDateTimeChanged: (value) =>
                              setState(() => _start = _dateOnly(value)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      'TO',
                      style: GoogleFonts.inter(
                        color: secondaryTextColor,
                        fontSize: 12.0,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    SizedBox(
                      height: 160.0,
                      child: CupertinoTheme(
                        data: pickerTheme,
                        child: CupertinoDatePicker(
                          mode: CupertinoDatePickerMode.date,
                          initialDateTime: _end,
                          minimumDate: _start,
                          maximumDate: now,
                          onDateTimeChanged: (value) =>
                              setState(() => _end = _dateOnly(value)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18.0),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => Navigator.pop(
                          context,
                          DateTimeRange(start: _start, end: _end),
                        ),
                        borderRadius: BorderRadius.circular(16.0),
                        child: Container(
                          height: 50.0,
                          decoration: BoxDecoration(
                            color: accent,
                            borderRadius: BorderRadius.circular(16.0),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Apply',
                            style: GoogleFonts.interTight(
                              color: Colors.white,
                              fontSize: 15.0,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
