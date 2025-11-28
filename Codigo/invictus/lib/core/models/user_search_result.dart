/// Modelo simplificado de usuário para exibição em buscas
/// Contém apenas campos públicos (nome e foto de perfil)
class UserSearchResult {
  final String uid;
  final String nome;
  final String? profilePicUrl;

  UserSearchResult({required this.uid, required this.nome, this.profilePicUrl});

  factory UserSearchResult.fromMap(Map<String, dynamic> map) {
    return UserSearchResult(
      uid: map['uid'] as String,
      nome: map['nome'] as String,
      profilePicUrl: map['profilePicUrl'] as String?,
    );
  }

  @override
  String toString() {
    return 'UserSearchResult(uid: $uid, nome: $nome)';
  }
}
