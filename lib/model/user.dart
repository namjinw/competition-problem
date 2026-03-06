class User {
  final String name;
  final String phoneNumber;
  final String email;

  User({required this.name, required this.phoneNumber, required this.email});

  factory User.empty() => User(name: '', phoneNumber: '', email: '');
}
