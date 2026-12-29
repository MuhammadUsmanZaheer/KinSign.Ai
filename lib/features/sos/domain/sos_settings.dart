/// A number shown on the SOS screens. Tapping it only opens the dialer.
class EmergencyNumber {
  const EmergencyNumber({required this.label, required this.number});

  final String label;
  final String number;

  EmergencyNumber withNumber(String number) =>
      EmergencyNumber(label: label, number: number);
}

/// The switches on 17 SOS Settings.
class SosSettings {
  const SosSettings({
    this.sendToContacts = true,
    this.showEmergencyNumbers = true,
    this.guardianApp = true,
    this.offerDialer = false,
    this.numbers = defaultNumbers,
  });

  static const List<EmergencyNumber> defaultNumbers = [
    EmergencyNumber(label: 'Local Police', number: '15'),
    EmergencyNumber(label: 'Rescue 1122', number: '1122'),
  ];

  /// Alert the saved contacts when the user swipes SOS.
  final bool sendToContacts;

  /// Show the emergency numbers on the SOS screen (21).
  final bool showEmergencyNumbers;

  /// Alert guardians by push in the KinSign AI guardian app. When off they
  /// only get the SMS.
  final bool guardianApp;

  /// After the alert is sent, open the dialer with Rescue 1122 filled in.
  /// The user still presses Call: the app never calls by itself.
  final bool offerDialer;

  final List<EmergencyNumber> numbers;

  EmergencyNumber get rescue => numbers.last;

  SosSettings copyWith({
    bool? sendToContacts,
    bool? showEmergencyNumbers,
    bool? guardianApp,
    bool? offerDialer,
    List<EmergencyNumber>? numbers,
  }) => SosSettings(
    sendToContacts: sendToContacts ?? this.sendToContacts,
    showEmergencyNumbers: showEmergencyNumbers ?? this.showEmergencyNumbers,
    guardianApp: guardianApp ?? this.guardianApp,
    offerDialer: offerDialer ?? this.offerDialer,
    numbers: numbers ?? this.numbers,
  );
}
