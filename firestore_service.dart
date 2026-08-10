import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/sitter.dart';
import '../models/booking.dart';

/// All Firestore reads/writes go through this class so the rest of the
/// app never talks to `cloud_firestore` directly. Makes it easy to
/// swap the backend later or add caching without touching every screen.
class FirestoreService {
  final _db = FirebaseFirestore.instance;

  // ---------- Sitters ----------

  /// Only approved sitters are visible to parents. Admin approval
  /// happens in AdminDashboard and flips `approved` to true.
  Stream<List<Sitter>> watchApprovedSitters() {
    return _db
        .collection('sitters')
        .where('approved', isEqualTo: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Sitter.fromMap(d.id, d.data())).toList());
  }

  Stream<List<Sitter>> watchPendingSitters() {
    return _db
        .collection('sitters')
        .where('approved', isEqualTo: false)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Sitter.fromMap(d.id, d.data())).toList());
  }

  Future<Sitter?> getSitter(String id) async {
    final doc = await _db.collection('sitters').doc(id).get();
    if (!doc.exists) return null;
    return Sitter.fromMap(doc.id, doc.data()!);
  }

  Future<void> approveSitter(String id) =>
      _db.collection('sitters').doc(id).update({'approved': true});

  Future<void> rejectSitter(String id) =>
      _db.collection('sitters').doc(id).update({'approved': false, 'rejected': true});

  // ---------- Bookings ----------

  Future<String> createBooking(Booking booking) async {
    final ref = await _db.collection('bookings').add(booking.toMap());
    return ref.id;
  }

  Stream<List<Booking>> watchBookingsForParent(String parentId) {
    return _db
        .collection('bookings')
        .where('parentId', isEqualTo: parentId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Booking.fromMap(d.id, d.data())).toList());
  }

  Stream<List<Booking>> watchBookingsForSitter(String sitterId) {
    return _db
        .collection('bookings')
        .where('sitterId', isEqualTo: sitterId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Booking.fromMap(d.id, d.data())).toList());
  }

  Future<void> updateBookingStatus(String bookingId, BookingStatus status) =>
      _db.collection('bookings').doc(bookingId).update({'status': status.name});

  // ---------- Admin stats ----------
  // For a real dashboard, compute these with a scheduled Cloud Function
  // that rolls up nightly into a `stats/summary` doc — querying and
  // summing every booking client-side won't scale past a few hundred rows.
  Future<Map<String, dynamic>> getAdminSummary() async {
    final doc = await _db.collection('stats').doc('summary').get();
    return doc.data() ?? {};
  }
}
