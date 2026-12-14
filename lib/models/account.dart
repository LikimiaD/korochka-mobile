enum Avatar {
  croissant('avatar_croissant'),
  baguette('avatar_baguette'),
  roll('avatar_roll'),
  eclair('avatar_eclair'),
  cup('avatar_cup'),
  cake('avatar_cake');

  const Avatar(this.image);

  final String image;
}

class Account {
  Account({
    required this.name,
    required this.phone,
    required this.passwordHash,
    required this.passwordSalt,
    this.isStaff = false,
    this.avatar = Avatar.croissant,
  });

  final String name;
  final String phone;
  final String passwordHash;
  final String passwordSalt;
  final bool isStaff;
  final Avatar avatar;

  Account copyWith({
    String? passwordHash,
    String? passwordSalt,
    Avatar? avatar,
  }) {
    return Account(
      name: name,
      phone: phone,
      passwordHash: passwordHash ?? this.passwordHash,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      isStaff: isStaff,
      avatar: avatar ?? this.avatar,
    );
  }
}
