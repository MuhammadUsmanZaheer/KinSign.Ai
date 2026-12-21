import 'guardian.dart';

/// The user's emergency contacts (at most [maxContacts]).
abstract interface class ContactsRepository {
  static const int maxContacts = 3;

  List<Guardian> load();
  Future<void> save(List<Guardian> contacts);
}
