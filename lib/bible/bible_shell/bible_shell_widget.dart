import '/bible/ask_ai/bible_ask_ai_widget.dart';
import '/bible/discovery/discovery_topics.dart';
import '/bible/prayers/prayers_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import '/main.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Bottom space a Bible tab needs to keep its last content clear of the
/// floating glass bar on iOS, where the bar overlays the page instead of
/// reserving layout space (same ~64px pill + margin + home indicator that
/// BibleHome's own 120px bottom padding accounts for).
double bibleTabBottomClearance(BuildContext context) =>
    defaultTargetPlatform == TargetPlatform.iOS ? 120.0 : 0.0;

/// The Bible section's own tab bar, shown only after entering the Bible from
/// the main Home screen. It replaces the app-wide NavBarPage bar while inside
/// the Bible: Exit returns to the main Home, the rest are Bible tabs.
class BibleShellWidget extends StatefulWidget {
  const BibleShellWidget({super.key});

  // Tab indices for [requestedTab] (bar index minus the Exit slot).
  static const homeTab = 0;
  static const prayersTab = 1;
  static const askAiTab = 2;
  static const discoveryTab = 3;

  /// Lets screens pushed on top of the Bible section (e.g. the chapter
  /// reader) pick which tab to show when they pop back here — same pattern
  /// as [NavBarPage.requestedTab].
  static final ValueNotifier<int?> requestedTab = ValueNotifier<int?>(null);

  /// The route this shell lives on, so pushed screens can pop back to it
  /// with `popUntil`. Null when the Bible section isn't open.
  static Route<dynamic>? activeRoute;

  /// Pops back to the Bible section showing [tab]. Falls back to opening the
  /// Bible fresh if it isn't underneath (e.g. the reader was deep-linked).
  static void returnToTab(BuildContext context, int tab) {
    final shellRoute = activeRoute;
    if (shellRoute == null) {
      context.goNamed(BibleHomeWidget.routeName);
      return;
    }
    requestedTab.value = tab;
    Navigator.of(context).popUntil((route) => route == shellRoute);
  }

  @override
  State<BibleShellWidget> createState() => _BibleShellWidgetState();
}

class _BibleShellWidgetState extends State<BibleShellWidget> {
  // Index 0 of the bar is Exit, which isn't a tab, so tab i sits at bar
  // index i + 1.
  static const _tabs = [
    BibleHomeWidget(),
    PrayersWidget(),
    BibleAskAiWidget(),
    DiscoveryWidget(showBackButton: false),
  ];

  int _currentTab = 0;
  bool _navBarVisible = true;
  Route<dynamic>? _route;

  @override
  void initState() {
    super.initState();
    BibleShellWidget.requestedTab.addListener(_handleRequestedTab);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    BibleShellWidget.activeRoute = _route;
  }

  @override
  void dispose() {
    BibleShellWidget.requestedTab.removeListener(_handleRequestedTab);
    if (BibleShellWidget.activeRoute == _route) {
      BibleShellWidget.activeRoute = null;
    }
    super.dispose();
  }

  void _handleRequestedTab() {
    final tab = BibleShellWidget.requestedTab.value;
    if (tab == null) return;
    BibleShellWidget.requestedTab.value = null;
    safeSetState(() {
      _currentTab = tab;
      _navBarVisible = true;
    });
  }

  // Same hide-on-scroll-down / show-on-scroll-up behavior as NavBarPage.
  bool _handleNavBarScrollNotification(ScrollNotification notification) {
    final metrics = notification.metrics;
    if (metrics.axis != Axis.vertical) return false;
    if (notification.depth != 0) return false;

    final atEdge = metrics.pixels <= metrics.minScrollExtent + 4.0 ||
        metrics.pixels >= metrics.maxScrollExtent - 4.0;

    if (notification is UserScrollNotification) {
      final direction = notification.direction;
      final shouldShow = atEdge ||
          direction == ScrollDirection.idle ||
          direction == ScrollDirection.forward;
      if (shouldShow) {
        if (!_navBarVisible) safeSetState(() => _navBarVisible = true);
      } else if (direction == ScrollDirection.reverse) {
        if (_navBarVisible) safeSetState(() => _navBarVisible = false);
      }
    } else if (atEdge && !_navBarVisible) {
      safeSetState(() => _navBarVisible = true);
    }
    return false;
  }

  // Bible opens the Books page for whichever translation the reader was last
  // in, landing on the book they were reading (same "continue reading" prefs
  // entry Discovery's verse search uses). With no reading session yet there's
  // no translation to open, so send them to pick one first.
  Future<void> _openBooks() async {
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
    if (!mounted) return;
    final bibleId = continueEntry?['bibleId']?.toString();
    if (bibleId == null || bibleId.isEmpty) {
      context.pushNamed(BiblesWidget.routeName);
      return;
    }
    context.pushNamed(
      BooksWidget.routeName,
      queryParameters: {
        'bibleid': serializeParam(bibleId, ParamType.String),
        'version': serializeParam(
            continueEntry?['version']?.toString(), ParamType.String),
        'initialBookId': serializeParam(
            continueEntry?['bookId']?.toString(), ParamType.String),
        'initialChapterNumber': serializeParam(
            continueEntry?['chapterNumber']?.toString(), ParamType.String),
      }.withoutNulls,
    );
  }

  bool get _onBibleHome => _currentTab == BibleShellWidget.homeTab;

  void _onBarTapped(int barIndex) {
    if (barIndex == 0) {
      // Exit on the Bible home page; Home (back to it) on the other tabs.
      if (_onBibleHome) {
        context.safePop();
      } else {
        safeSetState(() {
          _currentTab = BibleShellWidget.homeTab;
          _navBarVisible = true;
        });
      }
      return;
    }
    if (barIndex == 1) {
      // Keep the Bible home underneath so backing out of Books lands there.
      safeSetState(() => _currentTab = 0);
      _openBooks();
      return;
    }
    safeSetState(() {
      _currentTab = barIndex - 1;
      _navBarVisible = true;
    });
  }

  Widget _animatedBar(Widget bar) => AnimatedSlide(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        offset: _navBarVisible ? Offset.zero : const Offset(0, 1.4),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: _navBarVisible ? 1.0 : 0.0,
          child: IgnorePointer(
            ignoring: !_navBarVisible,
            // GlassTabBar's labels need a Material ancestor for text
            // styling, which GlassScaffold's bottomBar slot doesn't provide.
            child: Material(type: MaterialType.transparency, child: bar),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final body = NotificationListener<ScrollNotification>(
      onNotification: _handleNavBarScrollNotification,
      child: IndexedStack(index: _currentTab, children: _tabs),
    );
    final selectedColor = navBarHighlightColor(context);
    final unselectedColor = FlutterFlowTheme.of(context).secondaryText;

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return GlassScaffold(
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        body: body,
        bottomBar: _animatedBar(
          GlassTabBar.bottom(
            selectedIndex: _currentTab + 1,
            onTabSelected: _onBarTapped,
            selectedIconColor: selectedColor,
            unselectedIconColor: unselectedColor,
            tabs: [
              _onBibleHome
                  ? const GlassTab(
                      icon: Icon(Icons.exit_to_app_rounded, size: 26.0),
                      label: 'Exit',
                      semanticLabel: 'Exit to Home',
                    )
                  : const GlassTab(
                      icon: FaIcon(FontAwesomeIcons.house, size: 22.0),
                      label: 'Home',
                      semanticLabel: 'Bible home',
                    ),
              const GlassTab(
                icon: FaIcon(FontAwesomeIcons.bookBible, size: 22.0),
                label: 'Bible',
                semanticLabel: 'Bible',
              ),
              const GlassTab(
                icon: FaIcon(FontAwesomeIcons.handsPraying, size: 22.0),
                label: 'Prayers',
                semanticLabel: 'Prayers',
              ),
              const GlassTab(
                icon: Icon(Icons.auto_awesome_rounded, size: 24.0),
                label: 'Ask AI',
                semanticLabel: 'Ask AI',
              ),
              const GlassTab(
                icon: Icon(Icons.explore_rounded, size: 24.0),
                label: 'Discovery',
                semanticLabel: 'Discovery',
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: body,
      bottomNavigationBar: _animatedBar(
        BottomNavigationBar(
          currentIndex: _currentTab + 1,
          onTap: _onBarTapped,
          backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
          selectedItemColor: selectedColor,
          unselectedItemColor: unselectedColor,
          type: BottomNavigationBarType.fixed,
          items: [
            _onBibleHome
                ? const BottomNavigationBarItem(
                    icon: Icon(Icons.exit_to_app_rounded, size: 24.0),
                    label: 'Exit',
                    tooltip: 'Exit to Home',
                  )
                : const BottomNavigationBarItem(
                    icon: FaIcon(FontAwesomeIcons.house, size: 22.0),
                    label: 'Home',
                    tooltip: 'Bible home',
                  ),
            const BottomNavigationBarItem(
              icon: FaIcon(FontAwesomeIcons.bookBible, size: 22.0),
              label: 'Bible',
            ),
            const BottomNavigationBarItem(
              icon: FaIcon(FontAwesomeIcons.handsPraying, size: 22.0),
              label: 'Prayers',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.auto_awesome_rounded, size: 24.0),
              label: 'Ask AI',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.explore_rounded, size: 24.0),
              label: 'Discovery',
            ),
          ],
        ),
      ),
    );
  }
}
