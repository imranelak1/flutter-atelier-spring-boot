class Client {
  const Client({
    this.id,
    required this.nom,
    required this.email,
    required this.telephone,
  });
  final int? id;
  final String nom;
  final String email;
  final String telephone;

  factory Client.fromJson(Map<String, dynamic> json) => Client(
    id: json['id'] as int?,
    nom: json['nom'] as String,
    email: json['email'] as String,
    telephone: json['telephone'] as String,
  );

  Map<String, dynamic> toJson() => {
    'nom': nom,
    'email': email,
    'telephone': telephone,
  };
}
