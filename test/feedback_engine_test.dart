// The engine vectors of the loaded model's calibration (TajweedFormer V4 4.0.0,
// calibration SHA-256 747b7b4cff040efbd46b2ef709f9344c35771b109a4ca1bee1e52b65a5bd991c).
// Every case with heads (its own or through heads_from) runs through the app's feedback engine
// and every number and flag is compared with the published vectors at their tolerances.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:halaqa/feedback/engine.dart';

void main() {
  final fixtureFile = File(
    'test/fixtures/engine/747b7b4cff040efbd46b2ef709f9344c35771b109a4ca1bee1e52b65a5bd991c.json',
  );

  test('feedback engine matches every published engine vector with heads', () {
    final doc = jsonDecode(fixtureFile.readAsStringSync()) as Map<String, dynamic>;
    final calibrationJson = doc['calibration'] as String;
    final tolerance = doc['tolerance'] as Map<String, dynamic>;
    final llrTol = (tolerance['llr'] as num).toDouble();
    final probTol = (tolerance['probability'] as num).toDouble();
    final ratioTol = (tolerance['ratio'] as num).toDouble();

    final cases = (doc['cases'] as List).cast<Map<String, dynamic>>();
    final byId = {for (final c in cases) c['id'] as String: c};

    EngineHeads headsOf(Map<String, dynamic> heads) {
      EngineHead head(String name) {
        final h = heads[name] as Map<String, dynamic>;
        return EngineHead.fromFloat32Base64(
          h['frames'] as int,
          h['classes'] as int,
          h['float32le_base64'] as String,
        );
      }

      return EngineHeads(
        logProbs: head('log_probs'),
        inter1LogProbs: head('inter1_log_probs'),
        timingLogProbs: head('timing_log_probs'),
        attrQalqalah: head('attr_qalqalah'),
        gem: head('gem'),
      );
    }

    final failures = <String>[];
    var checked = 0;

    for (final c in cases) {
      Map<String, dynamic>? source = c;
      if (c['heads'] == null) {
        final from = c['heads_from'];
        if (from == null) continue;
        source = byId[from as String];
      }
      final heads = source!['heads'] as Map<String, dynamic>;
      final input = c['input'] as Map<String, dynamic>;
      final changes = (c['calibration_changes'] as Map?)
              ?.cast<String, Object?>() ??
          const <String, Object?>{};
      final cal = applyCalibrationChanges(calibrationJson, changes);
      final optIn = ((c['opt_in'] as List?) ?? const []).cast<String>().toSet();
      final lengthening = [
        for (final e in (input['lengthening'] as List?) ?? const [])
          MaddInput(
            unit: (e as Map)['unit'] as int,
            maddClass: e['class'] as String,
            scoring: (e['scoring'] as List).cast<int>(),
          ),
      ];
      final result = evaluateTake(EngineRequest(
        heads: headsOf(heads),
        calibrationJson: cal,
        context: c['context'] as String,
        units: (input['units'] as List).cast<int>(),
        lengthening: lengthening,
        geminate: ((input['geminate'] as List?) ?? const []).cast<int>(),
        chosen: optIn,
      ));
      final got = result.toVectorMap();
      final id = c['id'] as String;
      final caseFails = <String>[];

      void fail(String what) => caseFails.add('$id: $what');

      void numEq(String where, Object? g, Object? e, double tol) {
        if (g == null || e == null) {
          if (g != e) fail('$where got $g expected $e');
          return;
        }
        final gd = (g as num).toDouble();
        final ed = (e as num).toDouble();
        if ((gd - ed).abs() > tol) fail('$where got $gd expected $ed (tol $tol)');
      }

      void exactEq(String where, Object? g, Object? e) {
        if (jsonEncode(g) != jsonEncode(e)) {
          fail('$where got $g expected $e');
        }
      }

      exactEq('path', got['path'], c['path']);
      exactEq('path_word', got['path_word'], c['path_word']);
      exactEq('spans', got['spans'], c['spans']);
      exactEq('must_flag', got['must_flag'], c['must_flag']);

      // Sites.
      final gSites = (got['sites'] as List).cast<Map<String, dynamic>>();
      final eSites = (c['sites'] as List).cast<Map<String, dynamic>>();
      if (gSites.length != eSites.length) {
        fail('sites length got ${gSites.length} expected ${eSites.length}');
      } else {
        for (var i = 0; i < eSites.length; i++) {
          final gs = gSites[i];
          final es = eSites[i];
          if (gs['i'] != es['i'] || gs['word'] != es['word']) {
            fail('site[$i] i/word got ${gs['i']}/${gs['word']} expected ${es['i']}/${es['word']}');
          }
          exactEq('site[$i].window', gs['window'], es['window']);
          final gc = (gs['classes'] as Map).cast<String, dynamic>();
          final ec = (es['classes'] as Map).cast<String, dynamic>();
          if (gc.keys.toSet().difference(ec.keys.toSet()).isNotEmpty ||
              ec.keys.toSet().difference(gc.keys.toSet()).isNotEmpty) {
            fail('site[$i] class keys got ${gc.keys.toList()} expected ${ec.keys.toList()}');
          } else {
            for (final cls in ec.keys) {
              final gcls = gc[cls] as Map<String, dynamic>;
              final ecls = ec[cls] as Map<String, dynamic>;
              exactEq('site[$i].$cls.alternative', gcls['alternative'], ecls['alternative']);
              if (gcls['label'] != ecls['label']) {
                fail('site[$i].$cls.label got ${gcls['label']} expected ${ecls['label']}');
              }
              numEq('site[$i].$cls.llr_log_probs', gcls['llr_log_probs'], ecls['llr_log_probs'], llrTol);
              numEq('site[$i].$cls.llr_inter1', gcls['llr_inter1'], ecls['llr_inter1'], llrTol);
              numEq('site[$i].$cls.fused', gcls['fused'], ecls['fused'], llrTol);
            }
          }
          final gf = (gs['flagged'] as Map).cast<String, dynamic>();
          final ef = (es['flagged'] as Map).cast<String, dynamic>();
          if (gf.keys.toSet().difference(ef.keys.toSet()).isNotEmpty ||
              ef.keys.toSet().difference(gf.keys.toSet()).isNotEmpty) {
            fail('site[$i] flag sets got ${gf.keys.toList()} expected ${ef.keys.toList()}');
          } else {
            for (final set in ef.keys) {
              exactEq('site[$i].flagged.$set', gf[set], ef[set]);
            }
          }
        }
      }

      // Words.
      final gWords = (got['words'] as List).cast<Map<String, dynamic>>();
      final eWords = (c['words'] as List).cast<Map<String, dynamic>>();
      if (gWords.length != eWords.length) {
        fail('words length got ${gWords.length} expected ${eWords.length}');
      } else {
        for (var i = 0; i < eWords.length; i++) {
          final gw = gWords[i];
          final ew = eWords[i];
          if (gw['word'] != ew['word']) fail('word[$i] index got ${gw['word']} expected ${ew['word']}');
          numEq('word[$i].fused', gw['fused'], ew['fused'], llrTol);
          numEq('word[$i].fused', gw['fused'], ew['fused'], llrTol);
          if (gw['label'] != ew['label']) fail('word[$i].label got ${gw['label']} expected ${ew['label']}');
          if (gw['class'] != ew['class']) fail('word[$i].class got ${gw['class']} expected ${ew['class']}');
          exactEq('word[$i].flagged', gw['flagged'], ew['flagged']);
        }
      }

      // Madd.
      final gMadd = got['madd'] as Map<String, dynamic>;
      final eMadd = c['madd'] as Map<String, dynamic>;
      numEq('madd.short_vowel_median_frames', gMadd['short_vowel_median_frames'], eMadd['short_vowel_median_frames'], 1e-9);
      final gItems = (gMadd['items'] as List).cast<Map<String, dynamic>>();
      final eItems = (eMadd['items'] as List).cast<Map<String, dynamic>>();
      if (gItems.length != eItems.length) {
        fail('madd items length got ${gItems.length} expected ${eItems.length}');
      } else {
        for (var i = 0; i < eItems.length; i++) {
          final gm = gItems[i];
          final em = eItems[i];
          exactEq('madd[$i].i', gm['i'], em['i']);
          exactEq('madd[$i].class', gm['class'], em['class']);
          exactEq('madd[$i].scoring', gm['scoring'], em['scoring']);
          exactEq('madd[$i].aared_at_stop', gm['aared_at_stop'], em['aared_at_stop']);
          numEq('madd[$i].ratio', gm['ratio'], em['ratio'], ratioTol);
          exactEq('madd[$i].count', gm['count'], em['count']);
          exactEq('madd[$i].flagged', gm['flagged'], em['flagged']);
        }
      }

      // Qalqalah.
      final gQal = (got['qalqalah'] as List).cast<Map<String, dynamic>>();
      final eQal = (c['qalqalah'] as List).cast<Map<String, dynamic>>();
      if (gQal.length != eQal.length) {
        fail('qalqalah length got ${gQal.length} expected ${eQal.length}');
      } else {
        for (var i = 0; i < eQal.length; i++) {
          exactEq('qalqalah[$i].i', gQal[i]['i'], eQal[i]['i']);
          numEq('qalqalah[$i].p_burst', gQal[i]['p_burst'], eQal[i]['p_burst'], probTol);
          exactEq('qalqalah[$i].flagged', gQal[i]['flagged'], eQal[i]['flagged']);
        }
      }

      // Gemination.
      final gGem = (got['gemination'] as List).cast<Map<String, dynamic>>();
      final eGem = (c['gemination'] as List).cast<Map<String, dynamic>>();
      if (gGem.length != eGem.length) {
        fail('gemination length got ${gGem.length} expected ${eGem.length}');
      } else {
        for (var i = 0; i < eGem.length; i++) {
          exactEq('gemination[$i].i', gGem[i]['i'], eGem[i]['i']);
          numEq('gemination[$i].p_held', gGem[i]['p_held'], eGem[i]['p_held'], probTol);
          exactEq('gemination[$i].flagged', gGem[i]['flagged'], eGem[i]['flagged']);
        }
      }

      checked++;
      if (caseFails.isNotEmpty) {
        failures.addAll(caseFails.take(6));
        if (caseFails.length > 6) failures.add('$id: ... ${caseFails.length - 6} more');
      }
    }

    // ignore: avoid_print
    print('checked $checked vector cases with heads');
    expect(checked, 29);
    if (failures.isNotEmpty) {
      fail('${failures.length} mismatches:\n${failures.take(80).join('\n')}');
    }
  });
}
