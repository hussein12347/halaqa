// Tests for the recitation screen's own pieces: the dataset join table and its citations,
// the validated-only feedback view, the heard-tokens view and the screen itself.
//
// These tests need no model download and no microphone. The engine's published vectors run
// in `test/feedback_engine_test.dart`.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:halaqa/feedback/engine.dart';
import 'package:halaqa/feedback/reference_table.dart';
import 'package:halaqa/feedback/take_feedback.dart';
import 'package:halaqa/recitation/recitation_screen.dart';

const String _sampleTableJson = '''
{
  "version": 1,
  "ayat": {
    "1:1": {
      "t": "بِسْمِ ٱللَّهِ",
      "m": [
        [6, "fixed2", [2], "R180_TABEEI", null],
        [19, "free", [2, 3, 4, 5, 6], "R189_AARED", "R189_AARED"]
      ],
      "g": [[5, "R133_R160_IDGHAM_KAMIL"], [9, null]],
      "q": [[15, "R201_QALQALAH_KUBRA"]]
    },
    "112:1": {
      "t": "قُلْ هُوَ ٱللَّهُ أَحَدٌ",
      "m": [[8, "fixed2", [2], "R180_TABEEI", null]],
      "g": [[7, "R133_R160_IDGHAM_KAMIL"]],
      "q": [[15, "R201_QALQALAH_KUBRA"]]
    }
  },
  "rules": {
    "R180_TABEEI": {
      "name_ar": "المد الطبيعي",
      "name_en": "natural lengthening",
      "row": {
        "rule_id": "R180_TABEEI",
        "n": 1,
        "cited": "المد الطبيعي حرفان",
        "status": "located",
        "work": "Tuhfat al-Atfal",
        "work_ar": "تحفة الأطفال",
        "author": "al-Jamzuri",
        "page": "8",
        "excerpt": "excerpt text",
        "url": "https://example.test/8"
      }
    },
    "R189_AARED": {
      "name_ar": "المد العارض للسكون",
      "name_en": "lengthening before the stop",
      "row": {
        "rule_id": "R189_AARED",
        "n": 2,
        "status": "bayt",
        "work": "Tuhfat al-Atfal",
        "work_ar": "تحفة الأطفال",
        "author": "al-Jamzuri",
        "page": "9",
        "bayt": "وعارض للسكون",
        "url": "https://example.test/9"
      }
    },
    "R_CANDIDATE": {
      "name_ar": "قاعدة مرشحة",
      "name_en": "candidate row rule",
      "row": {
        "rule_id": "R_CANDIDATE",
        "n": 3,
        "status": "candidate",
        "cited": "should never be shown",
        "work": "Never Shown Work",
        "url": "https://example.test/never"
      }
    },
    "R_NO_ROW": {
      "name_ar": "قاعدة بلا صف",
      "name_en": "rule without a row",
      "row": null
    }
  }
}
''';

/// A synthetic finished take whose flags cover every validated check the screen shows, plus
/// experimental checks that the view must leave out.
FeedbackResult _sampleResult() {
  return FeedbackResult(
    path: const [4, 31],
    pathWord: const [0, 0],
    sites: const [
      EngineSite(
        i: 0,
        window: [4, 31],
        word: 0,
        classes: {
          'vowel_sub': SiteClassScore(
            alternative: [3, 31],
            label: 'sub0:b',
            llrLogProbs: 3.0,
            llrInter1: 2.5,
            fused: 2.8,
          ),
        },
        flagged: {
          'strict': SiteFlags(classes: ['vowel_sub'], siteClass: 'vowel_sub'),
          'balanced': SiteFlags(classes: [], siteClass: null),
        },
      ),
    ],
    words: const [
      EngineWordScore(
        word: 0,
        fused: 4.2,
        label: 'del0',
        className: 'cons_del',
        flagged: {'strict': true, 'balanced': false},
      ),
    ],
    spans: const [
      [0, 0, 5],
      [1, 5, 10],
    ],
    madd: const EngineMadd(
      shortVowelMedianFrames: 5,
      items: [
        MaddItem(
          i: 19,
          maddClass: 'free',
          scoring: [2, 3, 4, 5, 6],
          aaredAtStop: true,
          ratio: 8.0,
          count: {'strict': 2, 'balanced': 2},
          flagged: {'strict': true, 'balanced': false},
        ),
        MaddItem(
          i: 6,
          maddClass: 'fixed2',
          scoring: [2],
          aaredAtStop: false,
          ratio: 2.0,
          count: {'strict': 2, 'balanced': 2},
          flagged: {'strict': false, 'balanced': false},
        ),
      ],
    ),
    // Experimental / off checks may be flagged by the engine only when chosen; the screen
    // does not choose them and its view must not show them.
    qalqalah: const [
      QalqalahScore(i: 15, pBurst: 0.1, flagged: {'strict': true, 'balanced': true}),
    ],
    gemination: const [
      GeminationScore(i: 5, pHeld: 0.1, flagged: {'strict': true, 'balanced': true}),
    ],
    siteSets: const ['strict', 'balanced'],
    wordSets: const ['strict', 'balanced'],
    lengthSets: const ['strict', 'balanced'],
  );
}

void main() {
  group('reference table and citations', () {
    late ReferenceTable table;

    setUpAll(() {
      table = ReferenceTable.parse(_sampleTableJson);
    });

    test('parses ayat, text, madd, geminate and qalqalah entries', () {
      expect(table.surahNumbers, [1, 112]);
      expect(table.ayahsOf(1), [1]);
      expect(table.ayahsOf(112), [1]);

      final ayah = table.ayah(1, 1)!;
      expect(ayah.text, 'بِسْمِ ٱللَّهِ');
      expect(ayah.madd, hasLength(2));
      expect(ayah.madd.first.unit, 6);
      expect(ayah.madd.first.maddClass, 'fixed2');
      expect(ayah.madd.first.scoring, [2]);
      expect(ayah.madd[1].maddClass, 'free');
      expect(ayah.madd[1].scoring, [2, 3, 4, 5, 6]);
      expect(ayah.geminate.map((e) => e.unit), [5, 9]);
      expect(ayah.geminate.first.rule, 'R133_R160_IDGHAM_KAMIL');
      expect(ayah.geminate[1].rule, isNull);
      expect(ayah.qalqalah.single.unit, 15);
      expect(ayah.qalqalah.single.rule, 'R201_QALQALAH_KUBRA');
    });

    test('madd citation rule follows aaredAtStop and never falls back to R189', () {
      final ayah = table.ayah(1, 1)!;
      // fixed2 at the stop: the entry's own rule.
      expect(ayah.madd[0].citationRuleId(aaredAtStop: false), 'R180_TABEEI');
      // The free reading at the stop uses the phone's aared rule when it carries one.
      expect(ayah.madd[1].citationRuleId(aaredAtStop: true), 'R189_AARED');
      expect(ayah.madd[1].citationRuleId(aaredAtStop: false), 'R189_AARED');
      // With no aared rule carried, the stop reading has no citation.
      const noAared = MaddEntry(
        unit: 3,
        maddClass: 'free',
        scoring: [2, 3, 4, 5, 6],
        rule: 'R180_TABEEI',
        aaredRule: null,
      );
      expect(noAared.citationRuleId(aaredAtStop: true), isNull);
      expect(noAared.citationRuleId(aaredAtStop: false), 'R180_TABEEI');
    });

    test('citation status words only for the four acceptable statuses', () {
      expect(citationStatusWords('quoted'), 'The quoted words are on this page');
      expect(citationStatusWords('bayt'), 'The cited bayt is on this page');
      expect(citationStatusWords('on_cited_page'), "This page holds the rule's terms");
      expect(citationStatusWords('located'), "Found in this work by the rule's terms");
      for (final status in ['candidate', 'not_found', 'note', '']) {
        expect(citationStatusWords(status), isNull);
      }
    });

    test('rules keep their names and first acceptable row', () {
      final rule = table.rule('R180_TABEEI')!;
      expect(rule.nameAr, 'المد الطبيعي');
      expect(rule.nameEn, 'natural lengthening');
      expect(rule.row!.statusCode, 'located');
      expect(rule.row!.workAr, 'تحفة الأطفال');
      expect(table.rule('R_NO_ROW')!.row, isNull);
      expect(table.rule(null), isNull);
    });

    test('the shipped assets/reference_table.json parses', () async {
      // Runs in the Flutter test binding where the declared asset is bundled.
      final source = await rootBundle.loadString('assets/reference_table.json');
      final shipped = ReferenceTable.parse(source);
      expect(shipped.surahNumbers, hasLength(114));
      expect(shipped.ayah(1, 1)?.text, isNotEmpty);
      expect(shipped.ayah(1, 1)?.madd, isNotEmpty);
      expect(shipped.rule('R180_TABEEI')?.row, isNotNull);
    });
  });

  group('validated feedback view', () {
    test('maps site, madd and word flags and ignores experimental checks', () {
      final table = ReferenceTable.parse(_sampleTableJson);
      final view = TakeFeedbackView.from(
        result: _sampleResult(),
        table: table,
        surah: 1,
        ayah: 1,
        tokenNames: defaultTokenNames,
      );

      expect(view.sites, hasLength(1));
      final site = view.sites.single;
      expect(site.wordNumber, 1);
      expect(site.siteClass, 'vowel_sub');
      expect(site.heard(defaultTokenNames), 'ب a');
      expect(site.expected(defaultTokenNames), 'ت a');

      expect(view.madd, hasLength(1));
      final madd = view.madd.single;
      expect(madd.item.i, 19);      expect(madd.ruleId, 'R189_AARED');
      expect(madd.rule?.nameEn, 'lengthening before the stop');
      expect(madd.heardCount, 2);
      expect(madd.acceptedCounts, [2, 3, 4, 5, 6]);

      expect(view.flaggedWords, hasLength(1));
      expect(view.flaggedWords.single.word, 0);
      // 1 site + 1 madd + 1 word; the experimental qalqalah/gemination flags are not counted.
      expect(view.flagCount, 3);
      expect(view.isEmpty, isFalse);
    });

    test('a take with no validated flags is empty', () {
      const result = FeedbackResult(
        path: [2, 31],
        pathWord: [0, 0],
        sites: [],
        words: [],
        spans: [],
        madd: EngineMadd(shortVowelMedianFrames: null, items: []),
        qalqalah: [],
        gemination: [],
        siteSets: ['strict'],
        wordSets: ['strict'],
        lengthSets: ['strict'],
      );
      final table = ReferenceTable.parse(_sampleTableJson);
      final view = TakeFeedbackView.from(
        result: result,
        table: table,
        surah: 1,
        ayah: 1,
        tokenNames: defaultTokenNames,
      );
      expect(view.isEmpty, isTrue);
      expect(view.flagCount, 0);
    });
  });

  group('widgets', () {
    Widget host(Widget child) => MaterialApp(
          theme: ThemeData(useMaterial3: true),
          home: Scaffold(body: child),
        );

    testWidgets('heard tokens: settled tokens normal, tail dimmed, bars as gaps', (tester) async {
      await tester.pumpWidget(host(const HeardTokensView(
        tokens: ['b', 'a', '|', 's', 'u'],
        settled: 2,
      )));
      expect(find.text('|'), findsNothing);
      expect(find.text('b'), findsOneWidget);
      expect(find.text('s'), findsOneWidget);

      double opacityOf(String token) {
        final opacity = tester.widget<Opacity>(
          find.ancestor(of: find.text(token), matching: find.byType(Opacity)),
        );
        return opacity.opacity;
      }

      expect(opacityOf('b'), 1.0);
      expect(opacityOf('a'), 1.0);
      expect(opacityOf('s'), lessThan(1.0));
      expect(opacityOf('u'), lessThan(1.0));
    });

    testWidgets('feedback report shows validated flags, citation and disclaimer', (tester) async {
      final table = ReferenceTable.parse(_sampleTableJson);
      final view = TakeFeedbackView.from(
        result: _sampleResult(),
        table: table,
        surah: 1,
        ayah: 1,
        tokenNames: defaultTokenNames,
      );
      await tester.pumpWidget(host(SingleChildScrollView(
        child: FeedbackReportView(view: view, tokenNames: defaultTokenNames),
      )));

      expect(find.textContaining('Automatic tajweed feedback can be wrong.'), findsOneWidget);
      expect(find.text('Places flagged for another look'), findsOneWidget);
      expect(find.text('Word 1 · a different vowel was heard'), findsOneWidget);
      expect(find.textContaining('The model heard "ب a" where the ayah has "ت a".'), findsOneWidget);

      expect(find.text('Lengthening (madd)'), findsOneWidget);
      expect(
        find.text('The model counted 2 counts here; this place is read with 2, 3, 4, 5, 6 counts.'),
        findsOneWidget,
      );

      // Under the lengthening flag: the rule name and first acceptable row, with status in words.
      expect(find.text('Where the books state this rule'), findsOneWidget);
      expect(find.text('المد العارض للسكون'), findsOneWidget);
      expect(find.text('lengthening before the stop'), findsOneWidget);
      expect(find.text('The cited bayt is on this page'), findsOneWidget);
      expect(find.text('تحفة الأطفال'), findsOneWidget);
      expect(find.text('Bayt وعارض للسكون'), findsOneWidget);

      expect(find.text('Per-word check'), findsOneWidget);
      expect(find.text('Word 1'), findsOneWidget);
      expect(find.textContaining('a consonant was left out'), findsOneWidget);

      // Experimental checks are never shown by this screen, and no wording is a ruling.
      expect(find.textContaining('Qalqalah'), findsNothing);
      expect(find.textContaining('Shadda'), findsNothing);
      expect(find.textContaining('not validated'), findsNothing);
      expect(find.textContaining('correct'), findsNothing);
      expect(find.textContaining('mistake'), findsNothing);
    });

    testWidgets('citation block with a candidate row shows the rule names alone', (tester) async {
      final table = ReferenceTable.parse(_sampleTableJson);
      await tester.pumpWidget(host(SingleChildScrollView(
        child: CitationBlock(rule: table.rule('R_CANDIDATE')),
      )));

      expect(find.text('Where the books state this rule'), findsOneWidget);
      expect(find.text('قاعدة مرشحة'), findsOneWidget);
      expect(find.text('candidate row rule'), findsOneWidget);
      expect(find.text('Never Shown Work'), findsNothing);
      expect(find.text('should never be shown'), findsNothing);
      expect(find.text('https://example.test/never'), findsNothing);
    });

    testWidgets('citation block with no row shows the rule names alone', (tester) async {
      final table = ReferenceTable.parse(_sampleTableJson);
      await tester.pumpWidget(host(SingleChildScrollView(
        child: CitationBlock(rule: table.rule('R_NO_ROW')),
      )));

      expect(find.text('Where the books state this rule'), findsOneWidget);
      expect(find.text('قاعدة بلا صف'), findsOneWidget);
      expect(find.text('rule without a row'), findsOneWidget);
    });

    testWidgets('recitation screen starts without a key and says so', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: RecitationScreen()));
      await tester.pump();

      expect(find.text('Halaqa'), findsOneWidget);
      expect(find.text('Ayah to recite'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Recite'), findsOneWidget);
      expect(find.text('What the model heard'), findsOneWidget);
      expect(find.text('App key missing'), findsOneWidget);
      // Without a key no SDK call is made and the buttons stay disabled.
      final recite = tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Recite'));
      expect(recite.onPressed, isNull);
    });
  });
}
