
import 'package:block_voluntariado/feature/auth/domain/ong.dart';

abstract class OngRepository {
  Future<ong> registerOng(String nameCorporation, String email, String password);
  Future<ong> loginOng(String email, String password);
  Future<void> recorverPassword(String email);
}