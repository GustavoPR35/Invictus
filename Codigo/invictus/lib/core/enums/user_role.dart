enum UserRole {
  common(0),
  personal(1),
  nutritionist(2),
  all(3);

  final int id;
  const UserRole(this.id);

  static UserRole fromId(int id) {
    return UserRole.values.firstWhere(
      (e) => e.id == id,
      orElse: () => UserRole.common,
    );
  }
}
