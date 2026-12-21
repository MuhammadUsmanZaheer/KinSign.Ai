/// Learning content: courses, lessons, quizzes and badges.
///
/// Plain Dart classes so a Firebase repository can build them later.
library;

/// Course levels. Each course starts at Beginner.
enum CourseLevel {
  beginner('Beginner'),
  intermediate('Intermediate'),
  advanced('Advanced');

  const CourseLevel(this.label);
  final String label;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.number,
    required this.title,
    required this.durationSeconds,
    required this.sign,
    required this.tipLead,
    required this.tipRest,
    this.checks = const [
      'Hand shape matches the lesson',
      'Hand at the right height',
    ],
    this.fixLabel = 'Tip',
    this.fixText =
        'Hold the sign still for a moment and keep your hand in the frame.',
  });

  final String id;
  final int number;

  /// "Letter A", "Letters B to E", "Hello".
  final String title;
  final int durationSeconds;

  /// The sign the AI checks for in practice, e.g. "A" or "HELLO".
  final String sign;

  /// Instructor tip: bold lead, then the rest.
  final String tipLead;
  final String tipRest;

  /// What a good attempt gets right (shown on the AI result).
  final List<String> checks;

  /// What to fix when the attempt is below the pass mark.
  final String fixLabel;
  final String fixText;

  /// "LETTER A" chip on the video.
  String get chip => title.toUpperCase();

  /// "Let's learn letter A".
  String get heading {
    final t = title.startsWith('Letter') || title.startsWith('Number')
        ? title[0].toLowerCase() + title.substring(1)
        : '"$title"';
    return 'Let’s learn $t';
  }
}

class QuizQuestion {
  const QuizQuestion({
    required this.answer,
    required this.options,
    this.signAsset,
  });

  /// The right option, e.g. "Letter A".
  final String answer;

  /// Four options in display order; one equals [answer].
  final List<String> options;

  /// Picture of the sign, if we have one yet.
  final String? signAsset;

  int get correctIndex => options.indexOf(answer);
}

class Course {
  const Course({
    required this.id,
    required this.number,
    required this.title,
    required this.topic,
    required this.category,
    required this.minutes,
    required this.lessons,
    required this.quiz,
  });

  final String id;
  final int number;

  /// Shown with a line break where the design has one: "PSL Alphabet\n&
  /// Numbers". Use [plainTitle] for one line.
  final String title;

  /// Short name: "Alphabet".
  final String topic;

  /// Label on the progress card: "PSL FOUNDATIONS".
  final String category;
  final int minutes;

  /// Beginner lessons (Intermediate content is not written yet).
  final List<Lesson> lessons;

  /// The Beginner level quiz.
  final List<QuizQuestion> quiz;

  String get plainTitle => title.replaceAll('\n', ' ');

  /// "01".
  String get code => number.toString().padLeft(2, '0');

  int indexOf(Lesson lesson) => lessons.indexWhere((l) => l.id == lesson.id);
  Lesson? lessonById(String id) => lessons.where((l) => l.id == id).firstOrNull;
}

/// How a badge's picture is drawn.
enum BadgeArt { letters, trophy, steps, streak }

class LearningBadge {
  const LearningBadge({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.rarity,
    required this.art,
  });

  final String id;
  final String title;
  final String subtitle;

  /// "Awarded for ..." (the unlock month is added after it).
  final String description;
  final String rarity;
  final BadgeArt art;
}

/// Answers given in one quiz attempt.
class QuizResult {
  const QuizResult({
    required this.courseId,
    required this.chosen,
    required this.correct,
    this.newBadgeIds = const [],
  });

  final String courseId;

  /// Option index picked for each question.
  final List<int> chosen;

  /// Whether each answer was right.
  final List<bool> correct;

  /// Badges this attempt unlocked.
  final List<String> newBadgeIds;

  int get total => correct.length;
  int get score => correct.where((c) => c).length;
  double get ratio => total == 0 ? 0 : score / total;
  bool get passed => ratio >= passMark;

  /// +10 points per right answer.
  int get points => score * 10;

  static const double passMark = 0.7;
}
