import '../../../core/constants/app_assets.dart';
import '../domain/learning_models.dart';
import '../domain/learning_progress.dart';
import '../domain/learning_repository.dart';

/// Sample learning content, kept in memory.
///
/// TODO(firebase): replace with a repository that reads courses and badges
/// from Firestore and saves progress per user.
class MockLearningRepository implements LearningRepository {
  const MockLearningRepository();

  @override
  List<Course> courses() => _courses;

  @override
  List<LearningBadge> badges() => _badges;

  /// Matches the designs: lessons 1 and 2 of the alphabet course done,
  /// lesson 3 part-watched, two badges unlocked.
  @override
  LearningProgress loadProgress() => LearningProgress(
    done: const {
      'alphabet': {'alphabet-1': 95, 'alphabet-2': 88},
    },
    positions: const {'alphabet-3': 100},
    badges: {
      BadgeIds.alphabetAce: DateTime(2026, 11, 14),
      BadgeIds.firstSteps: DateTime(2026, 11, 12),
    },
    completedAt: {
      'alphabet-1': DateTime(2026, 11, 12, 16, 30),
      'alphabet-2': DateTime(2026, 11, 14, 18, 15),
    },
  );

  @override
  void saveProgress(LearningProgress progress) {
    // Kept in memory only for now.
  }
}

Lesson _letter(
  String id,
  int n,
  String title,
  int seconds,
  String sign,
  String rest, {
  String fixText =
      'keep your fingers together and your palm facing the camera.',
}) => Lesson(
  id: id,
  number: n,
  title: title,
  durationSeconds: seconds,
  sign: sign,
  tipLead: 'Practice signing ${title.toLowerCase()}',
  tipRest: ' - $rest',
  checks: const ['Fingers in the right shape', 'Hand at the right height'],
  fixLabel: 'Fingers:',
  fixText: fixText,
);

Lesson _word(
  String id,
  int n,
  String title,
  int seconds,
  String rest, {
  String fixLabel = 'Movement:',
  String fixText = 'make the movement slower and keep it inside the frame.',
}) => Lesson(
  id: id,
  number: n,
  title: title,
  durationSeconds: seconds,
  sign: title.toUpperCase(),
  tipLead: 'Practice signing "$title"',
  tipRest: ' - $rest',
  checks: const ['Hand shape is right', 'Movement is clear'],
  fixLabel: fixLabel,
  fixText: fixText,
);

final List<Course> _courses = [
  Course(
    id: 'alphabet',
    number: 1,
    title: 'PSL Alphabet\n& Numbers',
    topic: 'Alphabet',
    category: 'PSL FOUNDATIONS',
    minutes: 20,
    lessons: [
      const Lesson(
        id: 'alphabet-1',
        number: 1,
        title: 'Letter A',
        durationSeconds: 150,
        sign: 'A',
        tipLead: 'Practice signing letter A',
        tipRest: ' - Keep your thumb resting beside your index finger',
        checks: ['Fingers closed into a fist', 'Hand at the right height'],
        fixLabel: 'Thumb:',
        fixText:
            'rest it beside your index finger, not across the palm (yellow '
            'point).',
      ),
      _letter(
        'alphabet-2',
        2,
        'Letters B to E',
        190,
        'B',
        'Keep your fingers straight and together for B',
      ),
      _letter(
        'alphabet-3',
        3,
        'Letters F to J',
        180,
        'F',
        'Touch your thumb and index finger to make a circle for F',
      ),
      _letter(
        'alphabet-4',
        4,
        'Letters K to O',
        170,
        'K',
        'Point your index and middle fingers up for K',
      ),
      _letter(
        'alphabet-5',
        5,
        'Letters P to T',
        90,
        'P',
        'Point your fingers down for P',
      ),
      _letter(
        'alphabet-6',
        6,
        'Letters U to Z',
        90,
        'U',
        'Keep two fingers together and pointing up for U',
      ),
      _letter(
        'alphabet-7',
        7,
        'Numbers 1 to 5',
        90,
        '1',
        'Face your palm towards you for numbers',
      ),
      _letter(
        'alphabet-8',
        8,
        'Numbers 6 to 10',
        90,
        '6',
        'Touch your thumb to each finger in turn',
      ),
      _letter(
        'alphabet-9',
        9,
        'Spelling your name',
        80,
        'NAME',
        'Sign each letter clearly and pause between them',
      ),
      _letter(
        'alphabet-10',
        10,
        'Alphabet review',
        80,
        'Z',
        'Sign the whole alphabet at a steady speed',
      ),
    ],
    quiz: const [
      QuizQuestion(
        answer: 'Letter B',
        options: ['Letter B', 'Letter D', 'Letter P', 'Letter R'],
      ),
      QuizQuestion(
        answer: 'Letter A',
        options: ['Letter B', 'Letter A', 'Letter C', 'Letter S'],
        signAsset: AppAssets.quizSignLetterA,
      ),
      QuizQuestion(
        answer: 'Hello',
        options: ['Sorry', 'Hello', 'Thank you', 'Please'],
        signAsset: AppAssets.signHello,
      ),
      QuizQuestion(
        answer: 'Help',
        options: ['Water', 'Doctor', 'Help', 'Home'],
      ),
      QuizQuestion(
        answer: 'Letter C',
        options: ['Letter O', 'Letter E', 'Letter G', 'Letter C'],
      ),
    ],
  ),
  Course(
    id: 'greetings',
    number: 2,
    title: 'Common\nGreetings',
    topic: 'Greetings',
    category: 'EVERYDAY PSL',
    minutes: 16,
    lessons: [
      _word(
        'greetings-1',
        1,
        'Hello',
        120,
        'Raise an open hand beside your head',
      ),
      _word(
        'greetings-2',
        2,
        'Assalam-o-Alaikum',
        140,
        'Move your hand forward from your forehead',
      ),
      _word(
        'greetings-3',
        3,
        'Good morning',
        120,
        'Sign "good", then "morning"',
      ),
      _word(
        'greetings-4',
        4,
        'Thank you',
        110,
        'Move your hand forward from your chin',
      ),
      _word(
        'greetings-5',
        5,
        'Please',
        110,
        'Circle your flat hand on your chest',
      ),
      _word('greetings-6', 6, 'Sorry', 120, 'Circle your fist on your chest'),
      _word(
        'greetings-7',
        7,
        'How are you',
        130,
        'Ask with your face as well as your hands',
      ),
      _word(
        'greetings-8',
        8,
        'Khuda Hafiz',
        110,
        'Wave goodbye with an open hand',
      ),
    ],
    quiz: const [
      QuizQuestion(
        answer: 'Hello',
        options: ['Hello', 'Please', 'Sorry', 'Thank you'],
        signAsset: AppAssets.signHello,
      ),
      QuizQuestion(
        answer: 'Thank you',
        options: ['Please', 'Thank you', 'Good morning', 'Sorry'],
      ),
      QuizQuestion(
        answer: 'Sorry',
        options: ['Hello', 'Khuda Hafiz', 'Sorry', 'Please'],
      ),
      QuizQuestion(
        answer: 'Please',
        options: ['Please', 'Thank you', 'How are you', 'Hello'],
      ),
      QuizQuestion(
        answer: 'Good morning',
        options: ['Khuda Hafiz', 'Sorry', 'Hello', 'Good morning'],
      ),
    ],
  ),
  Course(
    id: 'family',
    number: 3,
    title: 'Family\n& Emergency',
    topic: 'Family',
    category: 'STAY SAFE',
    minutes: 18,
    lessons: [
      _word('family-1', 1, 'Mother', 110, 'Touch your chin with your thumb'),
      _word(
        'family-2',
        2,
        'Father',
        110,
        'Touch your forehead with your thumb',
      ),
      _word(
        'family-3',
        3,
        'Brother and sister',
        130,
        'Sign "boy" or "girl", then "same"',
      ),
      _word('family-4', 4, 'Family', 120, 'Draw a circle with both hands'),
      _word(
        'family-5',
        5,
        'Help',
        120,
        'Lift your fist with your flat hand',
        fixLabel: 'Hands:',
        fixText: 'keep your fist on top of your flat hand as you lift.',
      ),
      _word(
        'family-6',
        6,
        'Doctor',
        120,
        'Tap your wrist where you feel a pulse',
      ),
      _word(
        'family-7',
        7,
        'Pain',
        120,
        'Point your index fingers at each other and twist',
      ),
      _word('family-8', 8, 'Hospital', 120, 'Draw a cross on your upper arm'),
      _word(
        'family-9',
        9,
        'Call my guardian',
        130,
        'Sign "phone", then point to yourself',
      ),
    ],
    quiz: const [
      QuizQuestion(
        answer: 'Mother',
        options: ['Father', 'Mother', 'Sister', 'Family'],
      ),
      QuizQuestion(
        answer: 'Help',
        options: ['Help', 'Pain', 'Doctor', 'Hospital'],
      ),
      QuizQuestion(
        answer: 'Doctor',
        options: ['Hospital', 'Pain', 'Doctor', 'Help'],
      ),
      QuizQuestion(
        answer: 'Pain',
        options: ['Family', 'Help', 'Mother', 'Pain'],
      ),
      QuizQuestion(
        answer: 'Family',
        options: ['Family', 'Brother and sister', 'Father', 'Hospital'],
      ),
    ],
  ),
];

const List<LearningBadge> _badges = [
  LearningBadge(
    id: BadgeIds.alphabetAce,
    title: 'Alphabet Ace',
    subtitle: 'A–Z, all yours!',
    description:
        'Awarded for successfully completing all Alphabet and Number modules '
        'with 90%+ accuracy',
    rarity: 'Common',
    art: BadgeArt.letters,
  ),
  LearningBadge(
    id: BadgeIds.firstQuizMaster,
    title: 'First Quiz Master',
    subtitle: 'First quiz, nailed it.',
    description: 'Awarded for passing your first PSL quiz with 70% or more',
    rarity: 'Common',
    art: BadgeArt.trophy,
  ),
  LearningBadge(
    id: BadgeIds.firstSteps,
    title: 'First Steps',
    subtitle: 'Your first lesson, done.',
    description: 'Awarded for finishing your first PSL lesson',
    rarity: 'Common',
    art: BadgeArt.steps,
  ),
  LearningBadge(
    id: BadgeIds.sevenDayStreak,
    title: '7-Day Streak',
    subtitle: 'Learn 7 days in a row',
    description: 'Awarded for learning PSL seven days in a row',
    rarity: 'Rare',
    art: BadgeArt.streak,
  ),
];
