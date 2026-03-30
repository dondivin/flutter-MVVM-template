import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/model/firebase_match_model.dart';
import 'package:fileshare/ui/common/model/football_match_model.dart';
import 'package:fileshare/ui/services/football_api_service.dart';
import 'package:fileshare/ui/services/logger_service.dart';

class MatchService with ListenableServiceMixin {
  static const _tag = 'MatchService';
  static const _collection = 'matches';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _footballApi = locator<FootballApiService>();

  final ReactiveValue<List<FirebaseMatch>> _firebaseMatches =
      ReactiveValue<List<FirebaseMatch>>([]);
  List<FirebaseMatch> get firebaseMatches => _firebaseMatches.value;

  final ReactiveValue<List<FootballMatchModel>> _apiMatches =
      ReactiveValue<List<FootballMatchModel>>([]);
  List<FootballMatchModel> get apiMatches => _apiMatches.value;

  final ReactiveValue<bool> _isLoading = ReactiveValue<bool>(false);
  bool get isLoading => _isLoading.value;

  Duration _serverTimeOffset = Duration.zero;
  DateTime get serverNow => DateTime.now().add(_serverTimeOffset);

  StreamSubscription? _firestoreSub;
  Timer? _refreshTimer;

  MatchService() {
    listenToReactiveValues([_firebaseMatches, _apiMatches, _isLoading]);
  }

  Future<void> init() async {
    _isLoading.value = true;
    notifyListeners();

    await _syncServerTime();
    _listenToFirebaseMatches();
    await _loadApiMatches();

    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      notifyListeners();
    });

    _isLoading.value = false;
    notifyListeners();
  }

  Future<void> _syncServerTime() async {
    try {
      final ref = _firestore.collection('_meta').doc('clock');
      await ref.set({'t': FieldValue.serverTimestamp()});
      final snap = await ref.get();
      final serverTs = snap.data()?['t'];
      if (serverTs is Timestamp) {
        _serverTimeOffset = serverTs.toDate().difference(DateTime.now());
      }
    } catch (e) {
      LoggerService.warning('Server time sync failed, using local time', tag: _tag);
    }
  }

  void _listenToFirebaseMatches() {
    _firestoreSub?.cancel();
    _firestoreSub = _firestore
        .collection(_collection)
        .orderBy('startTime', descending: false)
        .snapshots()
        .listen(
      (snapshot) {
        _firebaseMatches.value = snapshot.docs.map((doc) {
          return FirebaseMatch.fromFirestore({'id': doc.id, ...doc.data()});
        }).toList();
        notifyListeners();
      },
      onError: (e) {
        LoggerService.warning('Firebase matches stream error: $e', tag: _tag);
      },
    );
  }

  Future<void> _loadApiMatches() async {
    try {
      _apiMatches.value = await _footballApi.getMatches();
      notifyListeners();
    } catch (e) {
      LoggerService.warning('API matches load failed: $e', tag: _tag);
    }
  }

  Future<void> refresh() async {
    await _syncServerTime();
    await _loadApiMatches();
    notifyListeners();
  }

  int get totalMatchCount => _firebaseMatches.value.length + _apiMatches.value.length;

  int get liveFirebaseCount => _firebaseMatches.value
      .where((m) => m.computeStatus(serverNow) == FootballMatchStatus.live)
      .length;

  void dispose() {
    _firestoreSub?.cancel();
    _refreshTimer?.cancel();
  }
}
