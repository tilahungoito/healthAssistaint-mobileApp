import 'package:json_annotation/json_annotation.dart';

part 'facility.g.dart';

@JsonSerializable()
class Facility {
  final String id;
  final String name;
  final String? type;
  final String? description;
  final String? address;
  final double lat;
  final double lon;
  @JsonKey(name: 'distanceKm')
  final double? distanceKm;

  Facility({
    required this.id,
    required this.name,
    this.type,
    this.description,
    this.address,
    required this.lat,
    required this.lon,
    this.distanceKm,
  });

  factory Facility.fromJson(Map<String, dynamic> json) =>
      _$FacilityFromJson(json);
  Map<String, dynamic> toJson() => _$FacilityToJson(this);
}
