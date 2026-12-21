import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../translate/data/mock_sign_recognizer.dart';
import '../../../translate/domain/sign_prediction.dart';
import '../../../translate/domain/sign_recognizer.dart';
import '../../data/mock_learning_repository.dart';
import '../../domain/learning_models.dart';
import '../../domain/learning_progress.dart';
import '../../domain/learning_repository.dart';

/// TODO(firebase): switch to the Firestore repository.
final learningRepositoryProvider = Provider<LearningRepository>(
  (ref) => const MockLearningRepository(),
);

final coursesProvider = Provider<List<Course>>(
  (ref) => ref.watch(learningRepositoryProvider).courses(),
);

final badgesProvider = Provider<List<LearningBadge>>(
  (ref) => ref.watch(learningRepositoryProvider).badges(),
);

/// The user's learning progress, shared by every learning screen.
final learningProgressProvider =
    NotifierProvider<LearningProgressNotifier, LearningProgress>(
      LearningProgressNotifier.new,
    );

class LearningProgressNotifier extends Notifier<LearningProgress> {
  @override
  LearningProgress build() =>
      ref.read(learningRepositoryProvider).loadProgress();

  void _set(LearningProgress next) {
    state = next;
    ref.read(learningRepositoryProvider).saveProgress(next);
  }

  void completeLesson(Course course, Lesson lesson) {
    var next = state.complete(course, lesson);
    if (!next.hasBadge(BadgeIds.firstSteps)) {
      next = next.copyWith(
        badges: {...next.badges, BadgeIds.firstSteps: DateTime.now()},
      );
    }
    _set(next);
  }

  void savePosition(Lesson lesson, int seconds) =>
      _set(state.savePosition(lesson, seconds));

  void recordPractice(Lesson lesson, int score) =>
      _set(state.recordPractice(lesson, score));

  /// Scores a quiz attempt, saves it and unlocks badges it earned.
  QuizResult finishQuiz(Course course, List<int> chosen) {
    final correct = [
      for (var i = 0; i < course.quiz.length; i++)
        chosen[i] == course.quiz[i].correctIndex,
    ];
    var result = QuizResult(
      courseId: course.id,
      chosen: chosen,
      correct: correct,
    );
    final newBadges = <String>[
      if (result.passed && !state.hasBadge(BadgeIds.firstQuizMaster))
        BadgeIds.firstQuizMaster,
    ];
    result = QuizResult(
      courseId: course.id,
      chosen: chosen,
      correct: correct,
      newBadgeIds: newBadges,
    );
    final best = state.bestQuiz[course.id] ?? 0;
    _set(
      state.copyWith(
        bestQuiz: {
          ...state.bestQuiz,
          course.id: result.ratio > best ? result.ratio : best,
        },
        badges: {
          ...state.badges,
          for (final id in newBadges) id: DateTime.now(),
        },
        lastQuiz: {...state.lastQuiz, course.id: result},
        points: state.points + result.points,
      ),
    );
    return result;
  }
}

/// Recogniser used for AI practice of one sign.
///
/// The mock plays the design's 78% first attempt, then a 91% second
/// attempt, so "Try Again" shows both outcomes.
/// TODO(ai): use the camera + TFLite recogniser from Flow 2.
final practiceRecognizerProvider = Provider.family<SignRecognizer, String>((
  ref,
  sign,
) {
  final recognizer = MockSignRecognizer(
    interval: const Duration(milliseconds: 1500),
    script: [
      SignPrediction(word: sign, confidence: 0.78),
      SignPrediction(word: sign, confidence: 0.91),
    ],
  );
  ref.onDispose(recognizer.stop);
  return recognizer;
});

/// 80% or more counts as a correct sign in practice.
const double practicePassMark = 0.8;
