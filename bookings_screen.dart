import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/booking.dart';
import '../../services/firestore_service.dart';
import '../../services/auth_service.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = AuthService().currentUser?.uid ?? 'demo-parent';

    return Scaffold(
      appBar: AppBar(title: const Text('Your bookings')),
      body: StreamBuilder<List<Booking>>(
        stream: FirestoreService().watchBookingsForParent(uid),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: AppColors.sageDeep));
          }
          final bookings = snapshot.data!;
          if (bookings.isEmpty) {
            return Center(child: Text('No bookings yet — find a sitter to get started.', style: AppTextStyles.caption()));
          }
          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: bookings.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final b = bookings[i];
              final upcoming = b.status == BookingStatus.confirmed || b.status == BookingStatus.pendingSitterAcceptance;
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: AppColors.ink.withOpacity(0.06), blurRadius: 10)],
                ),
                child: IntrinsicHeight(
                  child: Row(
                    children: [
                      Container(width: 5, decoration: BoxDecoration(color: upcoming ? AppColors.sageDeep : const Color(0xFFD8D8D8), borderRadius: BorderRadius.circular(3))),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(b.sitterName, style: AppTextStyles.display(size: 16)),
                                _statusChip(b.status),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text('${b.date.month}/${b.date.day} · ${b.startTime} – ${b.endTime}', style: AppTextStyles.caption()),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _statusChip(BookingStatus status) {
    final label = switch (status) {
      BookingStatus.pendingPayment => 'Pending payment',
      BookingStatus.pendingSitterAcceptance => 'Awaiting sitter',
      BookingStatus.confirmed => 'Upcoming',
      BookingStatus.declined => 'Declined',
      BookingStatus.completed => 'Completed',
      BookingStatus.cancelled => 'Cancelled',
    };
    final sage = status == BookingStatus.confirmed;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: (sage ? AppColors.sageDeep : AppColors.blushDeep).withOpacity(sage ? 0.12 : 0.2), borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: AppTextStyles.caption(size: 11, color: sage ? AppColors.sageDeep : AppColors.errorRed)),
    );
  }
}
