/// Short (~20 second) first-person messages played when the user presses play
/// on the mood wheel. These are original words written in Jesus' voice and
/// inspired by the passages in [inspiredBy]; they are not direct quotations.
///
/// The audio for each is pre-recorded (ElevenLabs, voice "Bill") into
/// [audioAsset]. If you change a [text], regenerate its MP3 so they match.
class MoodMessage {
  const MoodMessage({
    required this.text,
    required this.inspiredBy,
    required this.audioAsset,
  });

  final String text;
  final String inspiredBy;
  final String audioAsset;
}

const Map<String, MoodMessage> kMoodMessages = {
  'Joyful': MoodMessage(
    audioAsset: 'assets/audios/mood_joyful.mp3',
    text: 'My child, I see the joy in your heart today, and I rejoice with '
        'you. I have told you these things so that my joy may be in you, and '
        'your joy may be full. Carry this gladness gently. Share it freely. '
        'And remember, no one can take away the joy I give you.',
    inspiredBy: 'John 15:11, John 16:22',
  ),
  'Hopeful': MoodMessage(
    audioAsset: 'assets/audios/mood_hopeful.mp3',
    text: 'My child, I know the hope that is stirring within you. Hold on to '
        'it. In this world you will have trouble, but take heart, I have '
        'overcome the world. I am making all things new. And I am with you '
        'always, every step of the way.',
    inspiredBy: 'John 16:33, Revelation 21:5, Matthew 28:20',
  ),
  'Peaceful': MoodMessage(
    audioAsset: 'assets/audios/mood_peaceful.mp3',
    text: 'My child, be still. I am with you in this quiet moment. Let go of '
        'what weighs on you, and rest in me. My peace is not like the '
        "world's peace. It stays. Breathe, and know that you are held.",
    inspiredBy: 'John 14:27, Matthew 11:28',
  ),
  'Grateful': MoodMessage(
    audioAsset: 'assets/audios/mood_grateful.mp3',
    text: 'My child, your thankful heart is precious to me. Like the one who '
        'returned to give thanks, you have seen how much you are given. Look '
        'at the birds of the air. Your Father feeds them, and you are worth '
        'far more. Rest in that, and let your gratitude overflow.',
    inspiredBy: 'Luke 17:15-16, Matthew 6:26',
  ),
};
