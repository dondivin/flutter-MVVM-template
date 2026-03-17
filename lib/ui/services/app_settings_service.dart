import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:stacked/stacked.dart';
import 'package:template_project/ui/common/model/app_settings_model.dart';
import 'package:template_project/ui/services/firestore_timeout.dart';
import 'package:template_project/ui/services/logger_service.dart';

class AppSettingsService with ListenableServiceMixin {
  final _firestore = FirebaseFirestore.instance;
  static const _collection = 'app_settings';
  static const _docId = 'global';

  AppSettings _settings = AppSettings.defaults;
  AppSettings get settings => _settings;

  Future<void> loadSettings() async {
    try {
      final doc = await firestoreRead(
        _firestore.collection(_collection).doc(_docId).get(),
        label: 'loadSettings',
      );

      if (doc.exists && doc.data() != null) {
        _settings = AppSettings.fromFirebase({...doc.data()!, 'id': doc.id});
      } else {
        _settings = AppSettings.defaults;
        await firestoreWrite(
          _firestore.collection(_collection).doc(_docId).set({
            ..._settings.toFirestore(),
            'uid': _docId,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          }),
          label: 'loadSettings.createDefaults',
        );
      }
      notifyListeners();
    } catch (e) {
      LoggerService.error('Error loading app settings', error: e);
      _settings = AppSettings.defaults;
    }
  }

  Future<bool> updateSettings(AppSettings newSettings) async {
    try {
      await firestoreWrite(
        _firestore.collection(_collection).doc(_docId).update({
          ...newSettings.toFirestore(),
          'updatedAt': FieldValue.serverTimestamp(),
        }),
        label: 'updateSettings',
      );
      _settings = newSettings;
      notifyListeners();
      return true;
    } catch (e) {
      LoggerService.error('Error updating app settings', error: e);
      return false;
    }
  }
}
