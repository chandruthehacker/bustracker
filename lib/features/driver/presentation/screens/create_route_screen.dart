import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:bustracker/core/theme/app_theme.dart';
import 'package:bustracker/core/utils/location_point.dart';
import 'package:bustracker/core/utils/location_permission_helper.dart';
import 'package:bustracker/core/utils/error_snackbar.dart';
import 'package:bustracker/features/auth/presentation/providers/auth_providers.dart';
import 'package:bustracker/features/driver/domain/entities/route.dart';
import 'package:bustracker/features/driver/presentation/providers/driver_providers.dart';

/// Full-screen route creation with:
/// - From/To text fields with Google Places autocomplete
/// - Stops between From/To as input fields (type or pick on map)
/// - Long-press map to pick locations
/// - Stop name auto-detection via reverse geocoding
/// - Reorderable stops list
/// - Collapsible route alternatives list
/// - Scrollable, dismissible autocomplete suggestions
class CreateRouteScreen extends ConsumerStatefulWidget {
  final dynamic existingRoute;
  const CreateRouteScreen({super.key, this.existingRoute});

  @override
  ConsumerState<CreateRouteScreen> createState() => _CreateRouteScreenState();
}

class _CreateRouteScreenState extends ConsumerState<CreateRouteScreen> {
  static const _mapsApiKey = 'AIzaSyC-HfBlknz-ESeE9Jbh2oZKucmphyiW1XA';

  final _fromController = TextEditingController();
  final _toController = TextEditingController();
  final Completer<GoogleMapController> _mapController = Completer();

  // Stop text controllers (created dynamically)
  final List<TextEditingController> _stopControllers = [];

  LatLng? _startLocation;
  String? _startName;
  final List<LatLng?> _stops = []; // nullable = typed name but no coords yet
  final List<String> _stopNames = [];
  LatLng? _endLocation;
  String? _endName;

  _PickingMode _pickingMode = _PickingMode.none;
  int _pickingStopIndex = -1; // which stop is being picked on map
  bool _isSaving = false;
  bool _isFetchingRoute = false;
  bool _isReverseGeocoding = false;

  // Directions results — support multiple alternatives
  List<_RouteOption> _routeOptions = [];
  int _selectedRouteIndex = 0;
  bool _routeListExpanded = true;

  LatLng _mapCenter = const LatLng(12.9716, 77.5946);

  // Dock state and map type
  bool _dockExpanded = true;
  MapType _mapType = MapType.normal;

  // Auto-generated route name
  String get _autoRouteName {
    final from = _startName ?? _fromController.text.trim();
    final to = _endName ?? _toController.text.trim();
    if (from.isNotEmpty && to.isNotEmpty) return '$from to $to';
    if (from.isNotEmpty) return from;
    return '';
  }

  // Autocomplete
  List<_PlacePrediction> _predictions = [];
  _AutocompleteTarget _autocompleteTarget = _AutocompleteTarget.none;
  int _autocompleteStopIndex = -1; // which stop field triggered autocomplete
  bool _predictionsCollapsed = false; // user manually collapsed
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _moveToCurrentLocation();
    final existing = widget.existingRoute;
    if (existing != null) {
      _startLocation = LatLng(
        existing.startLocation.latitude,
        existing.startLocation.longitude,
      );
      _startName = existing.startLocation.name;
      _fromController.text = _startName ?? '';
      _endLocation = LatLng(
        existing.endLocation.latitude,
        existing.endLocation.longitude,
      );
      _endName = existing.endLocation.name;
      _toController.text = _endName ?? '';
      for (final stop in existing.stops) {
        _stops.add(LatLng(stop.latitude, stop.longitude));
        _stopNames.add(stop.name ?? '');
        final ctrl = TextEditingController(text: stop.name ?? '');
        _stopControllers.add(ctrl);
      }
      _sortStopsAlphabetically();
      _dockExpanded = false; // Route populated, show collapsed
      _fetchDirections();
    }
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    for (final c in _stopControllers) {
      c.dispose();
    }
    _debounce?.cancel();
    if (_mapController.isCompleted) {
      _mapController.future.then((c) => c.dispose());
    }
    super.dispose();
  }

  Future<void> _moveToCurrentLocation() async {
    try {
      final granted =
          await LocationPermissionHelper.checkAndRequestLocationPermission(
              context);
      if (!granted || !mounted) return;

      // 1. Try last-known position for instant centering
      final lastPos = await Geolocator.getLastKnownPosition();
      if (lastPos != null && mounted) {
        setState(() => _mapCenter = LatLng(lastPos.latitude, lastPos.longitude));
        if (_mapController.isCompleted) {
          final ctrl = await _mapController.future;
          await ctrl.animateCamera(CameraUpdate.newCameraPosition(
            CameraPosition(target: _mapCenter, zoom: 15),
          ));
        }
      }

      // 2. Then get high-accuracy position (with timeout)
      final pos = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high),
      ).timeout(const Duration(seconds: 10));
      if (!mounted) return;
      setState(() => _mapCenter = LatLng(pos.latitude, pos.longitude));
      final ctrl = await _mapController.future;
      await ctrl.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(target: _mapCenter, zoom: 15),
      ));
    } catch (e) {
      // Silent — map still works at last-known or fallback position
      debugPrint('Move to current location: $e');
    }
  }

  // ── Place Autocomplete ────────────────────────────────────────

  void _onFieldChanged(String value, _AutocompleteTarget target,
      {int stopIndex = -1}) {
    _autocompleteTarget = target;
    _autocompleteStopIndex = stopIndex;
    _predictionsCollapsed = false; // auto-reopen on typing
    _debouncedSearch(value);
  }

  void _debouncedSearch(String input) {
    _debounce?.cancel();
    if (input.length < 3) {
      setState(() => _predictions = []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _fetchPlacePredictions(input);
    });
  }

  /// Returns place predictions without setting widget state (for sheets).
  Future<List<_PlacePrediction>> _fetchPlaces(String input) async {
    try {
      final location = _mapCenter;
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/autocomplete/json'
        '?input=${Uri.encodeComponent(input)}'
        '&location=${location.latitude},${location.longitude}'
        '&radius=50000'
        '&key=$_mapsApiKey',
      );
      final resp = await http.get(url).timeout(const Duration(seconds: 10));
      if (resp.statusCode == 200) {
        final data = json.decode(resp.body);
        if (data['status'] == 'OK') {
          return (data['predictions'] as List)
              .take(5)
              .map((p) => _PlacePrediction(
                    placeId: p['place_id'] as String,
                    description: p['description'] as String,
                    mainText:
                        p['structured_formatting']['main_text'] as String,
                  ))
              .toList();
        }
        if (data['status'] == 'ZERO_RESULTS') return [];
        if (data['status'] == 'REQUEST_DENIED' || data['status'] == 'OVER_QUERY_LIMIT') {
          if (mounted) showWarningSnackBar(context, 'Places search limit reached. Try again later.');
        }
      }
    } catch (e) {
      if (mounted && e.toString().contains('TimeoutException')) {
        showWarningSnackBar(context, 'Places search timed out. Check your connection.');
      }
    }
    return [];
  }

  Future<void> _fetchPlacePredictions(String input) async {
    try {
      final location = _mapCenter;
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/autocomplete/json'
        '?input=${Uri.encodeComponent(input)}'
        '&location=${location.latitude},${location.longitude}'
        '&radius=50000'
        '&key=$_mapsApiKey',
      );
      final resp = await http.get(url).timeout(const Duration(seconds: 10));
      if (resp.statusCode == 200) {
        final data = json.decode(resp.body);
        if (data['status'] == 'OK') {
          final list = (data['predictions'] as List)
              .take(5)
              .map((p) => _PlacePrediction(
                    placeId: p['place_id'] as String,
                    description: p['description'] as String,
                    mainText:
                        p['structured_formatting']['main_text'] as String,
                  ))
              .toList();
          if (mounted) setState(() => _predictions = list);
        } else if (data['status'] == 'ZERO_RESULTS') {
          if (mounted) setState(() => _predictions = []);
        }
      } else {
        if (mounted) showWarningSnackBar(context, 'Places API error. Please try again.');
      }
    } catch (e) {
      if (mounted && e.toString().contains('TimeoutException')) {
        showWarningSnackBar(context, 'Search timed out. Check your connection.');
      }
    }
  }

  Future<LatLng?> _getPlaceLatLng(String placeId) async {
    try {
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/place/details/json'
        '?place_id=$placeId'
        '&fields=geometry'
        '&key=$_mapsApiKey',
      );
      final resp = await http.get(url).timeout(const Duration(seconds: 10));
      if (resp.statusCode == 200) {
        final data = json.decode(resp.body);
        if (data['status'] == 'OK') {
          final loc = data['result']['geometry']['location'];
          return LatLng(
            (loc['lat'] as num).toDouble(),
            (loc['lng'] as num).toDouble(),
          );
        }
      }
    } catch (e) {
      if (mounted) showErrorSnackBar(context, 'Failed to get location details. Please try again.');
    }
    return null;
  }

  Future<void> _onPredictionSelected(_PlacePrediction pred) async {
    final target = _autocompleteTarget;
    final stopIdx = _autocompleteStopIndex;
    setState(() => _predictions = []);
    final latLng = await _getPlaceLatLng(pred.placeId);
    if (latLng == null || !mounted) return;

    switch (target) {
      case _AutocompleteTarget.from:
        setState(() {
          _startLocation = latLng;
          _startName = pred.mainText;
          _fromController.text = pred.mainText;
        });
        break;
      case _AutocompleteTarget.to:
        setState(() {
          _endLocation = latLng;
          _endName = pred.mainText;
          _toController.text = pred.mainText;
        });
        break;
      case _AutocompleteTarget.stop:
        if (stopIdx >= 0 && stopIdx < _stops.length) {
          setState(() {
            _stops[stopIdx] = latLng;
            _stopNames[stopIdx] = pred.mainText;
            _stopControllers[stopIdx].text = pred.mainText;
            _sortStopsAlphabetically();
          });
        }
        break;
      case _AutocompleteTarget.none:
        break;
    }
    _autocompleteTarget = _AutocompleteTarget.none;
    _animateToLatLng(latLng);
    _fetchDirections();
  }

  Future<void> _animateToLatLng(LatLng pos) async {
    try {
      final ctrl = await _mapController.future;
      await ctrl.animateCamera(CameraUpdate.newLatLngZoom(pos, 15));
    } catch (e) {
      debugPrint('Map animation failed: $e');
    }
  }

  // ── Reverse Geocode ───────────────────────────────────────────

  Future<String> _reverseGeocode(LatLng pos) async {
    try {
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/geocode/json'
        '?latlng=${pos.latitude},${pos.longitude}'
        '&key=$_mapsApiKey',
      );
      final resp = await http.get(url);
      if (resp.statusCode == 200) {
        final data = json.decode(resp.body);
        if (data['status'] == 'OK' &&
            (data['results'] as List).isNotEmpty) {
          final result = data['results'][0];
          final components = result['address_components'] as List;
          for (final comp in components) {
            final types = (comp['types'] as List).cast<String>();
            if (types.contains('sublocality_level_1') ||
                types.contains('locality')) {
              return comp['long_name'] as String;
            }
          }
          final formatted = result['formatted_address'] as String;
          return formatted.split(',').first.trim();
        }
      }
    } catch (e) {
      debugPrint('Reverse geocode failed: $e');
    }
    return '${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}';
  }

  // ── Map Tap / Long Press ──────────────────────────────────────

  void _onMapTap(LatLng position) {
    // Dismiss predictions on map tap
    if (_predictions.isNotEmpty) {
      setState(() => _predictions = []);
      return;
    }
    if (_pickingMode == _PickingMode.none) return;
    _applyPickedLocation(position);
  }

  void _onMapLongPress(LatLng position) {
    if (_pickingMode != _PickingMode.none) {
      _applyPickedLocation(position);
      return;
    }
    _showLongPressOptions(position);
  }

  void _showLongPressOptions(LatLng position) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Set location as...',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _optionTile('Start Location', Icons.flag, AppTheme.successGreen,
                () {
              Navigator.pop(ctx);
              _applyPickedLocation(position, mode: _PickingMode.start);
            }),
            _optionTile(
                'Add Stop', Icons.add_location_alt, AppTheme.warningOrange,
                () {
              Navigator.pop(ctx);
              // Add a new stop then apply location
              _addEmptyStop();
              _applyPickedLocation(position,
                  mode: _PickingMode.stop,
                  stopIndex: _stops.length - 1);
            }),
            _optionTile(
                'End Location', Icons.sports_score, AppTheme.errorRed, () {
              Navigator.pop(ctx);
              _applyPickedLocation(position, mode: _PickingMode.end);
            }),
          ],
        ),
      ),
    );
  }

  Widget _optionTile(
      String text, IconData icon, Color color, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(text, style: const TextStyle(color: Colors.white)),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }

  Future<void> _applyPickedLocation(LatLng position,
      {_PickingMode? mode, int? stopIndex}) async {
    final effectiveMode = mode ?? _pickingMode;
    final effectiveStopIdx = stopIndex ?? _pickingStopIndex;

    setState(() => _isReverseGeocoding = true);
    final name = await _reverseGeocode(position);
    if (!mounted) return;
    setState(() => _isReverseGeocoding = false);

    switch (effectiveMode) {
      case _PickingMode.start:
        setState(() {
          _startLocation = position;
          _startName = name;
          _fromController.text = name;
          _pickingMode = _PickingMode.none;
        });
        _fetchDirections();
        break;
      case _PickingMode.stop:
        if (effectiveStopIdx >= 0 && effectiveStopIdx < _stops.length) {
          setState(() {
            _stops[effectiveStopIdx] = position;
            _stopNames[effectiveStopIdx] = name;
            if (effectiveStopIdx < _stopControllers.length) {
              _stopControllers[effectiveStopIdx].text = name;
            }
            _pickingMode = _PickingMode.none;
            _pickingStopIndex = -1;
            _sortStopsAlphabetically();
          });
          _fetchDirections();
        }
        break;
      case _PickingMode.end:
        setState(() {
          _endLocation = position;
          _endName = name;
          _toController.text = name;
          _pickingMode = _PickingMode.none;
        });
        _fetchDirections();
        break;
      case _PickingMode.none:
        break;
    }
  }

  // ── Stop management ───────────────────────────────────────────

  void _addEmptyStop() {
    setState(() {
      _stops.add(null);
      _stopNames.add('');
      final ctrl = TextEditingController();
      _stopControllers.add(ctrl);
    });
  }

  void _removeStop(int index) {
    setState(() {
      _stops.removeAt(index);
      _stopNames.removeAt(index);
      _stopControllers[index].dispose();
      _stopControllers.removeAt(index);
    });
    _fetchDirections();
  }

  void _reorderStops(int oldIdx, int newIdx) {
    setState(() {
      if (newIdx > oldIdx) newIdx--;
      final stop = _stops.removeAt(oldIdx);
      final name = _stopNames.removeAt(oldIdx);
      final ctrl = _stopControllers.removeAt(oldIdx);
      _stops.insert(newIdx, stop);
      _stopNames.insert(newIdx, name);
      _stopControllers.insert(newIdx, ctrl);
    });
    _fetchDirections();
  }

  /// Sort stops alphabetically by name (empty names go to end).
  void _sortStopsAlphabetically() {
    if (_stops.length <= 1) return;
    final indices = List.generate(_stops.length, (i) => i);
    indices.sort((a, b) {
      final nameA = _stopNames[a].toLowerCase();
      final nameB = _stopNames[b].toLowerCase();
      if (nameA.isEmpty && nameB.isEmpty) return 0;
      if (nameA.isEmpty) return 1;
      if (nameB.isEmpty) return -1;
      return nameA.compareTo(nameB);
    });
    final newStops = indices.map((i) => _stops[i]).toList();
    final newNames = indices.map((i) => _stopNames[i]).toList();
    final newCtrls = indices.map((i) => _stopControllers[i]).toList();
    _stops
      ..clear()
      ..addAll(newStops);
    _stopNames
      ..clear()
      ..addAll(newNames);
    _stopControllers
      ..clear()
      ..addAll(newCtrls);
  }

  // ── Directions API (with alternatives) ────────────────────────

  Future<void> _fetchDirections() async {
    if (_startLocation == null || _endLocation == null) return;
    setState(() => _isFetchingRoute = true);

    try {
      final origin =
          '${_startLocation!.latitude},${_startLocation!.longitude}';
      final destination =
          '${_endLocation!.latitude},${_endLocation!.longitude}';

      // Only include stops that have actual coordinates
      final resolvedStops =
          _stops.where((s) => s != null).map((s) => s!).toList();

      String waypointsParam = '';
      if (resolvedStops.isNotEmpty) {
        final wps = resolvedStops
            .map((s) => '${s.latitude},${s.longitude}')
            .join('|');
        waypointsParam = '&waypoints=$wps';
      }

      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/directions/json'
        '?origin=$origin'
        '&destination=$destination'
        '$waypointsParam'
        '&mode=driving'
        '&alternatives=true'
        '&key=$_mapsApiKey',
      );

      final response = await http.get(url).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK' && (data['routes'] as List).isNotEmpty) {
          final routes = data['routes'] as List;
          final options = <_RouteOption>[];

          for (int i = 0; i < routes.length; i++) {
            final route = routes[i];
            final polyline =
                route['overview_polyline']['points'] as String;
            int totalDist = 0;
            int totalDur = 0;
            for (final leg in route['legs']) {
              totalDist += (leg['distance']['value'] as int);
              totalDur += (leg['duration']['value'] as int);
            }
            options.add(_RouteOption(
              encodedPolyline: polyline,
              points: _decodePolyline(polyline),
              distanceMeters: totalDist,
              durationSeconds: totalDur,
              distanceText:
                  '${(totalDist / 1000).toStringAsFixed(1)} km',
              durationText: _formatDuration(totalDur),
              summary: route['summary'] as String? ?? 'Route ${i + 1}',
            ));
          }

          if (mounted) {
            setState(() {
              _routeOptions = options;
              _selectedRouteIndex = 0;
            });
          }
        } else {
          // No routes found — give user-friendly feedback
          final status = data['status'] as String? ?? 'UNKNOWN';
          String message;
          switch (status) {
            case 'ZERO_RESULTS' || 'NOT_FOUND':
              message = 'No routes found for the selected locations. '
                  'The locations may be too far apart or not connected by road.';
            case 'MAX_WAYPOINTS_EXCEEDED':
              message = 'Too many stops. Please remove some and try again.';
            case 'OVER_DAILY_LIMIT' || 'OVER_QUERY_LIMIT':
              message = 'Maps API limit reached. Please try again later.';
            case 'REQUEST_DENIED':
              message = 'Directions request denied. Please check API key.';
            default:
              message = 'No routes found for the selected locations.';
          }
          if (mounted) {
            showWarningSnackBar(context, message);
            setState(() {
              _routeOptions = [];
              _selectedRouteIndex = 0;
            });
          }
        }
      } else {
        if (mounted) {
          showErrorSnackBar(context, 'Server error (${response.statusCode}). Please try again.');
        }
      }
    } catch (e) {
      if (mounted) {
        if (e.toString().contains('TimeoutException')) {
          showErrorSnackBar(context, 'Route request timed out. Check your internet connection.');
        } else {
          showErrorSnackBar(context, 'Failed to fetch route. Please check your connection and try again.');
        }
      }
    } finally {
      if (mounted) setState(() => _isFetchingRoute = false);
    }
  }

  String _formatDuration(int seconds) {
    if (seconds < 60) return '${seconds}s';
    final mins = seconds ~/ 60;
    if (mins < 60) return '$mins min';
    final hours = mins ~/ 60;
    final remMins = mins % 60;
    return '${hours}h ${remMins}m';
  }

  List<LatLng> _decodePolyline(String encoded) {
    final points = <LatLng>[];
    int index = 0, lat = 0, lng = 0;
    while (index < encoded.length) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);
      lat += (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);
      lng += (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      points.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return points;
  }

  // ── Markers & Polylines ───────────────────────────────────────

  Set<Marker> _buildMarkers() {
    final markers = <Marker>{};
    if (_startLocation != null) {
      markers.add(Marker(
        markerId: const MarkerId('start'),
        position: _startLocation!,
        icon:
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: InfoWindow(title: 'Start', snippet: _startName ?? ''),
      ));
    }
    for (int i = 0; i < _stops.length; i++) {
      if (_stops[i] != null) {
        markers.add(Marker(
          markerId: MarkerId('stop_$i'),
          position: _stops[i]!,
          icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueOrange),
          infoWindow: InfoWindow(
            title: 'Stop ${i + 1}',
            snippet: i < _stopNames.length ? _stopNames[i] : '',
          ),
        ));
      }
    }
    if (_endLocation != null) {
      markers.add(Marker(
        markerId: const MarkerId('end'),
        position: _endLocation!,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(title: 'End', snippet: _endName ?? ''),
      ));
    }
    return markers;
  }

  Set<Polyline> _buildPolylines(Color primaryColor) {
    final polylines = <Polyline>{};

    for (int i = 0; i < _routeOptions.length; i++) {
      final opt = _routeOptions[i];
      final isSelected = i == _selectedRouteIndex;
      if (opt.points.length >= 2) {
        polylines.add(Polyline(
          polylineId: PolylineId('route_$i'),
          points: opt.points,
          color: isSelected
              ? primaryColor
              : Colors.white.withValues(alpha: 0.3),
          width: isSelected ? 5 : 3,
          patterns: isSelected
              ? []
              : [PatternItem.dash(12), PatternItem.gap(8)],
          zIndex: isSelected ? 2 : 1,
        ));
      }
    }

    if (_routeOptions.isEmpty) {
      final allPts = <LatLng>[
        if (_startLocation != null) _startLocation!,
        ..._stops.where((s) => s != null).map((s) => s!),
        if (_endLocation != null) _endLocation!,
      ];
      if (allPts.length >= 2) {
        polylines.add(Polyline(
          polylineId: const PolylineId('straight_route'),
          points: allPts,
          color: primaryColor.withValues(alpha: 0.5),
          width: 3,
          patterns: [PatternItem.dash(12), PatternItem.gap(8)],
        ));
      }
    }
    return polylines;
  }

  // ── Save ──────────────────────────────────────────────────────

  Future<void> _saveRoute() async {
    if (_autoRouteName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please set start and end locations to generate a route name')),
      );
      return;
    }
    if (_startLocation == null || _endLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please set both start and end locations')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final user = ref.read(currentUserProvider);
      if (user == null) return;

      final selected = _routeOptions.isNotEmpty
          ? _routeOptions[_selectedRouteIndex]
          : null;

      // Build stops list — include ones with coordinates;
      // for typed-only stops, use the name but skip (no coords)
      final validStops = <LocationPoint>[];
      for (int i = 0; i < _stops.length; i++) {
        if (_stops[i] != null) {
          validStops.add(LocationPoint(
            latitude: _stops[i]!.latitude,
            longitude: _stops[i]!.longitude,
            name: i < _stopNames.length ? _stopNames[i] : null,
          ));
        }
      }

      final existingId = (widget.existingRoute?.routeId as String?) ?? '';
      final route = RouteEntity(
        routeId: existingId,
        name: _autoRouteName,
        driverId: user.uid,
        vehicleId: user.vehicleId ?? '',
        startLocation: LocationPoint(
          latitude: _startLocation!.latitude,
          longitude: _startLocation!.longitude,
          name: _startName,
        ),
        stops: validStops,
        endLocation: LocationPoint(
          latitude: _endLocation!.latitude,
          longitude: _endLocation!.longitude,
          name: _endName,
        ),
        encodedPolyline: selected?.encodedPolyline ?? '',
        distanceMeters: selected?.distanceMeters ?? 0,
        durationSeconds: selected?.durationSeconds ?? 0,
      );

      final isEdit = existingId.isNotEmpty;
      if (isEdit) {
        await ref.read(driverRepositoryProvider).updateRoute(route);
      } else {
        await ref.read(driverRepositoryProvider).createRoute(route);
      }

      if (mounted) {
        Navigator.pop(context);
        showSuccessSnackBar(context, isEdit ? 'Route updated successfully!' : 'Route created successfully!');
      }
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) {
        showErrorSnackBar(context, e);
      }
    }
  }

  // ══════════════════════════════════════════════════════════════
  // ══  BUILD UI  ═══════════════════════════════════════════════
  // ══════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // ── Full-screen Google Map ──────────────────────────────
          GoogleMap(
            mapType: _mapType,
            initialCameraPosition:
                CameraPosition(target: _mapCenter, zoom: 14),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            markers: _buildMarkers(),
            polylines: _buildPolylines(primaryColor),
            onMapCreated: (ctrl) {
              if (!_mapController.isCompleted) {
                _mapController.complete(ctrl);
              }
            },
            onTap: _onMapTap,
            onLongPress: _onMapLongPress,
          ),

          // ── Route Dock (collapsed / expanded) ──────────────────
          SafeArea(
            bottom: false,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SizeTransition(
                    sizeFactor: animation,
                    axisAlignment: -1,
                    child: child,
                  ),
                );
              },
              child: _dockExpanded
                  ? _buildExpandedDock(primaryColor)
                  : _buildCollapsedDock(primaryColor),
            ),
          ),

          // ── Map Controls (center-right) ────────────────────────
          if (!_dockExpanded)
            Positioned(
              right: 16,
              top: 0,
              bottom: (_startLocation != null && _endLocation != null)
                  ? 170
                  : 0,
              child: SafeArea(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _mapControlButton(
                        heroTag: 'zoomIn',
                        icon: Icons.add,
                        color: primaryColor,
                        onTap: () async {
                          final ctrl = await _mapController.future;
                          ctrl.animateCamera(CameraUpdate.zoomIn());
                        },
                      ),
                      const SizedBox(height: 8),
                      _mapControlButton(
                        heroTag: 'zoomOut',
                        icon: Icons.remove,
                        color: primaryColor,
                        onTap: () async {
                          final ctrl = await _mapController.future;
                          ctrl.animateCamera(CameraUpdate.zoomOut());
                        },
                      ),
                      const SizedBox(height: 14),
                      _mapControlButton(
                        heroTag: 'myLoc',
                        icon: Icons.my_location,
                        color: primaryColor,
                        onTap: _moveToCurrentLocation,
                      ),
                      const SizedBox(height: 8),
                      _mapControlButton(
                        heroTag: 'mapType',
                        icon: _mapType == MapType.normal
                            ? Icons.satellite_alt
                            : Icons.map_outlined,
                        color: primaryColor,
                        onTap: () => setState(() {
                          _mapType = _mapType == MapType.normal
                              ? MapType.satellite
                              : MapType.normal;
                        }),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // ── Autocomplete predictions (overlay only when dock collapsed) ──
          if (_predictions.isNotEmpty && !_predictionsCollapsed && !_dockExpanded)
            _buildPredictionsList(primaryColor),

          // ── Loading indicator ───────────────────────────────────
          if (_isFetchingRoute || _isReverseGeocoding)
            Positioned(
              bottom: (_startLocation != null &&
                      _endLocation != null &&
                      !_dockExpanded)
                  ? 160
                  : 32,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.darkCard.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _isReverseGeocoding
                          ? 'Detecting location name...'
                          : 'Finding routes...',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // ── Picking mode banner ────────────────────────────────
          if (_pickingMode != _PickingMode.none &&
              !_isFetchingRoute &&
              !_isReverseGeocoding)
            Positioned(
              bottom: (_startLocation != null &&
                      _endLocation != null &&
                      !_dockExpanded)
                  ? 160
                  : 32,
              left: 16,
              right: 16,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.accentAmber,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.touch_app, color: Colors.black87),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Tap map to set ${_pickingMode.label}',
                        style: const TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() {
                        _pickingMode = _PickingMode.none;
                        _pickingStopIndex = -1;
                      }),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black12,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.close,
                            color: Colors.black54, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // ── Bottom Panel (route options) ───────────────────────
          if (_startLocation != null &&
              _endLocation != null &&
              !_dockExpanded)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildBottomPanel(primaryColor),
            ),
        ],
      ),
    );
  }

  // ── Map Control Button ────────────────────────────────────────

  Widget _mapControlButton({
    required String heroTag,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppTheme.darkCard.withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(12),
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          child: Icon(icon, color: color, size: 22),
        ),
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════
  //  COLLAPSED DOCK — Summary bar at top
  // ═════════════════════════════════════════════════════════════

  Widget _buildCollapsedDock(Color primaryColor) {
    final hasRoute = _routeOptions.isNotEmpty;
    final selected = hasRoute ? _routeOptions[_selectedRouteIndex] : null;

    return Padding(
      key: const ValueKey('dock_collapsed'),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
      child: GestureDetector(
        onTap: () => setState(() => _dockExpanded = true),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.darkSurface.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(14),
            border:
                Border.all(color: primaryColor.withValues(alpha: 0.12)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  // Back button
                  _dockIconButton(
                    icon: Icons.arrow_back,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 10),

                  // Route summary
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // From → Stops → To
                        Row(
                          children: [
                            _summaryDot(AppTheme.successGreen),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                _startName ?? 'Start',
                                style: TextStyle(
                                  color: _startLocation != null
                                      ? Colors.white
                                      : Colors.white38,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: Icon(Icons.arrow_forward_ios,
                                  color: Colors.white24, size: 9),
                            ),
                            if (_stops.isNotEmpty) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 5, vertical: 1),
                                decoration: BoxDecoration(
                                  color: AppTheme.warningOrange
                                      .withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  '${_stops.length} stop${_stops.length > 1 ? 's' : ''}',
                                  style: const TextStyle(
                                    color: AppTheme.warningOrange,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: Icon(Icons.arrow_forward_ios,
                                    color: Colors.white24, size: 9),
                              ),
                            ],
                            _summaryDot(AppTheme.errorRed),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                _endName ?? 'End',
                                style: TextStyle(
                                  color: _endLocation != null
                                      ? Colors.white
                                      : Colors.white38,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),

                        // Distance + duration
                        if (selected != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Row(
                              children: [
                                Icon(Icons.straighten,
                                    color: Colors.white38, size: 12),
                                const SizedBox(width: 4),
                                Text(
                                  selected.distanceText,
                                  style: const TextStyle(
                                      color: Colors.white54, fontSize: 11),
                                ),
                                const SizedBox(width: 10),
                                Icon(Icons.schedule,
                                    color: Colors.white38, size: 12),
                                const SizedBox(width: 4),
                                Text(
                                  selected.durationText,
                                  style: const TextStyle(
                                      color: Colors.white54, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),

                  // Save button
                  GestureDetector(
                    onTap: _isSaving ? null : _saveRoute,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [primaryColor, AppTheme.accentAmber],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: primaryColor.withValues(alpha: 0.25),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Text(
                              'Save',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryDot(Color color) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  Widget _dockIconButton(
      {required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════
  //  EXPANDED DOCK — Full route editor panel
  // ═════════════════════════════════════════════════════════════

  Widget _buildExpandedDock(Color primaryColor) {
    final hasRoute = _routeOptions.isNotEmpty;
    final selected = hasRoute ? _routeOptions[_selectedRouteIndex] : null;

    return Container(
      key: const ValueKey('dock_expanded'),
      margin: const EdgeInsets.fromLTRB(10, 6, 10, 0),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.50,
      ),
      decoration: BoxDecoration(
        color: AppTheme.darkSurface.withValues(alpha: 0.98),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: primaryColor.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Header ──
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 8),
              child: Row(
                children: [
                  _dockIconButton(
                    icon: Icons.arrow_back,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.existingRoute != null
                          ? 'Edit Route'
                          : 'Route Editor',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        setState(() => _dockExpanded = false),
                    style: TextButton.styleFrom(
                      backgroundColor:
                          primaryColor.withValues(alpha: 0.12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                    ),
                    child: Text(
                      'Done',
                      style: TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Divider(
                color: Colors.white.withValues(alpha: 0.08), height: 1),

            // ── Route editor content (scrollable) ──
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Start location
                    _buildDockLocationRow(
                      color: AppTheme.successGreen,
                      label: 'start',
                      controller: _fromController,
                      isSet: _startLocation != null,
                      onChanged: (v) =>
                          _onFieldChanged(v, _AutocompleteTarget.from),
                      onMapPick: () {
                        setState(() {
                          _pickingMode = _PickingMode.start;
                          _dockExpanded = false;
                        });
                      },
                      onCurrentLocation: () =>
                          _useCurrentLocationFor('start'),
                      onClear: _startLocation != null
                          ? () {
                              setState(() {
                                _startLocation = null;
                                _startName = null;
                                _fromController.clear();
                                _routeOptions.clear();
                              });
                            }
                          : null,
                    ),

                    // Inline predictions for start
                    if (_predictions.isNotEmpty &&
                        !_predictionsCollapsed &&
                        _autocompleteTarget == _AutocompleteTarget.from)
                      _buildInlinePredictions(primaryColor),

                    _buildDottedConnector(),

                    // Stops (drag-and-drop reorderable)
                    if (_stops.isNotEmpty) ...[
                      Theme(
                        data: Theme.of(context).copyWith(
                          canvasColor: Colors.transparent,
                        ),
                        child: ReorderableListView.builder(
                          shrinkWrap: true,
                          physics:
                              const NeverScrollableScrollPhysics(),
                          buildDefaultDragHandles: false,
                          itemCount: _stops.length,
                          onReorder: _reorderStops,
                          proxyDecorator:
                              (child, index, animation) =>
                                  Material(
                            color: AppTheme.darkSurface
                                .withValues(alpha: 0.95),
                            borderRadius:
                                BorderRadius.circular(12),
                            elevation: 8,
                            shadowColor: Colors.black54,
                            child: child,
                          ),
                          itemBuilder: (ctx, i) {
                            return Padding(
                              key: ValueKey('stop_$i'),
                              padding:
                                  const EdgeInsets.symmetric(
                                      vertical: 2),
                              child: _buildStopDockRow(
                                  i, primaryColor),
                            );
                          },
                        ),
                      ),

                      // Inline predictions for stops
                      if (_predictions.isNotEmpty &&
                          !_predictionsCollapsed &&
                          _autocompleteTarget == _AutocompleteTarget.stop)
                        _buildInlinePredictions(primaryColor),

                      _buildDottedConnector(),
                    ],

                    // Add stop button
                    _buildAddStopButton(primaryColor),

                    _buildDottedConnector(),

                    // End location
                    _buildDockLocationRow(
                      color: AppTheme.errorRed,
                      label: 'end',
                      controller: _toController,
                      isSet: _endLocation != null,
                      onChanged: (v) =>
                          _onFieldChanged(v, _AutocompleteTarget.to),
                      onMapPick: () {
                        setState(() {
                          _pickingMode = _PickingMode.end;
                          _dockExpanded = false;
                        });
                      },
                      onCurrentLocation: () =>
                          _useCurrentLocationFor('end'),
                      onClear: _endLocation != null
                          ? () {
                              setState(() {
                                _endLocation = null;
                                _endName = null;
                                _toController.clear();
                                _routeOptions.clear();
                              });
                            }
                          : null,
                    ),

                    // Inline predictions for end
                    if (_predictions.isNotEmpty &&
                        !_predictionsCollapsed &&
                        _autocompleteTarget == _AutocompleteTarget.to)
                      _buildInlinePredictions(primaryColor),
                  ],
                ),
              ),
            ),

            // ── Route info footer ──
            if (selected != null) ...[
              Divider(
                  color: Colors.white.withValues(alpha: 0.08), height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.straighten,
                            color: Colors.white38, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          selected.distanceText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Icon(Icons.schedule,
                            color: Colors.white38, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          selected.durationText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: _fetchDirections,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: primaryColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.refresh,
                                color: primaryColor, size: 16),
                          ),
                        ),
                      ],
                    ),
                    // Route selection chips (when multiple routes)
                    if (_routeOptions.length > 1) ...[
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 36,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _routeOptions.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 8),
                          itemBuilder: (ctx, i) {
                            final opt = _routeOptions[i];
                            final isSel =
                                i == _selectedRouteIndex;
                            return GestureDetector(
                              onTap: () => setState(() =>
                                  _selectedRouteIndex = i),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4),
                                decoration: BoxDecoration(
                                  color: isSel
                                      ? primaryColor.withValues(
                                          alpha: 0.2)
                                      : AppTheme.darkCard,
                                  borderRadius:
                                      BorderRadius.circular(
                                          10),
                                  border: Border.all(
                                    color: isSel
                                        ? primaryColor
                                        : Colors.white
                                            .withValues(
                                                alpha: 0.08),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize:
                                      MainAxisSize.min,
                                  children: [
                                    if (isSel) ...[
                                      Icon(
                                          Icons.check_circle,
                                          color: primaryColor,
                                          size: 12),
                                      const SizedBox(
                                          width: 4),
                                    ],
                                    Text(
                                      '${opt.distanceText} · ${opt.durationText}',
                                      style: TextStyle(
                                        color: isSel
                                            ? Colors.white
                                            : Colors.white54,
                                        fontSize: 11,
                                        fontWeight:
                                            FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════
  //  DOCK LOCATION ROW — Shared for Start / End
  // ═════════════════════════════════════════════════════════════

  Widget _buildDockLocationRow({
    required Color color,
    required String label,
    required TextEditingController controller,
    required bool isSet,
    required ValueChanged<String> onChanged,
    required VoidCallback onMapPick,
    required VoidCallback onCurrentLocation,
    VoidCallback? onClear,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Color dot
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: isSet ? color : color.withValues(alpha: 0.3),
            shape: BoxShape.circle,
            border: Border.all(
              color: color.withValues(alpha: 0.5),
              width: 1.5,
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Text field
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Search $label...',
              hintStyle:
                  const TextStyle(color: Colors.white30, fontSize: 13),
              filled: true,
              fillColor: AppTheme.darkCard.withValues(alpha: 0.6),
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              isDense: true,
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _rowIconButton(
                    icon: Icons.add_location_alt,
                    color: color,
                    size: 16,
                    onTap: onMapPick,
                    tooltip: 'Choose on map',
                  ),
                  _rowIconButton(
                    icon: Icons.my_location,
                    color: Colors.white38,
                    size: 16,
                    onTap: onCurrentLocation,
                    tooltip: 'Use current location',
                  ),
                  if (onClear != null)
                    _rowIconButton(
                      icon: Icons.close,
                      color: Colors.white24,
                      size: 16,
                      onTap: onClear,
                      tooltip: 'Clear',
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _rowIconButton({
    required IconData icon,
    required Color color,
    required double size,
    required VoidCallback onTap,
    String? tooltip,
  }) {
    return IconButton(
      icon: Icon(icon, color: color, size: size),
      onPressed: onTap,
      tooltip: tooltip,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
    );
  }

  // ═════════════════════════════════════════════════════════════
  //  STOP ROWS — Draggable stops in expanded dock
  // ═════════════════════════════════════════════════════════════

  Widget _buildStopDockRow(int index, Color primaryColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Orange dot
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: _stops[index] != null
                ? AppTheme.warningOrange
                : AppTheme.warningOrange.withValues(alpha: 0.3),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppTheme.warningOrange.withValues(alpha: 0.5),
              width: 1.5,
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Text field
        Expanded(
          child: TextField(
            controller: _stopControllers[index],
            onChanged: (v) {
              _stopNames[index] = v;
              _onFieldChanged(v, _AutocompleteTarget.stop,
                  stopIndex: index);
            },
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Stop ${index + 1}',
              hintStyle:
                  const TextStyle(color: Colors.white30, fontSize: 13),
              filled: true,
              fillColor: AppTheme.darkCard.withValues(alpha: 0.6),
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              isDense: true,
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag handle for reordering
                  ReorderableDragStartListener(
                    index: index,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 6),
                      child: Icon(Icons.drag_handle,
                          color: Colors.white38, size: 18),
                    ),
                  ),
                  // Map pick
                  _rowIconButton(
                    icon: Icons.add_location_alt,
                    color: AppTheme.warningOrange,
                    size: 16,
                    onTap: () {
                      setState(() {
                        _pickingMode = _PickingMode.stop;
                        _pickingStopIndex = index;
                        _dockExpanded = false;
                      });
                    },
                    tooltip: 'Choose on map',
                  ),
                  // Delete
                  _rowIconButton(
                    icon: Icons.close,
                    color: AppTheme.errorRed.withValues(alpha: 0.7),
                    size: 16,
                    onTap: () => _removeStop(index),
                    tooltip: 'Remove stop',
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ═════════════════════════════════════════════════════════════
  //  ADD STOP BUTTON
  // ═════════════════════════════════════════════════════════════

  Widget _buildAddStopButton(Color primaryColor) {
    return GestureDetector(
      onTap: _showPlaceSelectionSheet,
      child: Row(
        children: [
          const SizedBox(width: 1),
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                  color: AppTheme.warningOrange, width: 1.5),
            ),
            child: const Icon(Icons.add,
                color: AppTheme.warningOrange, size: 7),
          ),
          const SizedBox(width: 13),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.warningOrange.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color:
                      AppTheme.warningOrange.withValues(alpha: 0.25)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add,
                    color: AppTheme.warningOrange, size: 16),
                const SizedBox(width: 6),
                const Text(
                  'Add Stop',
                  style: TextStyle(
                    color: AppTheme.warningOrange,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════
  //  PLACE SELECTION SHEET — Search, Choose on Map, Current Loc
  // ═════════════════════════════════════════════════════════════

  void _showPlaceSelectionSheet() {
    final searchCtrl = TextEditingController();
    List<_PlacePrediction> sheetPredictions = [];
    final primaryColor = Theme.of(context).colorScheme.primary;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.darkSurface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.55,
              maxChildSize: 0.85,
              minChildSize: 0.35,
              expand: false,
              builder: (ctx, scrollCtrl) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Handle
                      Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Add a Stop',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Search for a place or choose on the map',
                        style: TextStyle(
                            color: Colors.white54, fontSize: 13),
                      ),
                      const SizedBox(height: 16),

                      // Search bar
                      TextField(
                        controller: searchCtrl,
                        autofocus: true,
                        style: const TextStyle(color: Colors.white),
                        onChanged: (v) async {
                          if (v.length < 3) {
                            setSheetState(
                                () => sheetPredictions = []);
                            return;
                          }
                          final results = await _fetchPlaces(v);
                          if (ctx.mounted) {
                            setSheetState(
                                () => sheetPredictions = results);
                          }
                        },
                        decoration: InputDecoration(
                          hintText: 'Search places...',
                          hintStyle: const TextStyle(
                              color: Colors.white38),
                          filled: true,
                          fillColor: AppTheme.darkCard,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          prefixIcon: Icon(Icons.search,
                              color: primaryColor),
                          contentPadding:
                              const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Choose on map
                      _sheetActionTile(
                        icon: Icons.add_location_alt,
                        label: 'Choose on Map',
                        color: primaryColor,
                        onTap: () {
                          Navigator.pop(ctx);
                          _addEmptyStop();
                          setState(() {
                            _pickingMode = _PickingMode.stop;
                            _pickingStopIndex =
                                _stops.length - 1;
                            _dockExpanded = false;
                          });
                        },
                      ),
                      const SizedBox(height: 6),

                      // Use current location
                      _sheetActionTile(
                        icon: Icons.my_location,
                        label: 'Use Current Location',
                        color: AppTheme.successGreen,
                        onTap: () {
                          Navigator.pop(ctx);
                          _addStopAtCurrentLocation();
                        },
                      ),
                      const SizedBox(height: 8),

                      if (sheetPredictions.isNotEmpty)
                        Divider(
                            color: Colors.white
                                .withValues(alpha: 0.08)),

                      // Search results
                      Expanded(
                        child: ListView.builder(
                          controller: scrollCtrl,
                          itemCount: sheetPredictions.length,
                          itemBuilder: (ctx, i) {
                            final p = sheetPredictions[i];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Container(
                                padding:
                                    const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: primaryColor
                                      .withValues(alpha: 0.1),
                                  borderRadius:
                                      BorderRadius.circular(10),
                                ),
                                child: Icon(Icons.location_on,
                                    color: primaryColor,
                                    size: 20),
                              ),
                              title: Text(
                                p.mainText,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight:
                                        FontWeight.w500),
                                maxLines: 1,
                                overflow:
                                    TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                p.description,
                                style: const TextStyle(
                                    color: Colors.white38,
                                    fontSize: 11),
                                maxLines: 1,
                                overflow:
                                    TextOverflow.ellipsis,
                              ),
                              onTap: () async {
                                Navigator.pop(ctx);
                                final latLng =
                                    await _getPlaceLatLng(
                                        p.placeId);
                                if (latLng != null &&
                                    mounted) {
                                  _addEmptyStop();
                                  final idx =
                                      _stops.length - 1;
                                  setState(() {
                                    _stops[idx] = latLng;
                                    _stopNames[idx] =
                                        p.mainText;
                                    _stopControllers[idx]
                                            .text =
                                        p.mainText;
                                    _sortStopsAlphabetically();
                                  });
                                  _animateToLatLng(latLng);
                                  _fetchDirections();
                                }
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _sheetActionTile({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: color.withValues(alpha: 0.15)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Icon(Icons.arrow_forward_ios,
                color: color.withValues(alpha: 0.5), size: 14),
          ],
        ),
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════
  //  LOCATION HELPERS
  // ═════════════════════════════════════════════════════════════

  Future<void> _addStopAtCurrentLocation() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high),
      );
      final latLng = LatLng(pos.latitude, pos.longitude);
      setState(() => _isReverseGeocoding = true);
      final name = await _reverseGeocode(latLng);
      if (!mounted) return;
      _addEmptyStop();
      final idx = _stops.length - 1;
      setState(() {
        _stops[idx] = latLng;
        _stopNames[idx] = name;
        _stopControllers[idx].text = name;
        _isReverseGeocoding = false;
        _sortStopsAlphabetically();
      });
      _animateToLatLng(latLng);
      _fetchDirections();
    } catch (_) {
      if (mounted) setState(() => _isReverseGeocoding = false);
    }
  }

  Future<void> _useCurrentLocationFor(String target) async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high),
      );
      final latLng = LatLng(pos.latitude, pos.longitude);
      setState(() => _isReverseGeocoding = true);
      final name = await _reverseGeocode(latLng);
      if (!mounted) return;
      if (target == 'start') {
        setState(() {
          _startLocation = latLng;
          _startName = name;
          _fromController.text = name;
          _isReverseGeocoding = false;
        });
      } else {
        setState(() {
          _endLocation = latLng;
          _endName = name;
          _toController.text = name;
          _isReverseGeocoding = false;
        });
      }
      _animateToLatLng(latLng);
      _fetchDirections();
    } catch (_) {
      if (mounted) setState(() => _isReverseGeocoding = false);
    }
  }

  // ── Dotted Connector ──────────────────────────────────────────

  Widget _buildDottedConnector() {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Column(
        children: List.generate(
          2,
          (_) => Container(
            width: 2,
            height: 2,
            margin: const EdgeInsets.only(bottom: 2),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ),
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════
  //  INLINE PREDICTIONS — inside the dock (keyboard-safe)
  // ═════════════════════════════════════════════════════════════

  Widget _buildInlinePredictions(Color primaryColor) {
    return Container(
      margin: const EdgeInsets.only(left: 24, top: 4, bottom: 4),
      constraints: const BoxConstraints(maxHeight: 180),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryColor.withValues(alpha: 0.15)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header with dismiss
          GestureDetector(
            onTap: () => setState(() => _predictionsCollapsed = true),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.08),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Row(
                children: [
                  Icon(Icons.search, color: primaryColor, size: 14),
                  const SizedBox(width: 6),
                  Text(
                    '${_predictions.length} suggestions',
                    style: TextStyle(color: primaryColor, fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  Icon(Icons.close, color: primaryColor, size: 14),
                ],
              ),
            ),
          ),
          // Results
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemCount: _predictions.length,
              itemBuilder: (ctx, i) {
                final p = _predictions[i];
                return InkWell(
                  onTap: () => _onPredictionSelected(p),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      children: [
                        Icon(Icons.location_on, color: Colors.white38, size: 16),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.mainText,
                                style: const TextStyle(color: Colors.white, fontSize: 13),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                p.description,
                                style: const TextStyle(color: Colors.white38, fontSize: 10),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════
  //  PREDICTIONS LIST
  // ═════════════════════════════════════════════════════════════

  Widget _buildPredictionsList(Color primaryColor) {
    return Positioned(
      top: _dockExpanded ? null : MediaQuery.of(context).padding.top + 80,
      bottom: _dockExpanded ? 16 : null,
      left: 16,
      right: 16,
      child: Material(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(14),
        elevation: 8,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Collapse header
            GestureDetector(
              onTap: () =>
                  setState(() => _predictionsCollapsed = true),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(14)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search,
                        color: primaryColor, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      '${_predictions.length} suggestions',
                      style: TextStyle(
                        color: primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.keyboard_arrow_up,
                        color: primaryColor, size: 20),
                  ],
                ),
              ),
            ),
            // Scrollable list
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 200),
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: _predictions.length,
                itemBuilder: (ctx, i) {
                  final p = _predictions[i];
                  return ListTile(
                    dense: true,
                    leading: const Icon(Icons.location_on,
                        color: Colors.white38, size: 18),
                    title: Text(
                      p.mainText,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      p.description,
                      style: const TextStyle(
                          color: Colors.white38, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => _onPredictionSelected(p),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════
  //  BOTTOM PANEL — Route options
  // ═════════════════════════════════════════════════════════════

  Widget _buildBottomPanel(Color primaryColor) {
    final hasRoutes = _routeOptions.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.darkSurface.withValues(alpha: 0.96),
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasRoutes)
                GestureDetector(
                  onTap: () => setState(
                      () => _routeListExpanded = !_routeListExpanded),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color:
                              primaryColor.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.directions,
                            color: primaryColor, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          '${_routeOptions.length} route${_routeOptions.length > 1 ? 's' : ''} found',
                          style: TextStyle(
                            color: primaryColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (_routeOptions.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 6),
                            child: Text('·',
                                style: TextStyle(
                                    color: Colors.white38)),
                          ),
                          Text(
                            _routeOptions[_selectedRouteIndex]
                                .distanceText,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _routeOptions[_selectedRouteIndex]
                                .durationText,
                            style: const TextStyle(
                              color: Colors.white38,
                              fontSize: 12,
                            ),
                          ),
                        ],
                        const Spacer(),
                        Icon(
                          _routeListExpanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: primaryColor,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),

              // Expanded route options (compact vertical list)
              if (hasRoutes &&
                  _routeListExpanded &&
                  _routeOptions.length > 1) ...[
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 180),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _routeOptions.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 6),
                    itemBuilder: (ctx, i) {
                      final opt = _routeOptions[i];
                      final isSelected =
                          i == _selectedRouteIndex;
                      return GestureDetector(
                        onTap: () => setState(
                            () => _selectedRouteIndex = i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? primaryColor
                                    .withValues(alpha: 0.15)
                                : AppTheme.darkCard,
                            borderRadius:
                                BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? primaryColor
                                  : Colors.transparent,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isSelected
                                    ? Icons
                                        .radio_button_checked
                                    : Icons.radio_button_off,
                                color: isSelected
                                    ? primaryColor
                                    : Colors.white24,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  opt.summary,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.white54,
                                    fontSize: 13,
                                    fontWeight:
                                        FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow:
                                      TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${opt.distanceText} · ${opt.durationText}',
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white70
                                      : Colors.white38,
                                  fontSize: 12,
                                  fontWeight:
                                      FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],

              // Single route details
              if (hasRoutes &&
                  _routeListExpanded &&
                  _routeOptions.length == 1) ...[
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.straighten,
                        color: Colors.white54, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      _routeOptions[0].distanceText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 8),
                      child: Text('·',
                          style:
                              TextStyle(color: Colors.white38)),
                    ),
                    Icon(Icons.schedule,
                        color: Colors.white54, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      _routeOptions[0].durationText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: _fetchDirections,
                      child: Icon(Icons.refresh,
                          color: primaryColor, size: 18),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}


// ── Data Classes ──────────────────────────────────────────────────

enum _PickingMode {
  none,
  start,
  stop,
  end;

  String get label => switch (this) {
        _PickingMode.start => 'START location',
        _PickingMode.stop => 'a STOP location',
        _PickingMode.end => 'END location',
        _PickingMode.none => '',
      };
}

class _PlacePrediction {
  final String placeId;
  final String description;
  final String mainText;
  const _PlacePrediction({
    required this.placeId,
    required this.description,
    required this.mainText,
  });
}

class _RouteOption {
  final String encodedPolyline;
  final List<LatLng> points;
  final int distanceMeters;
  final int durationSeconds;
  final String distanceText;
  final String durationText;
  final String summary;
  const _RouteOption({
    required this.encodedPolyline,
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.distanceText,
    required this.durationText,
    required this.summary,
  });
}

enum _AutocompleteTarget { none, from, to, stop }
