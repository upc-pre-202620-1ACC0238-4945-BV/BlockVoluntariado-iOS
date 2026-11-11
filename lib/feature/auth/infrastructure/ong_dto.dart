class ong{
  final String id;
  final String password;
  final String email;
  final String nameCorporation;

  const new({
    required this.id,
    required this.password,
    required this.email,
    required this.nameCorporation
  });

  factory ong.fromJson(Map<String, dynamic>json){
    return ong(email: json['email'],
      id: json['id'],
      nameCorporation: json['nameCorporation'],
      password: json['password']);
  }
}