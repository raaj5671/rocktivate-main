import '/backend/api_requests/api_calls.dart';

/// Verses for a Discovery topic, in the reader's translation: a few
/// hand-picked [keyVerses], then every verse that uses one of the topic's
/// words ([allVerses], in Bible order, key verses left out).
///
/// Each verse is a map with the same fields the Bible API's search returns
/// (`id`, `reference`, `text`, `chapterId`), so search results and topic
/// results open the same way.
class TopicVerses {
  const TopicVerses(this.keyVerses, this.allVerses);
  final List<Map<String, dynamic>> keyVerses;
  final List<Map<String, dynamic>> allVerses;
}

/// Words searched for each topic. A topic's name is often not the Bible's
/// word for it ("anxiety" is not in the KJV at all), so each lists the
/// words translations actually use, older and modern. Search matches a
/// word's forms too ("worry" finds "worried"), so those are not repeated;
/// archaic forms like "loveth" are not matched and are listed.
const kTopicSearchTerms = <String, List<String>>{
  'Love': ['love', 'loveth', 'lovest', 'lovingkindness', 'beloved', 'charity'],
  'Anxiety': ['anxious', 'anxiety', 'worry', 'fret', 'troubled'],
  'Anger': ['anger', 'angry', 'wrath', 'rage', 'fury'],
  'Hope': ['hope', 'hopeth'],
  'Depression': [
    'despair',
    'downcast',
    'brokenhearted',
    'discouraged',
    'heaviness',
    'sorrowful',
  ],
  'Peace': ['peace', 'peaceable'],
  'Fear': ['fear', 'afraid', 'feareth', 'fearful'],
  'Stress': ['burden', 'weary', 'distress', 'overwhelmed'],
  'Patience': ['patience', 'patient', 'patiently', 'longsuffering'],
  'Temptation': ['temptation', 'tempted', 'tempt', 'tempter', 'enticed'],
  'Pride': ['pride', 'proud', 'haughty', 'arrogant', 'arrogance', 'boast'],
  'Doubt': ['doubt', 'doubting', 'unbelief', 'waver', 'wavering'],
  'Joy': ['joy', 'rejoice', 'glad', 'gladness', 'joyful'],
  'Jealousy': ['jealousy', 'jealous', 'envy', 'envious', 'envying', 'covet'],
  'Loss': ['mourn', 'grief', 'grieve', 'weep', 'bereaved', 'sorrow'],
  'Healing': ['heal', 'healing', 'healeth', 'cure'],
};

/// Hand-picked verses shown first for each topic, as Bible API verse ids.
/// They are the best-known passages on the topic, including ones that do
/// not use its words (Philippians 4:6 in the KJV reads "Be careful for
/// nothing").
const kTopicKeyVerses = <String, List<String>>{
  'Love': [
    'JHN.3.16',
    'ROM.5.8',
    'ROM.8.39',
    '1CO.13.4',
    '1CO.13.13',
    'JHN.15.13',
    '1JN.4.8',
    '1JN.4.19'
  ],
  'Anxiety': [
    'PHP.4.6',
    'PHP.4.7',
    '1PE.5.7',
    'MAT.6.34',
    'JHN.14.27',
    'ISA.41.10',
    'PSA.94.19',
    'PRO.12.25'
  ],
  'Anger': [
    'EPH.4.26',
    'JAS.1.19',
    'JAS.1.20',
    'PRO.15.1',
    'PRO.29.11',
    'ECC.7.9',
    'COL.3.8',
    'PSA.37.8'
  ],
  'Hope': [
    'ROM.15.13',
    'JER.29.11',
    'HEB.11.1',
    'ROM.5.5',
    'ISA.40.31',
    'LAM.3.24',
    'HEB.6.19',
    'PSA.42.11'
  ],
  'Depression': [
    'PSA.34.18',
    'PSA.42.11',
    'PSA.147.3',
    'MAT.11.28',
    'ISA.41.10',
    'DEU.31.8',
    'PSA.40.1',
    '2CO.4.8'
  ],
  'Peace': [
    'JHN.14.27',
    'PHP.4.7',
    'ISA.26.3',
    'JHN.16.33',
    'ROM.5.1',
    'COL.3.15',
    'NUM.6.26',
    '2TH.3.16'
  ],
  'Fear': [
    'ISA.41.10',
    '2TI.1.7',
    'PSA.23.4',
    'PSA.27.1',
    'PSA.56.3',
    'JOS.1.9',
    'DEU.31.6',
    '1JN.4.18'
  ],
  'Stress': [
    'MAT.11.28',
    'PSA.55.22',
    '1PE.5.7',
    'PHP.4.6',
    'JHN.14.27',
    'PSA.46.1',
    '2CO.12.9',
    'ISA.40.29'
  ],
  'Patience': [
    'GAL.6.9',
    'ROM.12.12',
    'JAS.1.4',
    'PSA.37.7',
    'ECC.7.8',
    'ISA.40.31',
    'COL.3.12',
    'ROM.8.25'
  ],
  'Temptation': [
    '1CO.10.13',
    'JAS.1.12',
    'JAS.1.13',
    'MAT.26.41',
    'HEB.2.18',
    'HEB.4.15',
    'JAS.4.7',
    '2PE.2.9'
  ],
  'Pride': [
    'PRO.16.18',
    'JAS.4.6',
    'PRO.11.2',
    'PHP.2.3',
    '1PE.5.5',
    'PRO.29.23',
    'MIC.6.8',
    'ROM.12.3'
  ],
  'Doubt': [
    'JAS.1.6',
    'MRK.9.24',
    'MAT.14.31',
    'JHN.20.27',
    'MAT.21.21',
    'MRK.11.23',
    'HEB.11.6',
    'PRO.3.5'
  ],
  'Joy': [
    'NEH.8.10',
    'PSA.16.11',
    'ROM.15.13',
    'JHN.15.11',
    'PHP.4.4',
    'JAS.1.2',
    'PSA.30.5',
    'GAL.5.22'
  ],
  'Jealousy': [
    'PRO.14.30',
    'JAS.3.16',
    '1CO.13.4',
    'GAL.5.26',
    'PRO.27.4',
    'EXO.20.17',
    '1CO.3.3',
    'ROM.13.13'
  ],
  'Loss': [
    'PSA.34.18',
    'MAT.5.4',
    'REV.21.4',
    'JHN.11.25',
    '2CO.1.3',
    '1TH.4.13',
    'PSA.147.3',
    'ROM.8.28'
  ],
  'Healing': [
    'JER.17.14',
    'PSA.147.3',
    'ISA.53.5',
    'JAS.5.16',
    'EXO.15.26',
    'PSA.103.3',
    '3JN.1.2',
    'JER.30.17'
  ],
};

// Protestant canon order of the Bible API's book ids, for sorting results.
const _kBookOrder = [
  'GEN',
  'EXO',
  'LEV',
  'NUM',
  'DEU',
  'JOS',
  'JDG',
  'RUT',
  '1SA',
  '2SA',
  '1KI',
  '2KI',
  '1CH',
  '2CH',
  'EZR',
  'NEH',
  'EST',
  'JOB',
  'PSA',
  'PRO',
  'ECC',
  'SNG',
  'ISA',
  'JER',
  'LAM',
  'EZK',
  'DAN',
  'HOS',
  'JOL',
  'AMO',
  'OBA',
  'JON',
  'MIC',
  'NAM',
  'HAB',
  'ZEP',
  'HAG',
  'ZEC',
  'MAL',
  'MAT',
  'MRK',
  'LUK',
  'JHN',
  'ACT',
  'ROM',
  '1CO',
  '2CO',
  'GAL',
  'EPH',
  'PHP',
  'COL',
  '1TH',
  '2TH',
  '1TI',
  '2TI',
  'TIT',
  'PHM',
  'HEB',
  'JAS',
  '1PE',
  '2PE',
  '1JN',
  '2JN',
  '3JN',
  'JUD',
  'REV',
];

const _kPageSize = 200; // the most the search endpoint returns at once

// Results already loaded this session, by "<bibleId>|<topic>".
final _cache = <String, TopicVerses>{};

Future<TopicVerses> fetchTopicVerses(String bibleId, String topic) async {
  final cacheKey = '$bibleId|$topic';
  final cached = _cache[cacheKey];
  if (cached != null) return cached;

  final terms = kTopicSearchTerms[topic] ?? [topic.toLowerCase()];
  final keyIds = kTopicKeyVerses[topic] ?? const <String>[];

  final results = await Future.wait([
    Future.wait(keyIds.map((id) => _fetchVerse(bibleId, id))),
    Future.wait(terms.map((term) => _searchAll(bibleId, term))),
  ]);
  final keyVerses = (results[0] as List<Map<String, dynamic>?>)
      .whereType<Map<String, dynamic>>()
      .toList();
  final termResults = results[1] as List<List<Map<String, dynamic>>?>;

  // Every search failed (offline, or the API is down): report it rather
  // than cache an empty topic.
  if (termResults.every((r) => r == null) && keyVerses.isEmpty) {
    throw Exception('Topic search failed');
  }

  final seen = keyVerses.map((v) => v['id']).toSet();
  final allVerses = <Map<String, dynamic>>[];
  for (final verses in termResults.whereType<List<Map<String, dynamic>>>()) {
    for (final verse in verses) {
      if (seen.add(verse['id'])) allVerses.add(verse);
    }
  }
  allVerses.sort((a, b) => _compareIds(a['id'], b['id']));

  final topicVerses = TopicVerses(keyVerses, allVerses);
  // Don't keep a partial result: a failed word would stay missing.
  if (termResults.every((r) => r != null)) _cache[cacheKey] = topicVerses;
  return topicVerses;
}

/// Every verse matching [term], fetched page by page. Null if it failed.
Future<List<Map<String, dynamic>>?> _searchAll(
    String bibleId, String term) async {
  Future<dynamic> page(int offset) async {
    final response = await BibleAPIGroup.searchCall.call(
      bibleID: bibleId,
      query: term,
      limit: _kPageSize,
      offset: offset,
      fuzziness: '0',
      sort: 'canonical',
    );
    if (!response.succeeded) throw Exception('Search failed: $term');
    return response.jsonBody;
  }

  try {
    final first = await page(0);
    final total = BibleAPIGroup.searchCall.total(first) ?? 0;
    final rest = await Future.wait([
      for (var offset = _kPageSize; offset < total; offset += _kPageSize)
        page(offset),
    ]);
    return [
      for (final body in [first, ...rest])
        for (final verse in BibleAPIGroup.searchCall.verses(body) ?? const [])
          if (verse is Map) Map<String, dynamic>.from(verse),
    ];
  } catch (_) {
    return null;
  }
}

/// One verse as plain text, or null if this translation doesn't have it.
Future<Map<String, dynamic>?> _fetchVerse(
    String bibleId, String verseId) async {
  try {
    final response = await BibleAPIGroup.verseCall.call(
      bibleID: bibleId,
      verseID: verseId,
      plainText: true,
    );
    if (!response.succeeded) return null;
    final body = response.jsonBody;
    final text = BibleAPIGroup.verseCall.content(body)?.trim() ?? '';
    final reference = BibleAPIGroup.verseCall.reference(body);
    if (text.isEmpty || reference == null) return null;
    return {
      'id': verseId,
      'reference': reference,
      'text': text,
      'chapterId': BibleAPIGroup.verseCall.chapterId(body) ??
          verseId.substring(0, verseId.lastIndexOf('.')),
    };
  } catch (_) {
    return null;
  }
}

// Orders verse ids like "PSA.23.4" by book, chapter, then verse. Unknown
// books (e.g. the Apocrypha in some translations) go last.
int _compareIds(dynamic a, dynamic b) {
  List<int> key(dynamic id) {
    final parts = id.toString().split('.');
    final book = _kBookOrder.indexOf(parts.first);
    int n(int i) => i < parts.length ? int.tryParse(parts[i]) ?? 0 : 0;
    return [book < 0 ? _kBookOrder.length : book, n(1), n(2)];
  }

  final ka = key(a), kb = key(b);
  for (var i = 0; i < 3; i++) {
    if (ka[i] != kb[i]) return ka[i].compareTo(kb[i]);
  }
  return 0;
}
