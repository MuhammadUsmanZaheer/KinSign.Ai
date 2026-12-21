import 'package:flutter_test/flutter_test.dart';

import 'package:kinsign_ai/core/router/app_router.dart';
import 'package:kinsign_ai/features/learning/data/mock_learning_repository.dart';
import 'package:kinsign_ai/features/learning/domain/learning_models.dart';
import 'package:kinsign_ai/features/learning/domain/learning_repository.dart';
import 'package:kinsign_ai/features/learning/presentation/providers/learning_providers.dart';

import 'flow2_test.dart' show pumpAt, unmount, tap, loadRealFonts;

const _check = Duration(milliseconds: 1600);

void main() {
  group('learning rules', () {
    const repo = MockLearningRepository();
    final alphabet = repo.courses().first;

    test('lessons open in order and the quiz waits for the last lesson', () {
      final p = repo.loadProgress();
      expect(p.doneCount(alphabet), 2);
      expect(p.nextLesson(alphabet)!.number, 3);
      expect(p.isLocked(alphabet, alphabet.lessons[2]), isFalse);
      expect(p.isLocked(alphabet, alphabet.lessons[3]), isTrue);
      expect(p.quizUnlocked(alphabet), isFalse);
      expect(p.percent(alphabet), 20);
    });

    test('Intermediate needs 70% on the quiz; Advanced stays locked', () {
      var p = repo.loadProgress();
      expect(p.levelUnlocked(alphabet, CourseLevel.intermediate), isFalse);
      p = p.copyWith(bestQuiz: {'alphabet': 0.6});
      expect(p.levelUnlocked(alphabet, CourseLevel.intermediate), isFalse);
      p = p.copyWith(bestQuiz: {'alphabet': 0.8});
      expect(p.levelUnlocked(alphabet, CourseLevel.intermediate), isTrue);
      expect(p.levelUnlocked(alphabet, CourseLevel.advanced), isFalse);
    });

    test('every course has 8-10 lessons and a 5 question quiz', () {
      expect(repo.courses(), hasLength(3));
      for (final c in repo.courses()) {
        expect(c.lessons.length, inInclusiveRange(8, 10));
        expect(c.quiz, hasLength(5));
        for (final q in c.quiz) {
          expect(q.correctIndex, isNot(-1), reason: q.answer);
        }
      }
      final unlocked = repo.loadProgress().badges.keys;
      expect(repo.badges(), hasLength(4));
      expect(unlocked, hasLength(2));
      expect(unlocked, isNot(contains(BadgeIds.firstQuizMaster)));
    });
  });

  testWidgets('Learn -> course -> lesson -> practice -> next lesson', (
    tester,
  ) async {
    final (container, _) = await pumpAt(tester, AppRoutes.learn);
    expect(find.text('E-Learning Modules'), findsOneWidget);
    expect(find.textContaining('20% done'), findsOneWidget);

    await tap(tester, find.text('CONTINUE'));
    expect(find.text('Choose your level'), findsOneWidget);
    expect(find.text('2 of 10 done'), findsOneWidget);

    // Locked lesson and locked level only show a message.
    await tap(tester, find.bySemanticsLabel(RegExp(r'^Lesson 4,.*locked$')));
    expect(find.text('Locked. Finish lesson 3 first.'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('Intermediate, locked'));
    expect(find.textContaining('to unlock Intermediate.'), findsWidgets);
    // Let the message close so it doesn't cover the bottom button.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tap(tester, find.text('CONTINUE LESSON 3'));
    expect(find.text('Let’s learn letters F to J'), findsOneWidget);

    // First AI check: 78%, below the 80% mark -> tips.
    await tester.ensureVisible(find.text('Record & Check (AI)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Record & Check (AI)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Checking your sign…'), findsOneWidget);
    await tester.pump(_check);
    await tester.pumpAndSettle();
    expect(find.text('78%'), findsOneWidget);
    expect(find.text('Almost there!'), findsOneWidget);
    expect(
      find.textContaining('palm facing the camera', findRichText: true),
      findsOneWidget,
    );

    // Try Again goes back to the lesson; the second attempt passes.
    await tap(tester, find.text('Try Again'));
    expect(find.text('Let’s learn letters F to J'), findsOneWidget);
    await tap(tester, find.text('Record & Check (AI)'));
    await tester.pump(_check);
    await tester.pumpAndSettle();
    expect(find.text('91%'), findsOneWidget);
    expect(find.text('Great signing!'), findsOneWidget);

    await tap(tester, find.text('Next Lesson'));
    expect(find.text('Let’s learn letters K to O'), findsOneWidget);

    // Progress updated everywhere.
    final p = container.read(learningProgressProvider);
    final alphabet = container.read(coursesProvider).first;
    expect(p.doneCount(alphabet), 3);
    expect(p.scoreOf(alphabet, alphabet.lessons[2]), 91);

    await tap(tester, find.byTooltip('Back'));
    expect(find.text('3 of 10 done'), findsOneWidget);
    expect(find.text('3 · Letters F to J'), findsOneWidget);
    expect(find.textContaining('Score 91%'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('last lesson opens the level quiz', (tester) async {
    final (container, _) = await pumpAt(tester, AppRoutes.dashboard);
    final course = container.read(coursesProvider).first;
    container
        .read(appRouterProvider)
        .push(AppRoutes.lessonPath(course.id, course.lessons.last.id));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Next Lesson'));
    expect(find.text('Question 1 of 5'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('quiz -> result -> badge -> progress', (tester) async {
    final (container, _) = await pumpAt(tester, AppRoutes.learn);
    await tap(tester, find.text('PSL Vocabulary Quiz'));
    expect(find.text('Question 1 of 5'), findsOneWidget);

    // NEXT QUESTION is disabled until an answer is picked.
    await tester.tap(find.text('NEXT QUESTION'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 5'), findsOneWidget);

    // Q1 wrong (Letter D), the rest right: 4/5 = 80%.
    const picks = [
      'B) LETTER D',
      'B) LETTER A',
      'B) HELLO',
      'C) HELP',
      'D) LETTER C',
    ];
    for (var i = 0; i < picks.length; i++) {
      await tap(tester, find.text(picks[i]));
      // Only one answer: a second tap does nothing.
      expect(
        find.bySemanticsLabel(RegExp(', (correct|wrong)\$')),
        findsWidgets,
      );
      await tap(
        tester,
        find.text(i == picks.length - 1 ? 'FINISH QUIZ' : 'NEXT QUESTION'),
      );
    }

    expect(find.text('Quiz Complete!'), findsOneWidget);
    expect(find.text('4/5'), findsOneWidget);
    expect(find.text('Great job!'), findsOneWidget);
    expect(find.text('First Quiz Master'), findsOneWidget);
    expect(find.text('Wrong'), findsOneWidget);
    final alphabet = container.read(coursesProvider).first;
    expect(
      container.read(learningProgressProvider).bestQuiz[alphabet.id],
      closeTo(0.8, 0.001),
    );

    await tap(tester, find.text('View'));
    expect(find.text('KinSign AI · BADGE DETAIL'), findsOneWidget);
    await tap(tester, find.byTooltip('Back'));

    await tap(tester, find.text('CONTINUE'));
    expect(find.text('Learning Progress\n& Achievements'), findsOneWidget);
    expect(find.text('3 / 4'), findsOneWidget);

    await tap(tester, find.text('Alphabet Ace'));
    expect(find.text('14 Nov 2026'), findsOneWidget);
    await unmount(tester);
  });

  group('no overflow on a 360 px wide phone (real fonts)', () {
    setUpAll(loadRealFonts);
    for (final route in [
      AppRoutes.learn,
      AppRoutes.coursePath('alphabet'),
      AppRoutes.lessonPath('alphabet', 'alphabet-3'),
      AppRoutes.practicePath('alphabet', 'alphabet-1'),
      AppRoutes.quizPath('alphabet'),
      AppRoutes.learningProgress,
      AppRoutes.badgePath(BadgeIds.alphabetAce),
    ]) {
      testWidgets(route, (tester) async {
        await pumpAt(tester, route, width: 360, height: 740);
        await tester.pump(_check);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await unmount(tester);
      });
    }
    testWidgets('quiz result', (tester) async {
      final (c, _) = await pumpAt(
        tester,
        AppRoutes.dashboard,
        width: 360,
        height: 740,
      );
      final course = c.read(coursesProvider).first;
      final r = c.read(learningProgressProvider.notifier).finishQuiz(course, [
        0,
        1,
        0,
        2,
        3,
      ]);
      c
          .read(appRouterProvider)
          .push(AppRoutes.quizResultPath(course.id), extra: r);
      await tester.pumpAndSettle();
      expect(find.text('Wrong'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  });
}
