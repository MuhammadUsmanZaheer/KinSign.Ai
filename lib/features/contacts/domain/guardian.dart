/// A guardian the user can notify in an emergency.
class Guardian {
  const Guardian({required this.name, required this.phone});

  final String name;
  final String phone;

  Guardian copyWith({String? name, String? phone}) =>
      Guardian(name: name ?? this.name, phone: phone ?? this.phone);
}
