import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

// Fallback verse used if the network fetch fails or times out, so the card
// never sits empty.
const _kFallbackVerseText =
    'For I know the plans I have for you, declares the LORD, plans to '
    'prosper you and not to harm you, plans to give you hope and a future.';
const _kFallbackVerseReference = 'Jeremiah 29:11';

/// "Verse of the Day" card — a fixed daily Bible verse, independent of the
/// mood wheel above it. Replaces the old mood-driven "Your Blessing for
/// Today" card and its (unimplemented) audio-playback affordance.
class VerseOfDayCard extends StatefulWidget {
  const VerseOfDayCard({super.key});

  @override
  State<VerseOfDayCard> createState() => _VerseOfDayCardState();
}

class _VerseOfDayCardState extends State<VerseOfDayCard> {
  String _verseText = _kFallbackVerseText;
  String _verseReference = _kFallbackVerseReference;

  @override
  void initState() {
    super.initState();
    _loadVerse();
  }

  Future<void> _loadVerse() async {
    try {
      final response = await http
          .get(Uri.parse(
              'https://beta.ourmanna.com/api/v1/get?format=json&order=daily'))
          .timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final details = (data['verse'] as Map<String, dynamic>)['details']
            as Map<String, dynamic>;
        final text = details['text'] as String?;
        final reference = details['reference'] as String?;
        if (mounted && text != null && reference != null) {
          setState(() {
            _verseText = _stripSurroundingQuotes(text);
            _verseReference = reference;
          });
        }
      }
    } catch (_) {
      // Fetch failed or timed out; the fallback verse stays on screen.
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24.0),
      child: SizedBox(
        height: 154.0,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/splash_background.jpg',
              fit: BoxFit.cover,
            ),
            // Bottom scrim so the label/quote/reference stay legible over
            // the full photo, which is otherwise shown uncropped by any
            // opaque panel.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.0),
                      Colors.black.withValues(alpha: 0.55),
                    ],
                    stops: const [0.35, 1.0],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'VERSE OF THE DAY',
                    style: GoogleFonts.inter(
                      color: const Color(0xFFE7B978),
                      fontSize: 11.0,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                      shadows: const [
                        Shadow(color: Colors.black45, blurRadius: 4.0),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    '"$_verseText"',
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 14.0,
                      fontStyle: FontStyle.italic,
                      height: 1.3,
                      shadows: const [
                        Shadow(color: Colors.black45, blurRadius: 4.0),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6.0),
                  Text(
                    _verseReference,
                    style: GoogleFonts.interTight(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      shadows: const [
                        Shadow(color: Colors.black45, blurRadius: 4.0),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// The ourmanna API's "daily" verse (unlike its "random" one) sometimes
// comes back already wrapped in quote marks; the card adds its own, so any
// existing ones are stripped first to avoid a doubled-up '""...""'.
String _stripSurroundingQuotes(String text) {
  final trimmed = text.trim();
  const quoteChars = {'"', '“', '”'};
  final start = quoteChars.contains(trimmed.isEmpty ? '' : trimmed[0]) ? 1 : 0;
  final end = trimmed.isNotEmpty &&
          quoteChars.contains(trimmed[trimmed.length - 1])
      ? trimmed.length - 1
      : trimmed.length;
  return start < end ? trimmed.substring(start, end) : trimmed;
}
