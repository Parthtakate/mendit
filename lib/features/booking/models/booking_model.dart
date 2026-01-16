// booking/models/booking_model.dart

/// BookingModel is a pure domain model representing a single service booking.
///
/// ⚠️ IMPORTANT CONSTRUCTION RULE
/// --------------------------------
/// This model MUST NOT be constructed directly from Firestore maps.
/// All Firestore reads must go through `BookingModelMapper`.
///
/// Rationale:
/// - Ensures safe Timestamp → DateTime conversion
/// - Enforces defensive defaults
/// - Prevents silent runtime bugs when fields are missing or malformed
///
/// Direct instantiation is allowed ONLY for:
/// - Tests
/// - In-memory transformations
/// - Controlled write flows (not Firestore reads)
class BookingModel {
  /// Firestore document ID
  final String id;

  /// UID of the customer who created the booking
  final String userId;

  /// Service metadata
  final String serviceId;
  final String serviceName;
  final double price;

  /// Customer-provided details
  final String customerName;
  final String phone;
  final String address;
  final String description;

  /// Booking date (used for grouping / filtering, not full timestamp)
  ///
  /// Time is intentionally stored separately as `hour` and `minute`
  /// to simplify UI selection and daily grouping queries.
  ///
  /// ⚠️ Timezone expectation:
  /// - All DateTime values are expected to be stored and interpreted in UTC.
  final DateTime date;
  final int hour;
  final int minute;

  /// Booking lifecycle status.
  ///
  /// Allowed values (AUTHORITATIVE):
  /// - pending
  /// - accepted
  /// - in_progress
  /// - completed
  /// - cancelled
  ///
  /// ⚠️ This is intentionally a String for now.
  /// Lifecycle validation and transition rules MUST be enforced
  /// at the service / provider layer, not in UI code.
  final String status;

  /// Creation timestamp (server-generated)
  final DateTime createdAt;

  // ---------------------------------------------------------------------------
  // Provider ownership & lifecycle timestamps
  // ---------------------------------------------------------------------------

  /// UID of the provider who accepted the booking.
  /// Null until the booking is accepted.
  final String? providerId;

  /// Timestamp when the booking was accepted by a provider.
  /// - Present only when status >= accepted
  final DateTime? acceptedAt;

  /// Timestamp when the provider started the job.
  /// - Present only when status == in_progress or later
  final DateTime? startedAt;

  /// Timestamp when the job was completed.
  /// - Present only when status == completed
  final DateTime? completedAt;

  /// Timestamp when the booking was cancelled.
  /// - Present only when status == cancelled
  final DateTime? cancelledAt;

  /// Indicates whether a cancellation penalty was recorded.
  ///
  /// ⚠️ This is record-only for now.
  /// No payment or deduction is performed at this stage.
  final bool penaltyApplied;

  const BookingModel({
    required this.id,
    required this.userId,
    required this.serviceId,
    required this.serviceName,
    required this.price,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.description,
    required this.date,
    required this.hour,
    required this.minute,
    required this.status,
    required this.createdAt,
    this.providerId,
    this.acceptedAt,
    this.startedAt,
    this.completedAt,
    this.cancelledAt,
    this.penaltyApplied = false,
  });
}
