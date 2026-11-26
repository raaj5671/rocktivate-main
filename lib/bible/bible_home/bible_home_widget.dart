import '/auth/supabase_auth/auth_util.dart';
import '/backend/supabase/supabase.dart';
import '/bible/discovery/discovery_topics.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import '/main.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'verse_of_day_card.dart';
import 'mood_wheel.dart';
import 'bible_home_model.dart';
export 'bible_home_model.dart';

const _kVerseFavoritesPrefsKey = 'bible_verse_favorites_v2';
const _kMoodWheelOptions = ['Joyful', 'Hopeful', 'Peaceful', 'Grateful'];
// Home shows a teaser; "Browse All" opens the full grid (DiscoveryWidget).
const _kDiscoveryPreviewCount = 6;

class BibleHomeWidget extends StatefulWidget {
  const BibleHomeWidget({super.key});

  static String routeName = 'BibleHome';
  static String routePath = '/BibleHome';

  @override
  State<BibleHomeWidget> createState() => _BibleHomeWidgetState();
}

class _BibleHomeWidgetState extends State<BibleHomeWidget> with RouteAware {
  late BibleHomeModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  int _savedVersesCount = 0;
  int _recentVersesCount = 0;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => BibleHomeModel());

    _model.textFieldAIQuestionTextController ??= TextEditingController()
      ..addListener(() {
        debugLogWidgetClass(_model);
      });
    _model.textFieldAIQuestionFocusNode ??= FocusNode();
    _loadSavedVersesCount();
    _loadRecentVersesCount();
  }

  Future<void> _loadSavedVersesCount() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kVerseFavoritesPrefsKey);
    var count = 0;
    if (raw != null) {
      try {
        count = (jsonDecode(raw) as Map<String, dynamic>).length;
      } catch (_) {
        count = 0;
      }
    }
    if (!mounted) return;
    setState(() => _savedVersesCount = count);
  }

  Future<void> _loadRecentVersesCount() async {
    var count = 0;
    if (currentUserUid.isNotEmpty) {
      try {
        final rows = await VerseHighlightsTable().queryRows(
          queryFn: (q) => q.eq('user_id', currentUserUid),
        );
        count = rows.length;
      } catch (_) {
        count = 0;
      }
    }
    if (!mounted) return;
    setState(() => _recentVersesCount = count);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);

    _model.dispose();

    super.dispose();
  }

  @override
  void didUpdateWidget(BibleHomeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    _model.widget = widget;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = DebugModalRoute.of(context);
    if (route != null) {
      routeObserver.subscribe(this, route);
    }
    debugLogGlobalProperty(context);
  }

  @override
  void didPopNext() {
    if (mounted && DebugFlutterFlowModelContext.maybeOf(context) == null) {
      setState(() => _model.isRouteVisible = true);
      debugLogWidgetClass(_model);
    }
    _loadSavedVersesCount();
    _loadRecentVersesCount();
  }

  @override
  void didPush() {
    if (mounted && DebugFlutterFlowModelContext.maybeOf(context) == null) {
      setState(() => _model.isRouteVisible = true);
      debugLogWidgetClass(_model);
    }
  }

  @override
  void didPop() {
    _model.isRouteVisible = false;
  }

  @override
  void didPushNext() {
    _model.isRouteVisible = false;
  }

  // Shared layout for the "Saved Verses" / "Recent Verses" teaser rows —
  // identical apart from icon, accent color, copy, and destination.
  Widget _buildLibraryCard(
    BuildContext context, {
    required IconData icon,
    required Color accent,
    required String title,
    required String subtitle,
    required int count,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        decoration: BoxDecoration(
          color: FlutterFlowTheme.of(context).secondaryBackground,
          borderRadius: BorderRadius.circular(18.0),
          border: Border.all(
            color: FlutterFlowTheme.of(context).alternate.withValues(alpha: 0.6),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40.0,
              height: 40.0,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.16),
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: accent, size: 20.0),
            ),
            const SizedBox(width: 12.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.interTight(
                      color: FlutterFlowTheme.of(context).primaryText,
                      fontSize: 15.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      color: FlutterFlowTheme.of(context).secondaryText,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            if (count > 0) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Text(
                  '$count',
                  style: GoogleFonts.interTight(
                    color: const Color(0xFF7A4A1F),
                    fontSize: 13.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8.0),
            ],
            Icon(
              Icons.chevron_right_rounded,
              color: FlutterFlowTheme.of(context).secondaryText,
              size: 20.0,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    DebugFlutterFlowModelContext.maybeOf(context)
        ?.parentModelCallback
        ?.call(_model);

    final loggedInUserFirstName =
        FFAppState().LoggedInUserFullName.trim().split(' ').first;
    final greetingName =
        loggedInUserFirstName.isNotEmpty && loggedInUserFirstName != 'null'
            ? loggedInUserFirstName
            : 'there';
    final greetingHour = DateTime.now().hour;
    final greetingIsDark = Theme.of(context).brightness == Brightness.dark;
    final String greetingText;
    final IconData greetingIcon;
    final Color greetingIconColor;
    const sunColor = Color(0xFFFFB300);
    // White reads as a glowing moon against the dark theme's night sky;
    // on the light theme's cream background it would vanish, so use a
    // muted slate-blue there instead.
    const moonColorLight = Color(0xFF5C6470);
    if (greetingHour >= 5 && greetingHour < 12) {
      greetingText = 'Good Morning';
      greetingIcon = Icons.wb_sunny_rounded;
      greetingIconColor = sunColor;
    } else if (greetingHour >= 12 && greetingHour < 17) {
      greetingText = 'Good Afternoon';
      greetingIcon = Icons.wb_sunny_rounded;
      greetingIconColor = sunColor;
    } else if (greetingHour >= 17 && greetingHour < 21) {
      greetingText = 'Good Evening';
      greetingIcon = Icons.nights_stay_rounded;
      greetingIconColor = greetingIsDark ? Colors.white : moonColorLight;
    } else {
      greetingText = 'Good Night';
      greetingIcon = Icons.nights_stay_rounded;
      greetingIconColor = greetingIsDark ? Colors.white : moonColorLight;
    }

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                FlutterFlowTheme.of(context).primaryBackground,
                FlutterFlowTheme.of(context).secondaryBackground,
              ],
              stops: const [0.0, 1.0],
              begin: const AlignmentDirectional(0.0, -1.0),
              end: const AlignmentDirectional(0, 1.0),
            ),
          ),
          child: SafeArea(
            bottom: false,
            // Greeting, prompt and mood wheel stay pinned; only the
            // content from the verse of the day down scrolls.
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                      24.0, 16.0, 24.0, 0.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        greetingIcon,
                        color: greetingIconColor,
                        size: 26.0,
                      ),
                      const SizedBox(width: 10.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$greetingText, $greetingName',
                              style: GoogleFonts.interTight(
                                color:
                                    FlutterFlowTheme.of(context).primaryText,
                                fontSize: 18.0,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              "Glad you're here",
                              style: GoogleFonts.inter(
                                color: FlutterFlowTheme.of(context)
                                    .secondaryText,
                                fontSize: 13.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          NavBarPage.requestedTab.value = 'Profile';
                          Navigator.of(context)
                              .popUntil((route) => route.isFirst);
                        },
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 40.0,
                          height: 40.0,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: FlutterFlowTheme.of(context).alternate,
                          ),
                          child: Icon(
                            Icons.person_rounded,
                            color: FlutterFlowTheme.of(context).secondaryText,
                            size: 22.0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20.0),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                      24.0, 0.0, 24.0, 0.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How do you feel today?',
                        style: GoogleFonts.interTight(
                          color: FlutterFlowTheme.of(context).primaryText,
                          fontSize: 26.0,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        'Choose a feeling to receive a short blessing.',
                        style: GoogleFonts.inter(
                          color: FlutterFlowTheme.of(context).secondaryText,
                          fontSize: 14.0,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12.0),
                Center(
                  child: MoodWheel(
                    moods: _kMoodWheelOptions,
                    initialIndex: _kMoodWheelOptions
                        .indexOf(_model.selectedMood)
                        .clamp(0, _kMoodWheelOptions.length - 1),
                    diameter: 220.0,
                    onMoodChanged: (mood) =>
                        safeSetState(() => _model.selectedMood = mood),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    // The floating glass tab bar is an overlay, not
                    // something that reserves layout space, so the bottom
                    // padding keeps the last cards clear of the bar's
                    // footprint (~64px pill + ~20px margin) plus the
                    // home-indicator safe area (~34px on modern iPhones).
                    padding: const EdgeInsets.only(top: 20.0, bottom: 120.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                              24.0, 0.0, 24.0, 0.0),
                          child: const VerseOfDayCard(),
                        ),
                        const SizedBox(height: 20.0),
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                              24.0, 0.0, 24.0, 0.0),
                          child: _buildLibraryCard(
                            context,
                            icon: Icons.bookmark_rounded,
                            accent: const Color(0xFFB8823A),
                            title: 'Saved Verses',
                            subtitle: 'View and manage your saved verses',
                            count: _savedVersesCount,
                            onTap: () =>
                                context.pushNamed(SavedVersesWidget.routeName),
                          ),
                        ),
                        const SizedBox(height: 12.0),
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                              24.0, 0.0, 24.0, 0.0),
                          child: _buildLibraryCard(
                            context,
                            icon: Icons.border_color_rounded,
                            accent: const Color(0xFFE0A23D),
                            title: 'Recent Verses',
                            subtitle: 'View your recently highlighted verses',
                            count: _recentVersesCount,
                            onTap: () =>
                                context.pushNamed(RecentVersesWidget.routeName),
                          ),
                        ),
                        const SizedBox(height: 12.0),
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                              24.0, 0.0, 24.0, 0.0),
                          // Placeholder only — no note-taking feature wired up yet.
                          child: _buildLibraryCard(
                            context,
                            icon: Icons.edit_note_rounded,
                            accent: const Color(0xFF8E7CC3),
                            title: 'Notes',
                            subtitle: 'Coming soon',
                            count: 0,
                            onTap: () {},
                          ),
                        ),
                        const SizedBox(height: 24.0),
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                              24.0, 0.0, 24.0, 0.0),
                          child: Text(
                            'Discovery',
                            style: GoogleFonts.interTight(
                              color: FlutterFlowTheme.of(context).primaryText,
                              fontSize: 20.0,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4.0),
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                              24.0, 0.0, 24.0, 0.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  'Browse verses by what you\'re feeling.',
                                  style: GoogleFonts.inter(
                                    color: FlutterFlowTheme.of(context)
                                        .secondaryText,
                                    fontSize: 14.0,
                                  ),
                                ),
                              ),
                              InkWell(
                                borderRadius: BorderRadius.circular(8.0),
                                onTap: () =>
                                    context.pushNamed(DiscoveryWidget.routeName),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 4.0, vertical: 4.0),
                                  child: Text(
                                    'Browse All',
                                    style: GoogleFonts.interTight(
                                      color: FlutterFlowTheme.of(context).primary,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12.0),
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                              24.0, 0.0, 24.0, 0.0),
                          child: GridView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 8.0,
                              crossAxisSpacing: 8.0,
                              // 30% shorter than a plain 1.5 aspect ratio card
                              // (width is fixed by the 2-column layout, so a
                              // smaller card here means a taller aspect ratio).
                              childAspectRatio: 15 / 7,
                            ),
                            itemCount: _kDiscoveryPreviewCount,
                            itemBuilder: (context, index) =>
                                DiscoveryTopicCard(topic: kDiscoveryTopics[index]),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
