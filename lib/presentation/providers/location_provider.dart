import 'package:flutter/foundation.dart';

import '../../core/errors/exceptions.dart';
import '../../data/models/location_model.dart';
import '../../data/repositories/location_repository.dart';

class LocationProvider extends ChangeNotifier {
  LocationProvider({
    required LocationRepository locationRepository,
    DateTime Function()? now,
  }) : _locationRepository = locationRepository,
       _now = now ?? DateTime.now;

  /// Minimum gap between two silent refreshes. Resume fires on every
  /// return to the app, including returns from system dialogs.
  static const Duration silentRefreshCooldown = Duration(minutes: 10);

  final LocationRepository _locationRepository;
  final DateTime Function() _now;

  bool _silentRefreshInFlight = false;
  DateTime? _lastSilentRefreshAt;

  LocationModel? _location;
  bool _isLoading = false;
  String? _errorMessage;
  List<LocationModel> _manualCandidates = const <LocationModel>[];

  LocationModel? get location => _location;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<LocationModel> get manualCandidates => _manualCandidates;

  Future<void> loadLocation() async {
    _isLoading = true;
    notifyListeners();

    _location = await _locationRepository.getCachedLocation();
    _errorMessage = null;

    _isLoading = false;
    notifyListeners();
  }

  /// Whether [refreshCurrentLocation] would open the system permission
  /// prompt. Buttons that can open it need a neutral label (App Store
  /// guideline 5.1.1(iv)), so an unreadable status counts as true.
  Future<bool> willPromptForPermission() async {
    try {
      return await _locationRepository.willPromptForPermission();
    } catch (_) {
      return true;
    }
  }

  Future<bool> refreshCurrentLocation() async {
    _isLoading = true;
    notifyListeners();

    try {
      _location = await _locationRepository.getCurrentLocation();
      _errorMessage = null;
      return true;
    } catch (error) {
      if (error is AppException) {
        _errorMessage = error.message;
      } else {
        _errorMessage = 'Unable to get location. Try entering a location.';
      }
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setManualLocation(LocationModel location) async {
    _isLoading = true;
    notifyListeners();

    _location = await _locationRepository.saveManualLocation(location);
    _errorMessage = null;
    _manualCandidates = const <LocationModel>[];

    _isLoading = false;
    notifyListeners();
  }

  /// Silently checks the position and updates location if moved
  /// [thresholdKm] or more. Returns true only to the caller whose call
  /// actually moved the location.
  ///
  /// Never prompts: no permission request, no Play services dialog.
  /// A call while another is in flight, or within
  /// [silentRefreshCooldown] of the last one, returns false without
  /// touching the location stack.
  Future<bool> refreshIfMoved({double thresholdKm = 10}) async {
    if (_location == null || _isLoading || _silentRefreshInFlight) {
      return false;
    }
    final now = _now();
    final last = _lastSilentRefreshAt;
    if (last != null && now.difference(last) < silentRefreshCooldown) {
      return false;
    }
    _silentRefreshInFlight = true;
    _lastSilentRefreshAt = now;
    try {
      final current = await _locationRepository
          .getCurrentLocationSilently()
          .timeout(const Duration(seconds: 8));
      if (current == null || _location == null) {
        return false;
      }
      final distance = _location!.distanceKmTo(current);
      if (distance >= thresholdKm) {
        _location = current;
        _errorMessage = null;
        notifyListeners();
        return true;
      }
      return false;
    } catch (_) {
      // Silently fail - user didn't ask for this, don't show errors
      return false;
    } finally {
      _silentRefreshInFlight = false;
    }
  }

  Future<void> searchManualLocations(String query) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _manualCandidates = await _locationRepository.searchLocations(query);
      if (_manualCandidates.isEmpty) {
        _errorMessage = 'No locations found. Try another search.';
      }
    } catch (error) {
      _manualCandidates = const <LocationModel>[];
      if (error is AppException) {
        _errorMessage = error.message;
      } else {
        _errorMessage = 'Location search failed. Try again.';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
