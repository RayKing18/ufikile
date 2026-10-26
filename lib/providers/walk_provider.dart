import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:vibration/vibration.dart';
import '../models/walk_record_model.dart';
import '../models/contact_model.dart';
import '../services/storage_service.dart';
import '../services/location_service.dart';
import '../services/sms_service.dart';

class WalkProvider extends ChangeNotifier {
  final StorageService _storageService;
  WalkRecord? _activeWalk;
  Timer? _timer;
  int _remainingSeconds = 0;
  bool _isGracePeriod = false;
  String _lastSmsStatus = "";

  WalkProvider(this._storageService);

  WalkRecord? get activeWalk => _activeWalk;
  int get remainingSeconds => _remainingSeconds;
  bool get isGracePeriod => _isGracePeriod;
  bool get hasActiveWalk => _activeWalk != null;
  String get lastSmsStatus => _lastSmsStatus;

  List<WalkRecord> get history => _storageService.getWalkHistory();
  int get totalWalks => history.length;
  int get completedWalks => history.where((w) => w.status == WalkStatus.completed).length;
  int get panicAlerts => history.where((w) => w.status == WalkStatus.panic).length;

  Future<void> startWalk({
    required int durationMinutes,
    required String destination,
    required String userName,
    required List<Contact> contacts,
  }) async {
    _isGracePeriod = false;
    _remainingSeconds = durationMinutes * 60;
    
    String displayName = userName.trim().isNotEmpty ? userName.trim() : "Your contact";
    String destText = destination.trim().isNotEmpty ? destination.trim() : "their location";

    // 1. INSTANT HYBRID DISPATCH (Cellular SMS -> WhatsApp -> SMS Intent)
    for (Contact contact in contacts) {
      String msg = "$displayName has started a walk/travel to $destText (estimated duration $durationMinutes mins). They have set you as their safety contact.";
      _lastSmsStatus = await SmsService.sendHybridAlert(phoneNumber: contact.phoneNumber, message: msg);
    }

    _activeWalk = WalkRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      startTime: DateTime.now(),
      plannedDuration: Duration(minutes: durationMinutes),
      status: WalkStatus.active,
      startLocation: "Acquiring location...",
    );

    _startTimer(displayName, contacts);
    notifyListeners();

    // 2. Fetch fast GPS in background
    LocationService.getFastLocationUrl().then((locUrl) {
      if (_activeWalk != null) {
        _activeWalk = WalkRecord(
          id: _activeWalk!.id,
          startTime: _activeWalk!.startTime,
          plannedDuration: _activeWalk!.plannedDuration,
          status: _activeWalk!.status,
          startLocation: locUrl,
        );
        notifyListeners();
      }
    });
  }

  void _startTimer(String userName, List<Contact> contacts) {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        
        if (_remainingSeconds % 120 == 0 && !_isGracePeriod && _remainingSeconds > 0) {
          Vibration.hasVibrator().then((hasVibe) {
            if (hasVibe == true) Vibration.vibrate(duration: 400);
          });
        }
        
        notifyListeners();
      } else {
        _timer?.cancel();
        if (!_isGracePeriod) {
          _triggerGracePeriod(userName, contacts);
        } else {
          _expireWalk();
        }
      }
    });
  }

  void _triggerGracePeriod(String userName, List<Contact> contacts) async {
    _isGracePeriod = true;
    _remainingSeconds = 60;
    
    String displayName = userName.trim().isNotEmpty ? userName.trim() : "The user";
    String nonResponseMsg = "SAFETY ALERT (UFIKILE): $displayName did not respond to their safety checkup! Please contact them immediately and check on them.";
    
    for (Contact contact in contacts) {
      _lastSmsStatus = await SmsService.sendHybridAlert(phoneNumber: contact.phoneNumber, message: nonResponseMsg);
    }

    if (_activeWalk != null) {
      _activeWalk = WalkRecord(
        id: _activeWalk!.id,
        startTime: _activeWalk!.startTime,
        plannedDuration: _activeWalk!.plannedDuration,
        status: WalkStatus.warning,
        startLocation: _activeWalk!.startLocation,
      );
    }
    notifyListeners();
  }

  Future<void> extendWalk(int extraMinutes) async {
    _isGracePeriod = false;
    _remainingSeconds += extraMinutes * 60;
    if (_activeWalk != null) {
      _activeWalk = WalkRecord(
        id: _activeWalk!.id,
        startTime: _activeWalk!.startTime,
        plannedDuration: _activeWalk!.plannedDuration,
        status: WalkStatus.active,
        startLocation: _activeWalk!.startLocation,
      );
    }
    notifyListeners();
  }

  Future<void> checkInSafe({
    required String userName,
    required List<Contact> contacts,
  }) async {
    _timer?.cancel();
    
    String displayName = userName.trim().isNotEmpty ? userName.trim() : "Your contact";
    for (Contact contact in contacts) {
      String rel = contact.relationship.trim().isNotEmpty ? contact.relationship.trim() : "contact";
      String safeMsg = "Your $rel $displayName has arrived safely at their location! Thank you.";
      _lastSmsStatus = await SmsService.sendHybridAlert(phoneNumber: contact.phoneNumber, message: safeMsg);
    }

    if (_activeWalk != null) {
      final completedWalk = WalkRecord(
        id: _activeWalk!.id,
        startTime: _activeWalk!.startTime,
        plannedDuration: _activeWalk!.plannedDuration,
        status: WalkStatus.completed,
        startLocation: _activeWalk!.startLocation,
      );
      await _storageService.saveWalkRecord(completedWalk);
    }
    _activeWalk = null;
    _isGracePeriod = false;
    notifyListeners();
  }

  Future<void> cancelWalk() async {
    _timer?.cancel();
    _activeWalk = null;
    _isGracePeriod = false;
    notifyListeners();
  }

  Future<void> triggerPanic({
    required String userName,
    required List<Contact> contacts,
  }) async {
    _timer?.cancel();
    String displayName = userName.trim().isNotEmpty ? userName.trim() : "Your contact";

    String panicLocation = await LocationService.getFastLocationUrl();

    for (Contact contact in contacts) {
      String rel = contact.relationship.trim().isNotEmpty ? contact.relationship.trim() : "contact";
      String panicMsg = "EMERGENCY ALERT! Your $rel $displayName requested immediate help! GPS location: $panicLocation";
      _lastSmsStatus = await SmsService.sendHybridAlert(phoneNumber: contact.phoneNumber, message: panicMsg);
    }

    if (_activeWalk != null) {
      final panicWalk = WalkRecord(
        id: _activeWalk!.id,
        startTime: _activeWalk!.startTime,
        plannedDuration: _activeWalk!.plannedDuration,
        status: WalkStatus.panic,
        startLocation: panicLocation,
        alertsSent: true,
      );
      await _storageService.saveWalkRecord(panicWalk);
    }
    _activeWalk = null;
    notifyListeners();
  }

  Future<void> clearHistory() async {
    await _storageService.clearHistory();
    notifyListeners();
  }

  Future<void> _expireWalk() async {
    if (_activeWalk != null) {
      final expiredWalk = WalkRecord(
        id: _activeWalk!.id,
        startTime: _activeWalk!.startTime,
        plannedDuration: _activeWalk!.plannedDuration,
        status: WalkStatus.expired,
        startLocation: _activeWalk!.startLocation,
      );
      await _storageService.saveWalkRecord(expiredWalk);
    }
    _activeWalk = null;
    _isGracePeriod = false;
    notifyListeners();
  }
}
