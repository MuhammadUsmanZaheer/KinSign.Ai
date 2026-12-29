/// One GPS reading.
class LocationFix {
  const LocationFix({
    required this.lat,
    required this.lng,
    required this.accuracy,
    required this.time,
    this.placeName,
  });

  final double lat;
  final double lng;

  /// Metres.
  final double accuracy;
  final DateTime time;

  /// e.g. "Near Mall Road, Lahore". Null until reverse geocoding is added.
  final String? placeName;

  /// The place name, or the coordinates when there is none.
  String get label =>
      placeName ?? '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
}

/// Lifecycle of an alert, stored in Firestore as `status`.
enum AlertStatus {
  /// Created; the server is being asked to alert the guardians.
  sending,

  /// The server accepted it and is notifying the guardians.
  sent,

  /// The server could not be reached.
  failed,

  /// The user tapped "I'm Safe".
  resolved;

  bool get isActive => this == sending || this == sent || this == failed;
}

/// How far an alert got to one guardian. The server updates this.
enum DeliveryState {
  pending('Sending…'),
  push('Delivered'),
  seen('Seen'),
  onTheWay('Seen · on the way'),
  sms('Delivered by SMS'),
  failed('Not delivered');

  const DeliveryState(this.label);
  final String label;

  bool get reached => this != pending && this != failed;
}

class GuardianDelivery {
  const GuardianDelivery({
    required this.name,
    required this.phone,
    this.state = DeliveryState.pending,
  });

  final String name;
  final String phone;
  final DeliveryState state;

  GuardianDelivery withState(DeliveryState state) =>
      GuardianDelivery(name: name, phone: phone, state: state);
}

/// An SOS alert. Mirrors the Firestore document `alerts/{id}`:
/// userId, time, lat, lng, status, acknowledgedBy (+ deliveries and the
/// location's accuracy/update time, which the screens show).
class SosAlert {
  const SosAlert({
    required this.id,
    required this.userId,
    required this.userName,
    required this.time,
    required this.status,
    this.location,
    this.locationUpdatedAt,
    this.acknowledgedBy = const [],
    this.deliveries = const [],
    this.contactsCount = 0,
  });

  final String id;
  final String userId;
  final String userName;
  final DateTime time;
  final AlertStatus status;

  /// Null when location was denied or turned off: the alert is still sent.
  final LocationFix? location;
  final DateTime? locationUpdatedAt;

  /// Names of guardians who tapped "I'm on my way".
  final List<String> acknowledgedBy;
  final List<GuardianDelivery> deliveries;

  /// How many contacts the alert went to.
  final int contactsCount;

  bool get isActive => status.isActive;
  String get firstName => userName.split(' ').first;

  SosAlert copyWith({
    AlertStatus? status,
    LocationFix? location,
    DateTime? locationUpdatedAt,
    List<String>? acknowledgedBy,
    List<GuardianDelivery>? deliveries,
  }) => SosAlert(
    id: id,
    userId: userId,
    userName: userName,
    time: time,
    status: status ?? this.status,
    location: location ?? this.location,
    locationUpdatedAt: locationUpdatedAt ?? this.locationUpdatedAt,
    acknowledgedBy: acknowledgedBy ?? this.acknowledgedBy,
    deliveries: deliveries ?? this.deliveries,
    contactsCount: contactsCount,
  );

  /// The Firestore document (Timestamps as DateTime).
  Map<String, Object?> toFirestore() => {
    'userId': userId,
    'time': time,
    'lat': location?.lat,
    'lng': location?.lng,
    'status': status.name,
    'acknowledgedBy': acknowledgedBy,
  };
}
