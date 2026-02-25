/// Value object representing the area / zone
/// in which a provider can serve bookings.
///
/// This is intentionally minimal for now and can
/// be expanded later (e.g. city + locality, geo hash).
class ServiceArea {
  const ServiceArea(this.value);

  /// Backing identifier for the area.
  ///
  /// Examples:
  /// - "noida-sector-21"
  /// - "delhi-south"
  final String value;

  @override
  String toString() => 'ServiceArea($value)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ServiceArea && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

