import '/bible/bible_shell/bible_shell_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'discovery_topics.dart';

/// Full "browse by topic" grid — reached via "Browse All" on the Home
/// screen's 6-card Discovery preview. Same cards, same tap behavior
/// (verse search), just the complete topic list.
class DiscoveryWidget extends StatelessWidget {
  const DiscoveryWidget({super.key, this.showBackButton = true});

  /// False when shown as a Bible tab, where Exit already leaves the section.
  final bool showBackButton;

  static String routeName = 'Discovery';
  static String routePath = '/discovery';

  @override
  Widget build(BuildContext context) {
    final textColor = FlutterFlowTheme.of(context).primaryText;

    return Scaffold(
      backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
      appBar: AppBar(
        backgroundColor: FlutterFlowTheme.of(context).primaryBackground,
        elevation: 0.0,
        automaticallyImplyLeading: showBackButton,
        iconTheme: IconThemeData(color: textColor),
        title: Text(
          'Discovery',
          style: GoogleFonts.interTight(
            color: textColor,
            fontSize: 18.0,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: GridView.builder(
        padding: EdgeInsets.fromLTRB(
            24.0, 8.0, 24.0, 24.0 + bibleTabBottomClearance(context)),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 8.0,
          crossAxisSpacing: 8.0,
          childAspectRatio: 15 / 7,
        ),
        itemCount: kDiscoveryTopics.length,
        itemBuilder: (context, index) =>
            DiscoveryTopicCard(topic: kDiscoveryTopics[index]),
      ),
    );
  }
}
