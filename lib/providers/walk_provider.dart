import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/walk_record_model.dart';
import '../services/location_service.dart';
import '../services/sms_service.dart';
import '../services/storage_service.dart';

class WalkProvider extends ChangeNotifier {
  final StorageService _storageService;
  final LocationService _locationService;
  final SmsService _smsService;

  WalkRecord? _currentWalk;
  List<WalkRecord> _history = [];
  Timer? _timer;
  int _remainingSeconds = 0;
  bool _isGracePeriod = false;

  WalkProvider(this._storageService, this._locationService, this._smsService) {
    _loadHistory();
  }

  WalkRecord? get activeWalk => _currentWalk;
  bool get hasActiveWalk => _currentWalk != null;
  List<WalkRecord> get history => List.unmodifiable(_history);
  
  int get remainingSeconds => _remainingSeconds;
  bool get isGracePeriod => _isGracePeriod;
  int get gracePeriodSeconds => _remainingSeconds;
  bool get isEmergencyDispatched => _currentWalk?.alertsSent ?? false;

  int get totalWalks => _history.length;
  int get completedWalks => _history.where((w) => w.status == WalkStatus.completed).length;
  int get panicAlerts => _history.where((w) => w.status == WalkStatus.panic).length;

  void _loadHistory() {
    _history = _storageService.getWalkHistory();
    notifyListeners();
  }

  Future<void> startWalk(String? destination, int durationMinutes) async {
    final location = await _locationService.getCurrentLocationName();
    final duration = Duration(minutes: durationMinutes);
    
    _currentWalk = WalkRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      startTime: DateTime.now(),
      plannedDuration: duration,
      status: WalkStatus.active,
      startLocation: location ?? destination,
    );
    _remainingSeconds = duration.inSeconds;
    _isGracePeriod = false;
    _startTimer();
    notifyListeners();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        _timer?.cancel();
        if (!_isGracePeriod && _currentWalk?.status != WalkStatus.panic) {
          _isGracePeriod = true;
          _remainingSeconds = 60; 
          _currentWalk = WalkRecord(
            id: _currentWalk!.id,
            startTime: _currentWalk!.startTime,
            plannedDuration: _currentWalk!.plannedDuration,
            status: WalkStatus.warning,
            startLocation: _currentWalk!.startLocation,
          );
          _startTimer();
        } else {
          _handleTimerExpired();
        }
      }
    });
  }

  void extendWalk(int extraMinutes) {
    _isGracePeriod = false;
    if (_currentWalk != null) {
      _currentWalk = WalkRecord(
        id: _currentWalk!.id,
        startTime: _currentWalk!.startTime,
        plannedDuration: _currentWalk!.plannedDuration,
        status: WalkStatus.active,
        startLocation: _currentWalk!.startLocation,
      );
    }
    _remainingSeconds += Duration(minutes: extraMinutes).inSeconds;
    _startTimer();
    notifyListeners();
  }

  Future<void> checkInSafe() async {
    _timer?.cancel();
    if (_currentWalk != null) {
      final record = WalkRecord(
        id: _currentWalk!.id,
        startTime: _currentWalk!.startTime,
        plannedDuration: _currentWalk!.plannedDuration,
        status: WalkStatus.completed,
        startLocation: _currentWalk!.startLocation,
        alertsSent: false,
      );
      _history.insert(0, record);
      await _storageService.saveWalkHistory(_history);
      _currentWalk = null;
    }
    _isGracePeriod = false;
    notifyListeners();
  }

  Future<void> cancelWalk() async {
    _timer?.cancel();
    _currentWalk = null;
    _isGracePeriod = false;
    notifyListeners();
  }

  Future<void> triggerPanic(List<String> phoneNumbers) async {
    _timer?.cancel();
    _isGracePeriod = false;
    if (_currentWalk != null) {
      final locUrl = await _locationService.getLocationUrl();
      if (phoneNumbers.isNotEmpty) {
        await _smsService.sendEmergencySms(
          phoneNumbers: phoneNumbers,
          message: 'EMERGENCY ALERT: I may be in danger. Live location: $locUrl',
        );
      }
      final record = WalkRecord(
        id: _currentWalk!.id,
        startTime: _currentWalk!.startTime,
        plannedDuration: _currentWalk!.plannedDuration,
        status: WalkStatus.panic,
        startLocation: _currentWalk!.startLocation,
        alertsSent: true,
      );
      _history.insert(0, record);
      await _storageService.saveWalkHistory(_history);
      _currentWalk = record;
    }
    notifyListeners();
  }

  Future<void> _handleTimerExpired() async {
    if (_currentWalk != null) {
      final record = WalkRecord(
        id: _currentWalk!.id,
        startTime: _currentWalk!.startTime,
        plannedDuration: _currentWalk!.plannedDuration,
        status: WalkStatus.expired,
        startLocation: _currentWalk!.startLocation,
        alertsSent: true,
      );
      _history.insert(0, record);
      await _storageService.saveWalkHistory(_history);
      _currentWalk = record;
    }
    notifyListeners();
  }

  Future<void> clearHistory() async {
    _history.clear();
    await _storageService.saveWalkHistory(_history);
    notifyListeners();
  }
}
