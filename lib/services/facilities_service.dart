import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dio/io.dart';
import '../models/facility.dart';

class FacilitiesService {
  final Dio _dio = Dio();

  FacilitiesService() {
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);
  }

  Future<Position> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled. Please enable location services in your device settings.');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied. Please enable location permissions in app settings.');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception(
            'Location permissions are permanently denied. Please enable location permissions in your device settings.');
      }

      // Try to get current position with timeout
      try {
        return await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 10),
        );
      } catch (e) {
        // If getting current position fails, try with lower accuracy
        return await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 10),
        );
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Failed to get location: $e');
    }
  }

  Future<List<Facility>> searchNearbyFacilities({
    required double lat,
    required double lon,
    double radiusKm = 5.0,
  }) async {
    try {
      final radiusMeters = (radiusKm * 1000).toInt();
      
      // Use Overpass API to search for health facilities
      final query = '''
[out:json][timeout:25];
(
  node["amenity"~"hospital|clinic|doctors|pharmacy|dentist"](around:$radiusMeters,$lat,$lon);
  way["amenity"~"hospital|clinic|doctors|pharmacy|dentist"](around:$radiusMeters,$lat,$lon);
  relation["amenity"~"hospital|clinic|doctors|pharmacy|dentist"](around:$radiusMeters,$lat,$lon);
);
out center;
''';

      // Try multiple Overpass API endpoints for reliability
      // Removed overpass.openstreetmap.ru due to DNS issues
      final endpoints = [
        'https://overpass-api.de/api/interpreter',
        'https://overpass.kumi.systems/api/interpreter',
        'https://overpass.openstreetmap.fr/api/interpreter',
      ];

      DioException? lastError;
      String? lastErrorMessage;
      for (final endpoint in endpoints) {
        try {
          print('[FacilitiesService] Trying endpoint: $endpoint');
          // Create a temporary Dio instance with shorter timeouts for this request
          final tempDio = Dio(BaseOptions(
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 30),
            followRedirects: true,
            validateStatus: (status) => status != null && status < 500,
          ));

          // Some older Android devices have root CA issues; allow certificates for Overpass hosts.
          // This is scoped only to the Overpass calls below.
          final ioAdapter = IOHttpClientAdapter();
          ioAdapter.onHttpClientCreate = (client) {
            client.badCertificateCallback =
                (cert, host, port) => host.contains('overpass');
            return client;
          };
          tempDio.httpClientAdapter = ioAdapter;
          
          final response = await tempDio.post(
            endpoint,
            data: query,
            options: Options(
              headers: {
                'Content-Type': 'text/plain',
                'User-Agent': 'RealDoc/1.0',
              },
            ),
          );
          
          print('[FacilitiesService] Response from $endpoint: ${response.statusCode}');

          if (response.statusCode == 200) {
            final data = response.data as Map<String, dynamic>;
            final elements = data['elements'] as List<dynamic>? ?? [];

            final facilities = <Facility>[];
            for (var element in elements) {
              final el = element as Map<String, dynamic>;
              final center = el['center'] as Map<String, dynamic>? ??
                  (el['lat'] != null && el['lon'] != null
                      ? {'lat': el['lat'], 'lon': el['lon']}
                      : null);

              if (center == null) continue;

              final tags = el['tags'] as Map<String, dynamic>? ?? {};
              final idString = el['id'].toString();
              final idSuffix = idString.length >= 4 
                  ? idString.substring(idString.length - 4)
                  : idString;
              final name = tags['name'] as String? ??
                  tags['operator'] as String? ??
                  '${tags['amenity'] ?? 'Facility'} $idSuffix';

              final facilityLat = (center['lat'] as num).toDouble();
              final facilityLon = (center['lon'] as num).toDouble();
              final distance = _calculateDistance(lat, lon, facilityLat, facilityLon);

              facilities.add(Facility(
                id: el['id'].toString(),
                name: name,
                type: tags['amenity'] as String?,
                description: tags['description'] as String?,
                address: _formatAddress(tags),
                lat: facilityLat,
                lon: facilityLon,
                distanceKm: distance,
              ));
            }

            facilities.sort((a, b) =>
                (a.distanceKm ?? 0).compareTo(b.distanceKm ?? 0));

            print('[FacilitiesService] Successfully found ${facilities.length} facilities from $endpoint');
            return facilities;
          } else {
            print('[FacilitiesService] Endpoint $endpoint returned status ${response.statusCode}');
          }
        } on DioException catch (e) {
          final errorDetails = '${e.type} - ${e.message ?? "Unknown error"}';
          if (e.response != null) {
            print('[FacilitiesService] Endpoint $endpoint failed: $errorDetails (Status: ${e.response?.statusCode})');
          } else if (e.error != null) {
            print('[FacilitiesService] Endpoint $endpoint failed: $errorDetails (Error: ${e.error})');
          } else {
            print('[FacilitiesService] Endpoint $endpoint failed: $errorDetails');
          }
          lastError = e;
          lastErrorMessage = errorDetails;
          // Continue to next endpoint
          continue;
        } catch (e, stackTrace) {
          print('[FacilitiesService] Endpoint $endpoint error: $e');
          print('[FacilitiesService] Stack trace: $stackTrace');
          lastError = DioException(
            requestOptions: RequestOptions(path: endpoint),
            error: e,
            type: DioExceptionType.unknown,
          );
          lastErrorMessage = e.toString();
          continue;
        }
      }
      
      // If all endpoints failed, throw the last error
      if (lastError != null) {
        print('[FacilitiesService] All endpoints failed. Last error: $lastErrorMessage');
        print('[FacilitiesService] Error type: ${lastError.type}');
        if (lastError.response != null) {
          print('[FacilitiesService] Response status: ${lastError.response?.statusCode}');
          print('[FacilitiesService] Response data: ${lastError.response?.data}');
        }
        
        // Handle specific error types
        if (lastError.type == DioExceptionType.connectionError ||
            lastError.type == DioExceptionType.connectionTimeout ||
            lastError.type == DioExceptionType.sendTimeout ||
            lastError.type == DioExceptionType.receiveTimeout) {
          throw Exception(
            'Unable to connect to facilities database. Please check your internet connection and try again.'
          );
        }
        
        if (lastError.error != null) {
          final errorStr = lastError.error.toString();
          if (errorStr.contains('HandshakeException') ||
              errorStr.contains('handshake') ||
              errorStr.contains('getaddrinfo') ||
              errorStr.contains('SocketException') ||
              errorStr.contains('Network is unreachable')) {
            throw Exception(
              'Network connection error. Please check your internet connection and try again.'
            );
          }
        }
        
        // Generic error message
        final errorMsg = lastError.message ?? lastErrorMessage ?? "Unknown error";
        throw Exception('Facilities search error: $errorMsg');
      }
      throw Exception('Failed to fetch facilities from all endpoints');
    } catch (e) {
      if (e.toString().contains('HandshakeException') ||
          e.toString().contains('handshake')) {
        throw Exception(
          'Connection security error. Please check your internet connection and try again.'
        );
      }
      throw Exception('Facilities search error: $e');
    }
  }

  double _calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2) / 1000;
  }

  String? _formatAddress(Map<String, dynamic> tags) {
    final parts = <String>[];
    if (tags['addr:housenumber'] != null) {
      parts.add(tags['addr:housenumber'].toString());
    }
    if (tags['addr:street'] != null) {
      parts.add(tags['addr:street'].toString());
    }
    if (tags['addr:city'] != null) {
      parts.add(tags['addr:city'].toString());
    }
    if (tags['addr:postcode'] != null) {
      parts.add(tags['addr:postcode'].toString());
    }
    return parts.isEmpty ? null : parts.join(' ');
  }
}

