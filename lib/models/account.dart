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
    required this.password,
    this.isStaff = false,
    this.avatar = Avatar.croissant,
  });

  final String name;
  final String phone;
  final bool isStaff;
  String password;
  Avatar avatar;
}
