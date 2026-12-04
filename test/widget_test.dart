import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kidz_world/main.dart';

void main() {
  test('translation helper returns requested language', () {
    expect(tr(false, 'مرحبا', 'Hello'), 'مرحبا');
    expect(tr(true, 'مرحبا', 'Hello'), 'Hello');
  });

  test('age group labels cover all ages 3-12', () {
    for (var age = 3; age <= 12; age++) {
      expect(ageGroupLabel(false, age).isNotEmpty, isTrue);
      expect(ageGroupLabel(true, age).isNotEmpty, isTrue);
    }
    expect(ageGroupLabel(false, 4), contains('٣–٥'));
    expect(ageGroupLabel(false, 7), contains('٦–٨'));
    expect(ageGroupLabel(false, 11), contains('٩–١٢'));
  });

  test('fallback content matches the spec identity', () {
    final c = ContentData.fallback;
    expect(c.characters.map((e) => e['id']), containsAll(['lulu', 'mimi', 'zuzu', 'bunduq']));
    expect(c.lessons.map((e) => e['id']), containsAll(['ar_letters_01', 'science_plant_01', 'value_honesty_01']));
    expect(c.stories.length, 4);
    expect(c.safetyAr.length, 4);
    expect(c.lessonById('ar_letters_01'), isNotNull);
    expect(c.lessonById('missing'), isNull);
  });

  test('quiz has six questions with a valid correct index', () {
    expect(quizQuestions.length, 6);
    for (final q in quizQuestions) {
      expect(q.options.length, greaterThanOrEqualTo(3));
      expect(q.correct, inInclusiveRange(0, q.options.length - 1));
    }
  });

  testWidgets('app opens on home with welcome, age picker and sections', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const KidzWorldApp());
    await tester.pumpAndSettle();
    expect(find.text('KIDZ WORLD'), findsWidgets);
    expect(find.text('اختار عمرك'), findsOneWidget);
    expect(find.text('مغامراتك النهارده'), findsOneWidget);
    expect(find.text('ألعاب الذكاء'), findsOneWidget);
    expect(find.text('نجمة اليوم'), findsOneWidget);
  });

  testWidgets('language toggle switches the home screen to English', (tester) async {
    await tester.pumpWidget(const KidzWorldApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('Choose your age'), findsOneWidget);
    expect(find.text("Today's adventures"), findsOneWidget);
  });

  testWidgets('bottom navigation opens Explore, Stories and Parents', (tester) async {
    await tester.pumpWidget(const KidzWorldApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('اكتشف'));
    await tester.pumpAndSettle();
    expect(find.text('اكتشف عوالم جديدة 🌍'), findsOneWidget);
    await tester.tap(find.text('القصص'));
    await tester.pumpAndSettle();
    expect(find.text('حكايات قبل النوم 📚'), findsOneWidget);
    expect(find.text('لولو والأمانة'), findsOneWidget);
    await tester.tap(find.text('للأهل'));
    await tester.pumpAndSettle();
    expect(find.text('مساحة الأهل 🔒'), findsOneWidget);
  });

  testWidgets('quiz game answers and finishes with a score', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const KidzWorldApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('ألعاب الذكاء'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ألعاب الذكاء'));
    await tester.pumpAndSettle();
    expect(find.text('لعبة الاختيار الذكي'), findsOneWidget);
    // Answer all six questions by tapping the first option each time,
    // then tapping "next" until the result screen appears.
    for (var i = 0; i < 6; i++) {
      final first = find.byType(OutlinedButton).first;
      await tester.tap(first);
      await tester.pumpAndSettle();
      final next = find.text('السؤال التالي');
      if (next.evaluate().isNotEmpty) {
        await tester.tap(next);
        await tester.pumpAndSettle();
      }
    }
    expect(find.text('انتهت اللعبة!'), findsOneWidget);
    expect(find.text('العب مرة أخرى'), findsOneWidget);
  });
}
