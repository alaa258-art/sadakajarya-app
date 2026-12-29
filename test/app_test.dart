import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sadakajarya/app/app.dart';
import 'package:sadakajarya/features/prayer/prayer_methods.dart';
import 'package:sadakajarya/features/prayer/prayer_page.dart';
import 'package:sadakajarya/features/settings/settings_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> openApp(WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: SadakaApp(),
      ),
    );

    await tester.pumpAndSettle();
  }

  testWidgets('التطبيق يفتح على الشاشة الرئيسية', (tester) async {
    await openApp(tester);

    expect(find.text('صدقة جارية'), findsOneWidget);
    expect(find.text('ورد اليوم'), findsOneWidget);
  });

  testWidgets('عداد المسبحة يزيد عند الضغط', (tester) async {
    await openApp(tester);

    await tester.scrollUntilVisible(
      find.text('سبّح'),
      300,
    );

    await tester.tap(find.text('سبّح'));
    await tester.pump();

    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('الاتجاه من اليمين إلى اليسار', (tester) async {
    await openApp(tester);

    final direction = Directionality.of(
      tester.element(find.text('ورد اليوم')),
    );

    expect(direction, TextDirection.rtl);
  });

  testWidgets('تبويب القرآن يعرض قائمة السور', (tester) async {
    await openApp(tester);

    await tester.tap(find.text('القرآن'));
    await tester.pumpAndSettle();

    expect(find.text('سورة الفاتحة'), findsOneWidget);
  });

  testWidgets('تبويب الصدقة يعرض الهدف وأعمال اليوم', (tester) async {
    await openApp(tester);

    await tester.tap(find.text('الصدقة'));
    await tester.pumpAndSettle();

    expect(find.text('هدف الصدقة الشهري'), findsOneWidget);
    expect(find.text('أعمال اليوم'), findsOneWidget);
    expect(find.text('إطعام مسكين'), findsOneWidget);
  });

  testWidgets('تبويب التدبر يعرض آية اليوم ويحفظ التأمل', (tester) async {
    await tester.binding.setSurfaceSize(
      const Size(430, 1200),
    );

    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    await openApp(tester);

    await tester.tap(find.text('التدبر').last);
    await tester.pumpAndSettle();

    expect(find.text('آية اليوم للتدبر'), findsOneWidget);
    expect(find.text('التفسير المختصر'), findsOneWidget);
    expect(find.text('تدبّري الشخصي'), findsOneWidget);

    final noteField = find.byType(TextField).first;

    expect(noteField, findsOneWidget);

    await tester.enterText(
      noteField,
      'تأمل تجريبي',
    );

    await tester.tap(find.text('حفظ التدبر'));
    await tester.pumpAndSettle();

    expect(find.text('تأمل تجريبي'), findsOneWidget);
    expect(
      find.text('حُفظ تدبّرك على جهازك'),
      findsOneWidget,
    );
  });

  testWidgets('ركن السنة يعرض حديث اليوم والبحث والأذكار', (tester) async {
    await tester.binding.setSurfaceSize(
      const Size(430, 1000),
    );

    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    await openApp(tester);

    await tester.tap(find.text('السنة'));
    await tester.pumpAndSettle();

    expect(find.text('حديث اليوم'), findsOneWidget);

    await tester.tap(find.text('البحث'));
    await tester.pumpAndSettle();

    expect(find.text('البحث في الأحاديث'), findsOneWidget);
  });  testWidgets('شاشة الإعدادات تفتح وتعرض خيارات المظهر', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1800));

    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    await openApp(tester);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(find.text('المظهر'), findsOneWidget);
    expect(find.text('الوضع الليلي'), findsOneWidget);
    expect(find.text('حجم خط القرآن'), findsOneWidget);
    expect(find.text('التذكيرات'), findsOneWidget);
    expect(find.text('الخصوصية والبيانات'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(SadakaApp)),
    );
    final slider = tester.widget<Slider>(find.byType(Slider));
    slider.onChanged!(40.0);
    await tester.pumpAndSettle();

    expect(container.read(settingsProvider).quranFontSize, 40.0);
    expect(find.text('40 نقطة'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getDouble('quran_font_size'), 40.0);
  });

  testWidgets('الإعدادات تعرض طريقة حساب المواقيت وتتيح تغييرها', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1800));

    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    await openApp(tester);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(find.text('طريقة حساب المواقيت'), findsOneWidget);
    expect(find.text('رابطة العالم الإسلامي'), findsOneWidget);

    await tester.tap(find.text('طريقة حساب المواقيت'));
    await tester.pumpAndSettle();

    expect(find.text('أم القرى — مكة المكرمة'), findsOneWidget);

    await tester.tap(find.text('أم القرى — مكة المكرمة'));
    await tester.pumpAndSettle();

    expect(find.text('تم تحديث طريقة حساب المواقيت'), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('أم القرى — مكة المكرمة'), findsOneWidget);
  });

  testWidgets('شاشة المواقيت تعرض الصلاة القادمة والوقت المتبقي', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1600));

    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: PrayerPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('اتجاه القبلة'), findsOneWidget);
    expect(find.textContaining('الصلاة القادمة'), findsOneWidget);
    expect(find.textContaining('طريقة الحساب'), findsWidgets);
    // قد يظهر لقب «القادمة» أكثر من مرة (البطاقة + صف الصلاة التالية) وقد لا يظهر كشارة منفصلة إذا كانت القادمة فجر الغد
    expect(find.textContaining('القادمة'), findsWidgets);
  });

  test('طرق حساب المواقيت: القيم المعروفة والافتراضي', () {
    expect(prayerMethodById('umm_al_qura').label, contains('أم القرى'));
    expect(prayerMethodById('mwl').method, CalculationMethod.muslim_world_league);
    expect(prayerMethodById(null).method, CalculationMethod.muslim_world_league);
    expect(prayerMethodById('غير معروف').id, 'mwl');

    final ids = kPrayerMethodOptions.map((option) => option.id).toSet();
    expect(ids.length, kPrayerMethodOptions.length);
  });
}
