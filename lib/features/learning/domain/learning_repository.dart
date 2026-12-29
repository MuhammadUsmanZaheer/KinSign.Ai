import 'learning_models.dart';
import 'learning_progress.dart';

/// Where learning content and saved progress come from.
///
/// The app uses MockLearningRepository for now. A Firebase version can
/// implement this interface later without changing the screens.
abstract interface class LearningRepository {
  List<Course> courses();
  List<LearningBadge> badges();

  /// Progress when the app starts.
  LearningProgress loadProgress();

  /// Called after every change so it can be saved.
  void saveProgress(LearningProgress progress);
}

/// Badge ids used by the rules.
abstract final class BadgeIds {
  static const String alphabetAce = 'alphabet_ace';
  static const String firstSteps = 'first_steps';
  static const String firstQuizMaster = 'first_quiz_master';
  static const String sevenDayStreak = 'seven_day_streak';
}
