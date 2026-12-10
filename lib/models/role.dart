enum Role {
  member,
  staff,
  admin;

  int get level => switch (this) {
        Role.member => 1,
        Role.staff => 2,
        Role.admin => 3,
      };

  bool has(Role required) => level >= required.level;

  String get label => switch (this) {
        Role.member => 'Участник',
        Role.staff => 'Кладовщик',
        Role.admin => 'Администратор',
      };

  static Role? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final normalized = raw.trim().toLowerCase();
    return switch (normalized) {
      'member' || 'участник' => Role.member,
      'staff' || 'кладовщик' => Role.staff,
      'admin' || 'администратор' => Role.admin,
      _ => null,
    };
  }

  static Role parse(String raw) {
    final role = tryParse(raw);
    if (role == null) {
      throw FormatException('Unknown role: $raw');
    }
    return role;
  }
}