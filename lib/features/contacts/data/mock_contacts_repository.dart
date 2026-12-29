import '../domain/contacts_repository.dart';
import '../domain/guardian.dart';

/// In-memory contacts so the app runs without Firebase.
///
/// TODO(firebase): store them in users/{uid}/contacts (name, phone,
/// guardianUid when the guardian has the app), and let 13 SOS Setup and
/// 23 Guardian Setup save into this repository too.
class MockContactsRepository implements ContactsRepository {
  MockContactsRepository([List<Guardian>? initial])
    : _contacts = initial ?? demo;

  /// Demo numbers only (not real people).
  static const List<Guardian> demo = [
    Guardian(name: 'Abbu', phone: '03000000101'),
    Guardian(name: 'Ammi', phone: '03000000102'),
  ];

  List<Guardian> _contacts;

  @override
  List<Guardian> load() => List.unmodifiable(_contacts);

  @override
  Future<void> save(List<Guardian> contacts) async =>
      _contacts = List.unmodifiable(contacts);
}
