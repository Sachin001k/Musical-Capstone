/// Who is listening (class diagram: User). Language and preferences live in
/// their own features so this class stays small.
class AppUser {
  const AppUser({required this.id, this.phone, this.isGuest = false});

  final String id;
  final String? phone;
  final bool isGuest;
}
