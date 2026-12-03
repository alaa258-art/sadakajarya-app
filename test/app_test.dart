import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sadakajarya/app/app.dart';

void main() {
  testWidgets('التطبيق يفتح على الشاشة الرئيسية', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: SadakaApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('صدقة جارية'), findsOneWidget);
    expect(find.text('ورد اليوم'), findsOneWidget);
  });

  testWidgets('عداد المسبحة يزيد عند الضغط', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: SadakaApp(),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('سبّح'));
    await tester.pump();

    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('الاتجاه من اليمين إلى اليسار', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: SadakaApp(),
      ),
    );

    await tester.pumpAndSettle();

    final directionality = Directionality.of(
      tester.element(find.text('ورد اليوم')),
    );

    expect(directionality, TextDirection.rtl);
  });

  testWidgets('تبويب القرآن يعرض قائمة السور', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: SadakaApp(),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('القرآن'));
    await tester.pumpAndSettle();

    expect(find.text('سورة الفاتحة'), findsOneWidget);
    expect(find.text('سورة البقرة'), findsOneWidget);
  });
}
