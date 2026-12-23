import 'learning_models.dart';

/// What the user has done so far. Immutable: every change makes a copy.
class LearningProgress {
  const LearningProgress({
    this.done = const {},
    this.positions = const {},
    this.bestQuiz = const {},
    this.badges = const {},
    this.lastQuiz = const {},
    this.practice = const {},
    this.points = 0,
    this.completedAt = const {},
  });

  /// Finished lessons: course id -> lesson id -> best practice score (%),
  /// or null when the lesson was finished without an AI check.
  final Map<String, Map<String, int?>> done;

  /// Seconds watched of unfinished lesson videos, by lesson id.
  final Map<String, int> positions;

  /// Best quiz score (0 to 1) by course id.
  final Map<String, double> bestQuiz;

  /// Unlocked badges and when.
  final Map<String, DateTime> badges;

  /// Latest quiz attempt by course id (for the result screen).
  final Map<String, QuizResult> lastQuiz;

  /// Best AI practice score (%) by lesson id, until the lesson is finished.
  final Map<String, int> practice;

  final int points;

  /// When each lesson was first finished, by lesson id (09/10 history,
  /// streak).
  final Map<String, DateTime> completedAt;

  // ----- Reading -----

  bool isDone(Course c, Lesson l) => done[c.id]?.containsKey(l.id) ?? false;
  int? scoreOf(Course c, Lesson l) => done[c.id]?[l.id];
  int doneCount(Course c) => c.lessons.where((l) => isDone(c, l)).length;

  /// 0 to 1.
  double ratio(Course c) =>
      c.lessons.isEmpty ? 0 : doneCount(c) / c.lessons.length;
  int percent(Course c) => (ratio(c) * 100).round();

  /// First lesson not finished yet, or null when all are done.
  Lesson? nextLesson(Course c) =>
      c.lessons.where((l) => !isDone(c, l)).firstOrNull;

  /// Lessons open in order: a lesson is locked until every lesson before
  /// it is finished.
  bool isLocked(Course c, Lesson l) {
    final next = nextLesson(c);
    return next != null && c.indexOf(l) > c.indexOf(next);
  }

  bool quizUnlocked(Course c) => nextLesson(c) == null;

  /// Intermediate opens with 70%+ on the Beginner quiz; Advanced is not
  /// available yet.
  bool levelUnlocked(Course c, CourseLevel level) => switch (level) {
    CourseLevel.beginner => true,
    CourseLevel.intermediate => (bestQuiz[c.id] ?? 0) >= QuizResult.passMark,
    CourseLevel.advanced => false,
  };

  bool hasBadge(String id) => badges.containsKey(id);

  // ----- Changing -----

  LearningProgress copyWith({
    Map<String, Map<String, int?>>? done,
    Map<String, int>? positions,
    Map<String, double>? bestQuiz,
    Map<String, DateTime>? badges,
    Map<String, QuizResult>? lastQuiz,
    Map<String, int>? practice,
    int? points,
    Map<String, DateTime>? completedAt,
  }) => LearningProgress(
    done: done ?? this.done,
    positions: positions ?? this.positions,
    bestQuiz: bestQuiz ?? this.bestQuiz,
    badges: badges ?? this.badges,
    lastQuiz: lastQuiz ?? this.lastQuiz,
    practice: practice ?? this.practice,
    points: points ?? this.points,
    completedAt: completedAt ?? this.completedAt,
  );

  /// Marks [l] finished, keeping the best practice score.
  LearningProgress complete(Course c, Lesson l, {DateTime? at}) {
    final score = practice[l.id];
    final old = scoreOf(c, l);
    final best = old == null
        ? score
        : (score == null ? old : (score > old ? score : old));
    return copyWith(
      done: {
        ...done,
        c.id: {...?done[c.id], l.id: best},
      },
      positions: {...positions}..remove(l.id),
      completedAt: completedAt.containsKey(l.id)
          ? completedAt
          : {...completedAt, l.id: at ?? DateTime.now()},
    );
  }

  /// Keeps the best AI practice score for [l].
  LearningProgress recordPractice(Lesson l, int score) {
    final old = practice[l.id];
    if (old != null && old >= score) return this;
    return copyWith(practice: {...practice, l.id: score});
  }

  LearningProgress savePosition(Lesson l, int seconds) =>
      copyWith(positions: {...positions, l.id: seconds});
}
