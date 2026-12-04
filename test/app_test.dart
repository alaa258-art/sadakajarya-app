import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sadakajarya/app/app.dart';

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

  testWidgets('ركن السنة يعرض حديث اليوم وفاحص الحديث', (tester) async {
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
    expect(find.text('فاحص الحديث'), findsOneWidget);

    await tester.tap(find.text('فاحص الحديث'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('جرّب: من دل على خير'));
    await tester.pumpAndSettle();

    expect(
      find.text('من دل على خير فله مثل أجر فاعله'),
      findsOneWidget,
    );

    expect(
      find.text('صحيح · رواه مسلم'),
      findsOneWidget,
    );
  });  testWidgets('شاشة الإعدادات تفتح وتعرض خيارات المظهر', (tester) async {
    await openApp(tester);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(find.text('المظهر'), findsOneWidget);
    expect(find.text('الوضع الليلي'), findsOneWidget);
    expect(find.text('حجم خط القرآن'), findsOneWidget);
    expect(find.text('التذكيرات'), findsOneWidget);
    expect(find.text('الخصوصية والبيانات'), findsOneWidget);
  });
}
