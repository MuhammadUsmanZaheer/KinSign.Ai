import 'package:flutter/material.dart';

/// Colours sampled from the KinSign AI design screens.
///
/// The designs were made by different team members, so some screens use
/// slightly different shades of the same colour. Each group notes where it is
/// used so screens stay faithful to their design.
abstract final class AppColors {
  // Backgrounds
  static const Color cream = Color(0xFFFCF7F1);
  static const Color creamWelcome = Color(0xFFFFF9EF);
  static const Color white = Color(0xFFFFFFFF);

  // Text: dark browns
  /// Nunito screens (Welcome, Onboarding 1, Select Role, SOS Setup).
  static const Color brown = Color(0xFF503F38);

  /// Inter screens (Onboarding 3, Sign In, Create Account).
  static const Color brownInter = Color(0xFF48342D);

  /// Onboarding 2, Guardian Setup, and dark button labels.
  static const Color brownDeep = Color(0xFF392820);

  /// Outfit screens (Forgot Password, Consent).
  static const Color ink = Color(0xFF22160D);

  // Text: muted
  static const Color muted = Color(0xFF7E7169);
  static const Color mutedInter = Color(0xFF7D6B61);
  static const Color mutedDeep = Color(0xFF7E7065);
  static const Color mutedOutfit = Color(0xFF5A534D);
  static const Color slate = Color(0xFF667D8D);
  static const Color tagline = Color(0xFF86768F);

  // Brand / actions
  static const Color terracotta = Color(0xFFDE795D);
  static const Color peach = Color(0xFFF2BAA3);
  static const Color peachWelcome = Color(0xFFF3B69A);
  static const Color link = Color(0xFF854A38);
  static const Color linkNavy = Color(0xFF394B61);
  static const Color linkBlue = Color(0xFF34507A);
  static const Color sosRed = Color(0xFFE73847);
  static const Color success = Color(0xFF7EA67A);
  static const Color successBg = Color(0xFFE9F3E8);

  // Inputs and cards
  static const Color fieldFill = Color(0xFFFFFCF7);
  static const Color fieldBorder = Color(0xFFDFD5CC);
  static const Color softFieldFill = Color(0xFFFEFAF7);
  static const Color softHint = Color(0xFF959E8B);
  static const Color lineLight = Color(0xFFE6E4DF);
  static const Color cardBorder = Color(0xFFEBE4DA);

  // Welcome illustration dots (drawn into the cropped artwork)
  static const Color dotLilac = Color(0xFFC5B8D4);

  // Onboarding page indicators
  static const Color dotSlateActive = Color(0xFF647F92);
  static const Color dotSlateInactive = Color(0xFFD6DFE4);
  static const Color dotInactive = Color(0xFFD8D3CD);

  // Select Role cards
  static const Color roleDeaf = Color(0xFFE69985);
  static const Color roleMute = Color(0xFFAECDE1);
  static const Color roleGuardian = Color(0xFFCF9EDF);

  // Consent screen
  static const Color badgeBg = Color(0xFFF6DBCF);
  static const Color badgeText = Color(0xFF86492D);
  static const Color consentCardBorder = Color(0xFFECEBE7);
  static const Color iconCameraBg = Color(0xFFF7DCCB);
  static const Color iconCamera = Color(0xFF9F5B3F);
  static const Color iconLocationBg = Color(0xFFDDECF3);
  static const Color iconLocation = Color(0xFF4B636D);
  static const Color iconMicBg = Color(0xFFE9E3F1);
  static const Color iconMic = Color(0xFF6B5B8C);
  static const Color iconHelpBg = Color(0xFFE9F3E8);
  static const Color iconHelp = Color(0xFF525E50);
  static const Color toggleOn = Color(0xFF7DA67A);
  static const Color toggleOff = Color(0xFFE6E1DB);
  static const Color noticeBg = Color(0xFFF2ECE6);
  static const Color noticeIcon = Color(0xFFA87B6A);
  static const Color checkboxFill = Color(0xFF8B4A2B);

  // Guardian Setup
  static const Color avatarBg = Color(0xFFF5E4DA);
  static const Color avatarDash = Color(0xFFC28F7B);
  static const Color avatarPlus = Color(0xFF995B44);
  static const Color outlineAccent = Color(0xFFA35940);
  static const Color outlineBorder = Color(0xFFAB806E);
  static const Color infoBg = Color(0xFFF2ECE0);
  static const Color infoText = Color(0xFF6C5F4F);
  static const Color infoIcon = Color(0xFF88654E);
  static const Color inputFill = Color(0xFFFAF9F5);
  static const Color inputBorder = Color(0xFFE2DBD1);
  static const Color checkboxBorder = Color(0xFFB6A89D);
  static const Color editBg = Color(0xFFF9EEE8);
  static const Color editText = Color(0xFF85513C);
  static const Color phoneIcon = Color(0xFF9A6A53);

  // Flow 2: Dashboard
  /// "KinSign AI  DASHBOARD" header.
  static const Color headerNavy = Color(0xFF3B4F69);
  static const Color cardLearning = Color(0xFFA2C6D2);
  static const Color cardSos = Color(0xFFAF9ED4);
  static const Color navBar = Color(0xFFE1B8B6);

  // Flow 2: Translate screens
  static const Color cameraBg = Color(0xFFD9D5D2);
  static const Color cameraIcon = Color(0xFF575757);

  /// Brown header strip of the "Translated Text" / "Recognised" cards.
  static const Color panelHeader = Color(0xFF817069);
  static const Color panelGrey = Color(0xFFF3F2F0);
  static const Color landmark = Color(0xFF5C7A8E);
  static const Color chipBg = Color(0xFFF0EDE8);
  static const Color chipBorder = Color(0xFFE5DDD5);
  static const Color fieldBorderAccent = Color(0xFFD9957F);
  static const Color phrasePurple = Color(0xFFD7C7EB);
  static const Color phraseGreen = Color(0xFFDCE7D6);
  static const Color liveDot = Color(0xFF3F7A45);

  // Flow 3: Learning
  /// Rust buttons and spaced-caps labels (START, RESUME LESSON, KINSIGN AI).
  static const Color rust = Color(0xFFA55436);
  static const Color apricot = Color(0xFFE8A97D);
  static const Color courseAlphabet = Color(0xFFF9DEC9);
  static const Color courseBlue = Color(0xFFDDEBF4);
  static const Color iconTile = Color(0xFFF2E8DC);
  static const Color videoBg = Color(0xFF2F2820);
  static const Color videoChip = Color(0xFF493B32);
  static const Color videoTrack = Color(0xFF675950);
  static const Color quizOption = Color(0xFFE7DED9);
  static const Color warnBg = Color(0xFFFFF4D6);
  static const Color warnText = Color(0xFF7A6526);
  static const Color resultBg = Color(0xFFE2DFDC);
  static const Color masteryBg = Color(0xFFF3E6D5);
  static const Color masteryGreen = Color(0xFFE7EBDD);
  static const Color masteryBar = Color(0xFF6E835C);
  static const Color badgeGold = Color(0xFFECD1A4);
  static const Color badgeSage = Color(0xFFDADFCB);
  static const Color badgeLockedBg = Color(0xFFF2EFE8);
  static const Color mutedLocked = Color(0xFF7F7B70);
  static const Color medalOuter = Color(0xFFF1DACC);
  static const Color medalInner = Color(0xFFF9EDE1);
  static const Color medalCheck = Color(0xFF94AD95);

  // Flow 4: Emergency SOS
  /// Grey panel behind the siren (21) and the countdown (26).
  static const Color sosPanel = Color(0xFFC5CDD2);

  /// Red for white text, buttons and red text on white. The design red
  /// ([sosRed]) only reaches 4.2:1 with white; this one passes 4.5:1 (5.4:1).
  static const Color sosRedDark = Color(0xFFC62F3B);

  /// Countdown ring track.
  static const Color sosRingTrack = Color(0xFFE6DFDA);

  /// History check mark on 21 (the design's green emoji box).
  static const Color sosCheck = Color(0xFF3FAF4C);
  static const Color mapLand = Color(0xFFEDE7DE);
  static const Color mapPark = Color(0xFFDCE9D5);
  static const Color mapHalo = Color(0x55F07A88);
  static const Color mapTrail = Color(0xFF5C6E7E);

  /// Dark green label on the "I'm Safe" button.
  static const Color safeText = Color(0xFF22401E);

  /// Stat tiles on the guardian's blue learning card (28).
  static const Color guardianTile = Color(0xFFE3EDF2);

  /// "Show emergency numbers" switch on 17.
  static const Color toggleBlue = Color(0xFF4A8BD0);
}
