import '../database.dart';

class VerseHighlightsTable extends SupabaseTable<VerseHighlightsRow> {
  @override
  String get tableName => 'VerseHighlights';

  @override
  VerseHighlightsRow createRow(Map<String, dynamic> data) =>
      VerseHighlightsRow(data);
}

class VerseHighlightsRow extends SupabaseDataRow {
  VerseHighlightsRow(super.data);

  @override
  SupabaseTable get table => VerseHighlightsTable();

  String get uuid => getField<String>('UUID')!;
  set uuid(String value) => setField<String>('UUID', value);

  String get userId => getField<String>('user_id')!;
  set userId(String value) => setField<String>('user_id', value);

  // "<chapterId>:<verseNumber>" (e.g. "JHN.3:16") — unique per user, so
  // re-highlighting the same verse upserts rather than duplicating.
  String get verseKey => getField<String>('verse_key')!;
  set verseKey(String value) => setField<String>('verse_key', value);

  String? get bibleId => getField<String>('bible_id');
  set bibleId(String? value) => setField<String>('bible_id', value);

  String? get version => getField<String>('version');
  set version(String? value) => setField<String>('version', value);

  String? get chapterId => getField<String>('chapter_id');
  set chapterId(String? value) => setField<String>('chapter_id', value);

  String? get verseNumber => getField<String>('verse_number');
  set verseNumber(String? value) => setField<String>('verse_number', value);

  String? get reference => getField<String>('reference');
  set reference(String? value) => setField<String>('reference', value);

  String? get verseText => getField<String>('verse_text');
  set verseText(String? value) => setField<String>('verse_text', value);

  int? get color => getField<int>('color');
  set color(int? value) => setField<int>('color', value);

  DateTime get highlightedAt => getField<DateTime>('highlighted_at')!;
  set highlightedAt(DateTime value) =>
      setField<DateTime>('highlighted_at', value);
}
