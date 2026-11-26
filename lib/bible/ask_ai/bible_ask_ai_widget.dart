import '/bible/ai_chat/ai_chat_widget.dart';
import '/bible/bible_shell/bible_shell_widget.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// The Bible bar's Ask AI tab: an empty prompt screen that hands off to the
/// same multi-turn [AIChatWidget] the chapter reader's "Ask" sheet uses once
/// the first question is sent.
class BibleAskAiWidget extends StatefulWidget {
  const BibleAskAiWidget({super.key});

  @override
  State<BibleAskAiWidget> createState() => _BibleAskAiWidgetState();
}

class _BibleAskAiWidgetState extends State<BibleAskAiWidget> {
  static const _suggestions = [
    'What does the Bible say about anxiety?',
    'Give me a verse for encouragement today',
    'Explain the parable of the prodigal son',
  ];

  final _questionController = TextEditingController();
  String? _question;
  // Bumped on "New chat" so AIChatWidget remounts with fresh history.
  int _chatGeneration = 0;

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  void _ask(String question) {
    final trimmed = question.trim();
    if (trimmed.isEmpty) return;
    FocusScope.of(context).unfocus();
    _questionController.clear();
    setState(() => _question = trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final theme = FlutterFlowTheme.of(context);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: theme.primaryBackground,
        body: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
                24.0, 16.0, 24.0, 16.0 + bibleTabBottomClearance(context)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Ask AI',
                        style: GoogleFonts.interTight(
                          color: theme.primaryText,
                          fontSize: 28.0,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (_question != null)
                      TextButton.icon(
                        onPressed: () => setState(() {
                          _question = null;
                          _chatGeneration++;
                        }),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('New chat'),
                      ),
                  ],
                ),
                const SizedBox(height: 12.0),
                Expanded(
                  child: _question == null
                      ? _buildPrompt(theme)
                      : AIChatWidget(
                          key: ValueKey(_chatGeneration),
                          initialQuestion: _question!,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrompt(FlutterFlowTheme theme) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Text(
          'Ask a question about faith, scripture or life.',
          style: GoogleFonts.inter(color: theme.secondaryText, fontSize: 14.0),
        ),
        const SizedBox(height: 16.0),
        TextField(
          controller: _questionController,
          minLines: 1,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.send,
          onSubmitted: _ask,
          style: GoogleFonts.inter(color: theme.primaryText, fontSize: 15.0),
          decoration: InputDecoration(
            hintText: 'Type your question...',
            filled: true,
            fillColor: theme.secondaryBackground,
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: theme.alternate),
              borderRadius: BorderRadius.circular(16.0),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: theme.primary, width: 2.0),
              borderRadius: BorderRadius.circular(16.0),
            ),
            suffixIcon: IconButton(
              icon: Icon(Icons.send_rounded, color: theme.primary),
              onPressed: () => _ask(_questionController.text),
            ),
          ),
        ),
        const SizedBox(height: 24.0),
        Text(
          'Try asking',
          style: GoogleFonts.interTight(
            color: theme.primaryText,
            fontSize: 15.0,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8.0),
        for (final suggestion in _suggestions)
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Material(
              color: theme.secondaryBackground,
              borderRadius: BorderRadius.circular(16.0),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.0),
                ),
                leading: Icon(Icons.auto_awesome_rounded, color: theme.primary),
                title: Text(
                  suggestion,
                  style: GoogleFonts.inter(
                      color: theme.primaryText, fontSize: 14.0),
                ),
                onTap: () => _ask(suggestion),
              ),
            ),
          ),
      ],
    );
  }
}
