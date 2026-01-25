import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';
import '../utils/helpers.dart';

class LocationPicker extends StatefulWidget {
  final double? initialLatitude;
  final double? initialLongitude;

  const LocationPicker({
    super.key,
    this.initialLatitude,
    this.initialLongitude,
  });

  @override
  State<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  late final MapController _mapController;
  late double _latitude;
  late double _longitude;
  String _address = '';
  bool _isGettingLocation = false;
  bool _isLoadingAddress = false;
  bool _isMapReady = false;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _latitude = widget.initialLatitude ?? AppConstants.defaultLatitude;
    _longitude = widget.initialLongitude ?? AppConstants.defaultLongitude;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateAddress();
      if (widget.initialLatitude == null && mounted) {
        _getCurrentLocation();
      }
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    if (!mounted) return;

    setState(() => _isGettingLocation = true);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        Helpers.showWarningSnackbar('خدمة الموقع غير مفعلة');
        if (mounted) setState(() => _isGettingLocation = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          Helpers.showWarningSnackbar('تم رفض إذن الموقع');
          if (mounted) setState(() => _isGettingLocation = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        Helpers.showWarningSnackbar('إذن الموقع مرفوض بشكل دائم');
        if (mounted) setState(() => _isGettingLocation = false);
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      if (!mounted) return;

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _isGettingLocation = false;
      });

      if (_isMapReady) {
        _mapController.move(LatLng(_latitude, _longitude), 16);
      }

      _updateAddress();
    } catch (e) {
      if (mounted) {
        setState(() => _isGettingLocation = false);
        Helpers.showErrorSnackbar('فشل في الحصول على الموقع');
      }
    }
  }

  // ══════════════════════════════════════════════════════════════
  // REVERSE GEOCODING - تحويل الإحداثيات لعنوان
  // ══════════════════════════════════════════════════════════════

  Future<void> _updateAddress() async {
    if (!mounted) return;

    setState(() => _isLoadingAddress = true);

    try {
      final response = await http.get(
        Uri.parse(
            'https://nominatim.openstreetmap.org/reverse?'
                'format=json&lat=$_latitude&lon=$_longitude&accept-language=ar&zoom=18&addressdetails=1'
        ),
        headers: {
          'User-Agent': 'CitizenComplaintsApp/1.0',
        },
      ).timeout(const Duration(seconds: 5));

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final address = data['address'] as Map<String, dynamic>?;

        if (address != null) {
          String shortAddress = _buildShortAddress(address);
          setState(() {
            _address = shortAddress;
            _isLoadingAddress = false;
          });
        } else {
          _setCoordinatesAsAddress();
        }
      } else {
        _setCoordinatesAsAddress();
      }
    } catch (e) {
      if (mounted) {
        _setCoordinatesAsAddress();
      }
    }
  }

  void _setCoordinatesAsAddress() {
    if (!mounted) return;
    setState(() {
      _address = '${_latitude.toStringAsFixed(5)}, ${_longitude.toStringAsFixed(5)}';
      _isLoadingAddress = false;
    });
  }

  String _buildShortAddress(Map<String, dynamic> address) {
    List<String> parts = [];

    // المبنى أو المعلم
    String? building = address['building'] ??
        address['amenity'] ??
        address['shop'] ??
        address['office'];
    if (building != null) {
      parts.add(building);
    }

    // الشارع
    String? road = address['road'] ??
        address['street'] ??
        address['pedestrian'];
    if (road != null) {
      parts.add(road);
    }

    // الحي
    String? neighbourhood = address['neighbourhood'] ??
        address['suburb'] ??
        address['quarter'] ??
        address['residential'];
    if (neighbourhood != null && !parts.contains(neighbourhood)) {
      parts.add(neighbourhood);
    }

    // المدينة أو القرية
    String? city = address['city'] ??
        address['town'] ??
        address['village'] ??
        address['municipality'] ??
        address['city_district'];
    if (city != null && !parts.contains(city)) {
      parts.add(city);
    }

    // المحافظة (اختياري - إذا كان العنوان قصير)
    if (parts.length < 2) {
      String? state = address['state'] ??
          address['province'] ??
          address['governorate'];
      if (state != null && !parts.contains(state)) {
        parts.add(state);
      }
    }

    // البلد (فقط إذا لم يوجد شيء آخر)
    if (parts.isEmpty) {
      String? country = address['country'];
      if (country != null) {
        parts.add(country);
      }
    }

    return parts.isNotEmpty ? parts.join('، ') : 'موقع غير محدد';
  }

  // Debounce لتقليل طلبات API أثناء تحريك الخريطة
  void _onMapMoveEnd() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 600), () {
      _updateAddress();
    });
  }

  void _confirmLocation() {
    HapticFeedback.mediumImpact();
    Get.back(result: {
      'lat': _latitude,
      'lng': _longitude,
      'address': _address,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: Stack(
        children: [
          // Map
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: LatLng(_latitude, _longitude),
              initialZoom: 15,
              minZoom: 3,
              maxZoom: 18,
              onPositionChanged: (camera, hasGesture) {
                if (!mounted) return;
                setState(() {
                  _latitude = camera.center!.latitude;
                  _longitude = camera.center!.longitude;
                });
              },
              onMapEvent: (event) {
                if (event is MapEventMoveEnd) {
                  _onMapMoveEnd();
                }
              },
              onMapReady: () {
                if (mounted) setState(() => _isMapReady = true);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://mt{s}.google.com/vt/lyrs=m&x={x}&y={y}&z={z}',
                subdomains: const ['0', '1', '2', '3'],
                userAgentPackageName: 'com.citizen.complaints.app',
                maxZoom: 20,
              ),
            ],
          ),

          // Center Marker
          Center(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 50),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE74C3C),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE74C3C).withOpacity(0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.location_on_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  Container(
                    width: 3,
                    height: 20,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE74C3C),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE74C3C).withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 10,
                left: 16,
                right: 16,
                bottom: 16,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white,
                    Colors.white.withOpacity(0),
                  ],
                ),
              ),
              child: Row(
                children: [
                  // Back Button
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Get.back();
                    },
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: Color(0xFF2D3436),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Title
                  const Expanded(
                    child: Text(
                      'اختر الموقع',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2D3436),
                      ),
                    ),
                  ),

                  // My Location Button
                  GestureDetector(
                    onTap: _isGettingLocation ? null : () {
                      HapticFeedback.lightImpact();
                      _getCurrentLocation();
                    },
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: _isGettingLocation
                          ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF2D3436),
                        ),
                      )
                          : const Icon(
                        Icons.my_location_rounded,
                        size: 22,
                        color: Color(0xFF3498DB),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Zoom Controls
          Positioned(
            right: 16,
            bottom: 240,
            child: Column(
              children: [
                _ZoomButton(
                  icon: Icons.add_rounded,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    final zoom = _mapController.camera.zoom;
                    if (zoom < 18) {
                      _mapController.move(_mapController.camera.center, zoom + 1);
                    }
                  },
                ),
                const SizedBox(height: 8),
                _ZoomButton(
                  icon: Icons.remove_rounded,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    final zoom = _mapController.camera.zoom;
                    if (zoom > 3) {
                      _mapController.move(_mapController.camera.center, zoom - 1);
                    }
                  },
                ),
              ],
            ),
          ),

          // Bottom Card
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Handle
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Location Info
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAFAFA),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2D3436).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: _isLoadingAddress
                                  ? const Padding(
                                padding: EdgeInsets.all(12),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF2D3436),
                                ),
                              )
                                  : const Icon(
                                Icons.location_on_rounded,
                                color: Color(0xFF2D3436),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'الموقع المحدد',
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 12,
                                      color: Colors.grey[500],
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  _isLoadingAddress
                                      ? Text(
                                    'جاري تحديد العنوان...',
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 14,
                                      color: Colors.grey[400],
                                    ),
                                  )
                                      : Text(
                                    _address.isNotEmpty ? _address : 'موقع غير محدد',
                                    style: const TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF2D3436),
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Coordinates (مصغّر)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAFAFA),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.grey[200]!,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.explore_outlined,
                              size: 16,
                              color: Colors.grey[500],
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${_latitude.toStringAsFixed(5)}, ${_longitude.toStringAsFixed(5)}',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Confirm Button
                      GestureDetector(
                        onTap: _isLoadingAddress ? null : _confirmLocation,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            color: _isLoadingAddress
                                ? const Color(0xFF2D3436).withOpacity(0.5)
                                : const Color(0xFF2D3436),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: _isLoadingAddress ? [] : [
                              BoxShadow(
                                color: const Color(0xFF2D3436).withOpacity(0.3),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                              SizedBox(width: 10),
                              Text(
                                'تأكيد الموقع',
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ZoomButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ZoomButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: const Color(0xFF2D3436),
          size: 22,
        ),
      ),
    );
  }
}