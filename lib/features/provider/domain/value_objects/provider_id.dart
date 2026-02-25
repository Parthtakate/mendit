/// Value object representing a provider's unique identifier.
///
/// This intentionally wraps the raw UID string to keep
/// the domain model explicit and type-safe.
class ProviderId {
  const ProviderId(this.value);

  /// Raw provider UID (typically Firebase Auth uid).
  final String value;

  @override
  String toString() => 'ProviderId($value)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProviderId && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

