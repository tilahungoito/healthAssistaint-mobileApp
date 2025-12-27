import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/facilities_service.dart';
import '../../models/facility.dart';
import '../../config/app_config.dart';

class FacilitiesScreen extends StatefulWidget {
  final FacilitiesService facilitiesService;

  const FacilitiesScreen({super.key, required this.facilitiesService});

  @override
  State<FacilitiesScreen> createState() => _FacilitiesScreenState();
}

class _FacilitiesScreenState extends State<FacilitiesScreen> {
  List<Facility> _facilities = [];
  bool _isLoading = false;
  String? _error;
  LatLng? _userLocation;
  final MapController _mapController = MapController();
  Facility? _selectedFacility;

  @override
  void initState() {
    super.initState();
    _loadLocationAndFacilities();
  }

  Future<void> _loadLocationAndFacilities() async {
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
      _error = null;
      _selectedFacility = null;
    });

    try {
      final position = await widget.facilitiesService.getCurrentLocation();
      if (!mounted) return;
      
      _userLocation = LatLng(position.latitude, position.longitude);

      final facilities = await widget.facilitiesService.searchNearbyFacilities(
        lat: position.latitude,
        lon: position.longitude,
        radiusKm: AppConfig.defaultSearchRadius,
      );

      if (!mounted) return;

      setState(() {
        _facilities = facilities;
        _isLoading = false;
      });

      if (_userLocation != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _mapController.move(_userLocation!, 13.0);
          }
        });
      }
    } catch (e) {
      if (!mounted) return;
      String errorMessage = e.toString().replaceAll('Exception: ', '');
      
      // Make error messages more user-friendly
      if (errorMessage.contains('Unable to connect') || 
          errorMessage.contains('Connection') ||
          errorMessage.contains('timeout')) {
        errorMessage = 'Unable to connect to facilities database.\nPlease check your internet connection and try again.';
      } else if (errorMessage.contains('Location')) {
        // Keep location error messages as is
      } else {
        errorMessage = 'Failed to load facilities. Please try again.';
      }
      
      setState(() {
        _error = errorMessage;
        _isLoading = false;
        _userLocation = LatLng(
          AppConfig.defaultLatitude,
          AppConfig.defaultLongitude,
        );
      });
    }
  }

  Future<void> _openMaps(Facility facility) async {
    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${facility.lat},${facility.lon}',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4CAF50)),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Finding nearby health facilities...',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.location_off,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Location Error',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[800],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: _loadLocationAndFacilities,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4CAF50),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Stack(
                  children: [
                    // Map
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: _userLocation ??
                            LatLng(
                              AppConfig.defaultLatitude,
                              AppConfig.defaultLongitude,
                            ),
                        initialZoom: 13.0,
                        onTap: (tapPosition, point) {
                          setState(() {
                            _selectedFacility = null;
                          });
                        },
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.realdoc.app',
                        ),
                        if (_userLocation != null)
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: _userLocation!,
                                width: 50,
                                height: 50,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.blue,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 3,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.person,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        MarkerLayer(
                          markers: _facilities.map((facility) {
                            final isSelected = _selectedFacility?.id == facility.id;
                            return Marker(
                              point: LatLng(facility.lat, facility.lon),
                              width: isSelected ? 50 : 40,
                              height: isSelected ? 50 : 40,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedFacility = facility;
                                  });
                                  _mapController.move(
                                    LatLng(facility.lat, facility.lon),
                                    15.0,
                                  );
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: _getFacilityColor(facility.type),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: isSelected ? 3 : 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.3),
                                        blurRadius: isSelected ? 12 : 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    _getFacilityIcon(facility.type),
                                    color: Colors.white,
                                    size: isSelected ? 24 : 20,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    // Facilities list at bottom
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 220,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, -2),
                            ),
                          ],
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(20),
                            topRight: Radius.circular(20),
                          ),
                        ),
                        child: Column(
                          children: [
                            // Handle bar
                            Container(
                              margin: const EdgeInsets.only(top: 8),
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            // Header
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Nearby Facilities (${_facilities.length})',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2C2C2C),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.refresh),
                                    onPressed: _loadLocationAndFacilities,
                                    color: const Color(0xFF4CAF50),
                                  ),
                                ],
                              ),
                            ),
                            // Facilities list
                            Expanded(
                              child: _facilities.isEmpty
                                  ? Center(
                                      child: Text(
                                        'No facilities found nearby',
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 14,
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                      scrollDirection: Axis.horizontal,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                      itemCount: _facilities.length,
                                      itemBuilder: (context, index) {
                                        final facility = _facilities[index];
                                        final isSelected =
                                            _selectedFacility?.id == facility.id;
                                        return GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              _selectedFacility = facility;
                                            });
                                            _mapController.move(
                                              LatLng(facility.lat, facility.lon),
                                              15.0,
                                            );
                                          },
                                          child: Container(
                                            width: 280,
                                            margin: const EdgeInsets.only(right: 12),
                                            decoration: BoxDecoration(
                                              color: isSelected
                                                  ? const Color(0xFF4CAF50)
                                                      .withOpacity(0.1)
                                                  : Colors.grey[50],
                                              borderRadius: BorderRadius.circular(16),
                                              border: Border.all(
                                                color: isSelected
                                                    ? const Color(0xFF4CAF50)
                                                    : Colors.grey[200]!,
                                                width: isSelected ? 2 : 1,
                                              ),
                                            ),
                                            child: Padding(
                                              padding: const EdgeInsets.all(16.0),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Container(
                                                        padding:
                                                            const EdgeInsets.all(8),
                                                        decoration: BoxDecoration(
                                                          color: _getFacilityColor(
                                                                  facility.type)
                                                              .withOpacity(0.2),
                                                          borderRadius:
                                                              BorderRadius.circular(8),
                                                        ),
                                                        child: Icon(
                                                          _getFacilityIcon(
                                                              facility.type),
                                                          color: _getFacilityColor(
                                                              facility.type),
                                                          size: 24,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 12),
                                                      Expanded(
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment.start,
                                                          children: [
                                                            Text(
                                                              facility.name,
                                                              style: const TextStyle(
                                                                fontWeight:
                                                                    FontWeight.bold,
                                                                fontSize: 16,
                                                                color:
                                                                    Color(0xFF2C2C2C),
                                                              ),
                                                              maxLines: 1,
                                                              overflow: TextOverflow
                                                                  .ellipsis,
                                                            ),
                                                            if (facility.type != null)
                                                              Text(
                                                                _formatType(
                                                                    facility.type!),
                                                                style: TextStyle(
                                                                  color:
                                                                      Colors.grey[600],
                                                                  fontSize: 12,
                                                                ),
                                                              ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  if (facility.address != null) ...[
                                                    const SizedBox(height: 8),
                                                    Row(
                                                      children: [
                                                        Icon(
                                                          Icons.location_on,
                                                          size: 14,
                                                          color: Colors.grey[600],
                                                        ),
                                                        const SizedBox(width: 4),
                                                        Expanded(
                                                          child: Text(
                                                            facility.address!,
                                                            style: TextStyle(
                                                              color: Colors.grey[600],
                                                              fontSize: 12,
                                                            ),
                                                            maxLines: 1,
                                                            overflow: TextOverflow
                                                                .ellipsis,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                  const Spacer(),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      if (facility.distanceKm != null)
                                                        Container(
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 8,
                                                                vertical: 4,
                                                              ),
                                                          decoration: BoxDecoration(
                                                            color: const Color(
                                                                    0xFF4CAF50)
                                                                .withOpacity(0.1),
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                    8),
                                                          ),
                                                          child: Text(
                                                            '${facility.distanceKm!.toStringAsFixed(1)} km',
                                                            style: const TextStyle(
                                                              fontWeight:
                                                                  FontWeight.bold,
                                                              color: Color(0xFF4CAF50),
                                                              fontSize: 12,
                                                            ),
                                                          ),
                                                        ),
                                                      IconButton(
                                                        icon: const Icon(
                                                          Icons.directions,
                                                          size: 20,
                                                        ),
                                                        onPressed: () =>
                                                            _openMaps(facility),
                                                        color: const Color(0xFF4CAF50),
                                                        padding: EdgeInsets.zero,
                                                        constraints:
                                                            const BoxConstraints(),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  Color _getFacilityColor(String? type) {
    switch (type) {
      case 'hospital':
        return Colors.red;
      case 'clinic':
        return Colors.blue;
      case 'pharmacy':
        return Colors.green;
      case 'doctors':
        return Colors.orange;
      case 'dentist':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  String _formatType(String type) {
    return type[0].toUpperCase() + type.substring(1);
  }

  IconData _getFacilityIcon(String? type) {
    switch (type) {
      case 'hospital':
        return Icons.local_hospital;
      case 'clinic':
        return Icons.medical_services;
      case 'pharmacy':
        return Icons.local_pharmacy;
      case 'doctors':
        return Icons.medical_information;
      case 'dentist':
        return Icons.healing;
      default:
        return Icons.place;
    }
  }
}

