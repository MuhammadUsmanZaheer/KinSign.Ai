import '../../learning/domain/learning_models.dart';
import '../../learning/domain/learning_progress.dart';

/// One finished lesson on 10 Learning History.
class LessonRecord {
  const LessonRecord({
    required this.course,
    required this.lesson,
    required this.at,
    required this.score,
  });

  final Course course;
  final Lesson lesson;
  final DateTime at;

  /// Best AI practice score (%), or null when it was not checked.
  final int? score;
}

/// Numbers for 09 Profile and 10 Learning History, worked out from the
/// Flow 3 learning progress so both always agree with the Learn screens.
class LearningSummary {
  LearningSummary({
    required List<Course> courses,
    required LearningProgress progress,
    required int badgeCount,
    required DateTime now,
  }) : coursesStarted = courses.where((c) => progress.doneCount(c) > 0).length,
       badgesUnlocked = progress.badges.length,
       badgesTotal = badgeCount,
       lessonsDone = courses.fold(0, (n, c) => n + progress.doneCount(c)),
       lessonsTotal = courses.fold(0, (n, c) => n + c.lessons.length),
       studySeconds = _studySeconds(courses, progress),
       accuracy = _accuracy(courses, progress),
       history = _history(courses, progress),
       streakDays = _streak(progress.completedAt.values, now);

  /// Courses with at least one finished lesson.
  final int coursesStarted;
  final int badgesUnlocked;
  final int badgesTotal;
  final int lessonsDone;
  final int lessonsTotal;

  /// Video time of finished lessons plus time watched in unfinished ones.
  final int studySeconds;

  /// Average AI practice score (%) of finished lessons, or null.
  final int? accuracy;

  /// Finished lessons, newest first.
  final List<LessonRecord> history;

  /// Days in a row (ending today or yesterday) with a finished lesson.
  final int streakDays;

  double get lessonsRatio => lessonsTotal == 0 ? 0 : lessonsDone / lessonsTotal;

  /// "14 Hours", "1 Hour" or "6 min".
  String get studyTimeLabel {
    final hours = studySeconds ~/ 3600;
    if (hours >= 1) return '$hours ${hours == 1 ? 'Hour' : 'Hours'}';
    return '${(studySeconds / 60).round()} min';
  }

  String get streakLabel => '$streakDays ${streakDays == 1 ? 'Day' : 'Days'}';

  static int _studySeconds(List<Course> courses, LearningProgress p) {
    var total = p.positions.values.fold(0, (n, s) => n + s);
    for (final c in courses) {
      for (final l in c.lessons) {
        if (p.isDone(c, l)) total += l.durationSeconds;
      }
    }
    return total;
  }

  static int? _accuracy(List<Course> courses, LearningProgress p) {
    final scores = [
      for (final c in courses)
        for (final l in c.lessons) ?p.scoreOf(c, l),
    ];
    if (scores.isEmpty) return null;
    return (scores.reduce((a, b) => a + b) / scores.length).round();
  }

  static List<LessonRecord> _history(List<Course> courses, LearningProgress p) {
    final records = [
      for (final c in courses)
        for (final l in c.lessons)
          if (p.isDone(c, l) && p.completedAt[l.id] != null)
            LessonRecord(
              course: c,
              lesson: l,
              at: p.completedAt[l.id]!,
              score: p.scoreOf(c, l),
            ),
    ];
    return records..sort((a, b) => b.at.compareTo(a.at));
  }

  static int _streak(Iterable<DateTime> times, DateTime now) {
    DateTime day(DateTime t) => DateTime(t.year, t.month, t.day);
    final days = times.map(day).toSet();
    var cursor = day(now);
    if (!days.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (days.contains(cursor)) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }
}
