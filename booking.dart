/// Represents a booking as stored in Firestore under `bookings`.
/// Commission math lives here so pricing is computed the same way
/// everywhere (booking screen, admin dashboard, receipts).
class Booking {
  final String id;
  final String parentId;
  final String sitterId;
  final String sitterName;
  final DateTime date;
  final String startTime;
  final String endTime;
  final int hours;
  final double hourlyRate;
  final double commissionRate; // e.g. 0.15 for 15% — set by admin, stored per-booking so history stays accurate if the rate later changes
  final String address;
  final String notes;
  final BookingStatus status;
  final DateTime createdAt;

  Booking({
    required this.id,
    required this.parentId,
    required this.sitterId,
    required this.sitterName,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.hours,
    required this.hourlyRate,
    required this.commissionRate,
    required this.address,
    required this.notes,
    required this.status,
    required this.createdAt,
  });

  double get subtotal => hours * hourlyRate;
  double get commission => double.parse((subtotal * commissionRate).toStringAsFixed(2));
  double get total => double.parse((subtotal + commission).toStringAsFixed(2));
  double get sitterPayout => subtotal; // commission is added on top of the sitter's rate, not deducted from it — matches the booking screen's price breakdown

  factory Booking.fromMap(String id, Map<String, dynamic> map) {
    return Booking(
      id: id,
      parentId: map['parentId'] ?? '',
      sitterId: map['sitterId'] ?? '',
      sitterName: map['sitterName'] ?? '',
      date: DateTime.parse(map['date']),
      startTime: map['startTime'] ?? '',
      endTime: map['endTime'] ?? '',
      hours: map['hours'] ?? 0,
      hourlyRate: (map['hourlyRate'] ?? 0).toDouble(),
      commissionRate: (map['commissionRate'] ?? 0.15).toDouble(),
      address: map['address'] ?? '',
      notes: map['notes'] ?? '',
      status: BookingStatus.values.firstWhere(
        (s) => s.name == map['status'],
        orElse: () => BookingStatus.pendingPayment,
      ),
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'parentId': parentId,
      'sitterId': sitterId,
      'sitterName': sitterName,
      'date': date.toIso8601String(),
      'startTime': startTime,
      'endTime': endTime,
      'hours': hours,
      'hourlyRate': hourlyRate,
      'commissionRate': commissionRate,
      'address': address,
      'notes': notes,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

enum BookingStatus {
  pendingPayment,
  pendingSitterAcceptance,
  confirmed,
  declined,
  completed,
  cancelled,
}
