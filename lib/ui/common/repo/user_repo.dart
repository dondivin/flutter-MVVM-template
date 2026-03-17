import 'package:template_project/ui/common/model/user_model.dart';
import 'package:template_project/ui/services/firestore_service.dart';

class UserRepository {
  final FirestoreService _firestoreService;
  final String _collection = 'users';

  UserRepository(this._firestoreService);

  Future<String?> saveUser(Map<String, dynamic> userMap) async {
    return _firestoreService.add(_collection, userMap);
  }

  Future<bool> editUser(String userId, Map<String, dynamic> data) async {
    return _firestoreService.update(_collection, userId, data);
  }

  Future<AppUser?> getUser(String userId) async {
    final data = await _firestoreService.getById(_collection, userId);
    return data != null ? AppUser.fromFirebase(data) : null;
  }

  Future<bool> deleteUser(String userId) async {
    return _firestoreService.delete(_collection, userId);
  }
}
