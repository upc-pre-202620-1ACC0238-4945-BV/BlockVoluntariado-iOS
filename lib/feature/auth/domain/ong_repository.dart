import 'package:block_voluntariado/feature/auth/domain/ong.dart';

abstract class OngRepository {
  Future<Ong> registerOng(
    String nameCorporation,
    String email,
    String password,
  );
  Future<Ong> loginOng(String email, String password);
  Future<void> recoverPassword(String email);
}
