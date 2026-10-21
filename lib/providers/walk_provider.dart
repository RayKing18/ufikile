import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/walk_record_model.dart';
import '../models/app_settings_model.dart';
import '../services/storage_service.dart';
import '../services/location_service.dart';
import '../services/sms_service.dart';

/// Core provider managing safety walk sessions, active countdowns, and panic dispatch.
class WalkProvider extends ChangeNotifier {
  final StorageService _storageService;
  final LocationService _locationService;
  final SmsService _smsService;

  WalkRecord? _activeWalk;
  List<WalkRecord> _walkHistory = [];
  
  Timer? _timer;
  int _remainingSeconds = 0;
  
  bool _isGracePeriod = false;
  int _gracePeriodSeconds = 0;
  
  bool _isEmergencyDispatched = false;

  WalkProvider(
    this._storageService,
    this._locationService,
    this._smsService,
  ) {
    _loadState();
  }

  // ───────── GETTERS ─────────

  WalkRecord? get activeWalk => _activeWalk;
  List<WalkRecord> get walkHistory => List.unmodifiable(_walkHistory);
  bool get hasActiveWalk => _activeWalk != null;
  int get remainingSeconds => _remainingSeconds;
  bool get isGracePeriod => _isGracePeriod;
  int get gracePeriodSeconds => _gracePeriodSeconds;
  bool get isEmergencyDispatched => _isEmergencyDispatched;

  // ───────── INITIALIZATION ─────────

  void _loadState() {
    _walkHistory = _storageService.getWalkHistory();
    _activeWalk = _storageService.getActiveWalk();

    if (_activeWalk != null) {
      if (_activeWalk!.isExpired) {
        // Active walk expired while app was closed
        _remainingSeconds = 0;
        _isGracePeriod = true;
      } else {
        _remainingSeconds = _activeWalk!.remainingTime.inSeconds;
        _startTimer();
      }
    }
    notifyListeners();
  }

  // ───────── WALK SESSION CONTROL ─────────

  /// Starts a new safety walk session
  Future<bool> startWalk({
    required String destination,
    required int durationMinutes,
  }) async {
    if (_activeWalk != null) return false;

    // Fetch initial GPS coordinates
    final position = await _locationService.getCurrentPosition();
    String? startAddress;

    if (position != null) {
      startAddress = await _locationService.getReadableAddress(
        position.latitude,
        position.longitude,
      );
    }

    final newWalk = WalkRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      destination: destination,
      startTime: DateTime.now(),
      expectedDurationMinutes: durationMinutes,
      status: WalkStatus.active,
      startAddress: startAddress,
      startLatitude: position?.latitude,
      startLongitude: position?.longitude,
    );

    _activeWalk = newWalk;
    _remainingSeconds = durationMinutes * 60;
    _isGracePeriod = false;
    _isEmergencyDispatched = false;

    await _storageService.saveActiveWalk(_activeWalk);
    _startTimer();
    notifyListeners();
    return true;
  }

  /// User safe check-in action
  Future<void> checkInSafe() async {
    if (_activeWalk == null) return;

    _stopTimer();

    final position = await _locationService.getCurrentPosition();
    String? endAddress;
    if (position != null) {
      endAddress = await _locationService.getReadableAddress(
        position.latitude,
        position.longitude,
      );
    }

    final completedWalk = _activeWalk!.copyWith(
      actualEndTime: DateTime.now(),
      status: WalkStatus.completed,
      endAddress: endAddress,
    );

    _walkHistory.insert(0, completedWalk);
    await _storageService.saveWalkHistory(_walkHistory);
    
    _activeWalk = null;
    await _storageService.saveActiveWalk(null);
    
    _isGracePeriod = false;
    notifyListeners();
  }

  /// Extends active walk duration by additional minutes
  Future<void> extendWalk(int extraMinutes) async {
    if (_activeWalk == null) return;

    final updatedWalk = _activeWalk!.copyWith(
      expectedDurationMinutes: _activeWalk!.expectedDurationMinutes + extraMinutes,
    );

    _activeWalk = updatedWalk;
    _remainingSeconds += extraMinutes * 60;
    _isGracePeriod = false;

    await _storageService.saveActiveWalk(_activeWalk);
    _startTimer();
    notifyListeners();
  }

  /// Cancels walk manually without completing
  Future<void> cancelWalk() async {
    if (_activeWalk == null) return;

    _stopTimer();

    final canceledWalk = _activeWalk!.copyWith(
      actualEndTime: DateTime.now(),
      status: WalkStatus.canceled,
    );

    _walkHistory.insert(0, canceledWalk);
    await _storageService.saveWalkHistory(_walkHistory);

    _activeWalk = null;
    await _storageService.saveActiveWalk(null);
    
    _isGracePeriod = false;
    notifyListeners();
  }

  /// Triggers immediate Panic SOS dispatch
  Future<void> triggerPanic({
    required List<String> recipientNumbers,
    required AppSettings settings,
  }) async {
    _stopTimer();
    _isEmergencyDispatched = true;

    final position = await _locationService.getCurrentPosition();
    String locationStr = "Unknown location";

    if (position != null) {
      final googleMapsUrl = _locationService.generateGoogleMapsUrl(
        position.latitude,
        position.longitude,
      );
      final address = await _locationService.getReadableAddress(
        position.latitude,
        position.longitude,
      );
      locationStr = "$address ($googleMapsUrl)";
    }

    // Format and send SMS
    final message = _smsService.formatEmergencyMessage(
      template: settings.customSmsTemplate,
      locationString: locationStr,
    );

    await _smsService.sendEmergencySms(
      phoneNumbers: recipientNumbers,
      message: message,
    );

    if (_activeWalk != null) {
      final panicWalk = _activeWalk!.copyWith(
        actualEndTime: DateTime.now(),
        status: WalkStatus.panicTriggered,
      );
      _walkHistory.insert(0, panicWalk);
      await _storageService.saveWalkHistory(_walkHistory);
      _activeWalk = null;
      await _storageService.saveActiveWalk(null);
    }

    notifyListeners();
  }

  // ───────── TIMER INTERNAL LOGIC ─────────

  void _startTimer() {
    _stopTimer();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        _stopTimer();
        _startGracePeriod();
      }
    });
  }

  void _startGracePeriod() {
    _isGracePeriod = true;
    final settings = _storageService.getSettings();
    _gracePeriodSeconds = settings.gracePeriodSeconds;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_gracePeriodSeconds > 0) {
        _gracePeriodSeconds--;
        notifyListeners();
      } else {
        _stopTimer();
        // Grace period expired: auto-trigger panic if enabled
        if (settings.autoSmsEnabled && !_isEmergencyDispatched) {
          final contacts = _storageService.getContacts();
          final numbers = contacts.map((c) => c.phoneNumber).toList();
          triggerPanic(recipientNumbers: numbers, settings: settings);
        }
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }
}
