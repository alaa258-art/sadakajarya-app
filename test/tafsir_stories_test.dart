import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sadakajarya/app/app.dart';
import 'package:sadakajarya/features/quran/quran_reader_screen.dart';
import 'package:sadakajarya/features/quran/surah_data.dart';
import 'package:sadakajarya/features/quran/tafsir_repository.dart';
import 'package:sadakajarya/features/stories/prophet_stories.dart';
import 'package:sadakajarya/features/stories/stories_screen.dart';
import 'package:sadakajarya/features/stories/story_models.dart';
import 'package:sadakajarya/features/stories/surah_stories.dart';

class _InMemoryTafsirRepository extends TafsirRepository {
  _InMemoryTafsirRepository(this.text)
      : super(client: MockClient((_) async {
          return http.Response('{}', 200);
        }));

  final String text;

  @override
  Future<String> loadAyahTafsir({
    required int surah,
    required int ayah,
  }) async {
    return text;
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('التفسير الميسر', () {
    test('استخراج النص وتنظيف وسوم HTML', () {
      const body =
          '{"code":200,"status":"OK","data":{"text":"<p>تفسير</p>&nbsp;الآية"}}';

      expect(
        TafsirRepository.parseAyahTafsir(body),
        'تفسير الآية',
      );
    });

    test('يجلب التفسير مرة واحدة ثم يقرأه من الكاش المحلي', () async {
      final tempDir = await Directory.systemTemp.createTemp('tafsir_test_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      var requests = 0;
      final client = MockClient((request) async {
        requests++;
        return http.Response(
          jsonEncode({
            'code': 200,
            'status': 'OK',
            'data': {
              'text': 'سورة الفاتحة سميت هذه السورة بالفاتحة.',
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final first = TafsirRepository(
        client: client,
        cacheDirectory: tempDir,
      );
      final text = await first.loadAyahTafsir(surah: 1, ayah: 1);

      expect(text, contains('سميت هذه السورة بالفاتحة'));
      expect(requests, 1);

      final second = TafsirRepository(
        client: MockClient(
          (_) async => throw StateError('يجب ألا يُطلب من الشبكة'),
        ),
        cacheDirectory: tempDir,
      );
      final cached = await second.loadAyahTafsir(surah: 1, ayah: 1);

      expect(cached, text);
    });

    testWidgets('يعرض لوحة التفسير عند الضغط على آية مع ذكر المصدر ويطبّق حجم الخط المحفوظ',
        (tester) async {
      SharedPreferences.setMockInitialValues({'quran_font_size': 34.0});
      await tester.binding.setSurfaceSize(const Size(430, 1000));
      addTearDown(() async {
        await tester.binding.setSurfaceSize(null);
      });

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: QuranReaderScreen(
              surah: surahs[0],
              tafsirRepository: _InMemoryTafsirRepository(
                'تفسير تجريبي للآية الأولى.',
              ),
              showAudioPlayer: false,
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pumpAndSettle();

      final ayahText = find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            (widget.textSpan?.toPlainText().contains('بِسْمِ ٱللَّهِ') ??
                false),
      );
      expect(ayahText, findsWidgets);
      expect(
        tester.widget<Text>(ayahText.first).style?.fontSize,
        34.0,
        reason: 'حجم خط القرآن المحفوظ في الإعدادات يجب أن يُطبَّق في القارئ',
      );

      await tester.tap(ayahText.first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.textContaining('تفسير تجريبي للآية الأولى'), findsOneWidget);
      expect(find.textContaining(TafsirRepository.sourceLabel), findsOneWidget);
    });

  });

  group('القصص ومراجعها', () {
    test('٢٥ قصة أنبياء بمراجع صحيحة داخل حدود السور', () {
      expect(prophetStories.length, 25);
      expect(
        prophetStories.map((story) => story.id).toSet().length,
        25,
      );

      for (final story in prophetStories) {
        expect(story.paragraphs, isNotEmpty);
        expect(story.references, isNotEmpty);
        expect(story.sourceNote, contains('القرآن'));
        _validateReferences(story);
      }
    });

    test('قصص السور مراجعها صحيحة ومصدرها القرآن', () {
      expect(surahStories.length, greaterThan(20));

      for (final story in surahStories) {
        expect(story.references, isNotEmpty);
        expect(story.sourceNote, contains('القرآن'));
        _validateReferences(story);
      }
    });

    testWidgets('فتح القصص من تبويب القرآن والتنقل بين التبويبات',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 1000));
      addTearDown(() async {
        await tester.binding.setSurfaceSize(null);
      });

      await tester.pumpWidget(
        const ProviderScope(child: SadakaApp()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('القرآن'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('قصص الأنبياء والسور'));
      await tester.pumpAndSettle();

      expect(find.text('قصص الأنبياء'), findsOneWidget);
      expect(find.text('قصص السور'), findsOneWidget);
      expect(find.text('آدم'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'محمد');
      await tester.pumpAndSettle();
      expect(find.text('محمد ﷺ'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();

      await tester.tap(find.text('قصص السور'));
      await tester.pumpAndSettle();

      expect(find.text('سورة يوسف'), findsOneWidget);

      await tester.tap(find.text('سورة يوسف'));
      await tester.pumpAndSettle();

      expect(find.textContaining('مراجع من القرآن الكريم'), findsOneWidget);
      expect(find.text('سورة يوسف: ٤'), findsOneWidget);
    });

    testWidgets('الضغط على مرجع يفتح الآية في المصحف', (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 1000));
      addTearDown(() async {
        await tester.binding.setSurfaceSize(null);
      });

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: StoryDetailScreen(story: prophetStories.first),
          ),
        ),
      );

      await tester.pumpAndSettle();
      await tester.tap(find.text('سورة البقرة: ٣٠'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('سورة البقرة'), findsWidgets);
    });
  });
}

void _validateReferences(Story story) {
  for (final ref in story.references) {
    expect(
      ref.surah,
      greaterThanOrEqualTo(1),
      reason: '${story.id}: سورة غير صالحة',
    );
    expect(
      ref.surah,
      lessThanOrEqualTo(surahs.length),
      reason: '${story.id}: سورة غير صالحة',
    );
    expect(
      ref.ayah,
      greaterThanOrEqualTo(1),
      reason: '${story.id}: آية خارج حدود السورة ${ref.surah}:${ref.ayah}',
    );
    expect(
      ref.ayah,
      lessThanOrEqualTo(surahs[ref.surah - 1].ayahCount),
      reason: '${story.id}: آية خارج حدود السورة ${ref.surah}:${ref.ayah}',
    );
    expect(
      ref.label,
      isNotEmpty,
    );
  }
}
