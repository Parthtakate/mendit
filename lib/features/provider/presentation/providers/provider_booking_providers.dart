import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../booking/models/booking_model.dart';
import '../../data/firestore_provider_booking_command_repository.dart';
import '../../data/firestore_provider_booking_query_repository.dart';
import '../../domain/repositories/provider_booking_command_repository.dart';
import '../../domain/repositories/provider_booking_query_repository.dart';
import '../../domain/value_objects/provider_id.dart';

final providerBookingQueryRepositoryProvider =
    Provider<ProviderBookingQueryRepository>((ref) {
  final firestore = ref.watch(_firestoreProvider);
  return FirestoreProviderBookingQueryRepository(firestore: firestore);
});

final providerBookingCommandRepositoryProvider =
    Provider<ProviderBookingCommandRepository>((ref) {
  final firestore = ref.watch(_firestoreProvider);
  return FirestoreProviderBookingCommandRepository(firestore: firestore);
});

final _firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final watchPendingBookingsProvider =
    StreamProvider.autoDispose.family<List<BookingModel>, String>((ref, serviceType) {
  final repo = ref.watch(providerBookingQueryRepositoryProvider);
  return repo.watchPendingBookingsByService(serviceType);
});

final acceptBookingProvider = Provider<
    Future<void> Function(BookingModel booking, ProviderId providerId)>((ref) {
  final repo = ref.watch(providerBookingCommandRepositoryProvider);
  return (BookingModel booking, ProviderId providerId) =>
      repo.acceptBooking(booking, providerId);
});

final rejectBookingProvider =
    Provider<Future<void> Function(BookingModel booking)>((ref) {
  final repo = ref.watch(providerBookingCommandRepositoryProvider);
  return (BookingModel booking) => repo.rejectBooking(booking);
});

final providerServiceTypeProvider =
    StreamProvider.autoDispose.family<String?, String>((ref, uid) {
  return FirebaseFirestore.instance
      .collection('providers')
      .doc(uid)
      .snapshots()
      .map((doc) => doc.data()?['serviceType'] as String?);
});
