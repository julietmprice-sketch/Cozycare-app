import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/sitter.dart';
import '../../models/booking.dart';
import '../../services/firestore_service.dart';
import '../../services/auth_service.dart';
import 'confirmation_screen.dart';

/// Commission rate shown here should ultimately be read from the
/// admin-configured value (see AdminDashboard) rather than hardcoded.
const double kDefaultCommissionRate = 0.15;

class BookingScreen extends StatefulWidget {
  final Sitter sitter;
  const BookingScreen({super.key, required this.sitter});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime _date = DateTime.now().add(const Duration(days: 5));
  TimeOfDay _start = const TimeOfDay(hour: 18, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 22, minute: 0);
  final _addressController = TextEditingController(text: '142 Willow Creek Rd');
  final _notesController = TextEditingController();
  bool _submitting = false;

  int get _hours => (_end.hour + _end.minute / 60) - (_start.hour + _start.minute / 60) > 0
      ? ((_end.hour + _end.minute / 60) - (_start.hour + _start.minute / 60)).round()
      : 0;

  double get _subtotal => _hours * widget.sitter.rate;
  double get _commission => double.parse((_subtotal * kDefaultCommissionRate).toStringAsFixed(2));
  double get _total => double.parse((_subtotal + _commission).toStringAsFixed(2));

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 180)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(context: context, initialTime: isStart ? _start : _end);
    if (picked != null) setState(() => isStart ? _start = picked : _end = picked);
  }

  Future<void> _confirmAndPay() async {
    if (_hours <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('End time must be after start time.')));
      return;
    }
    setState(() => _submitting = true);

    // ---------------------------------------------------------------
    // PAYMENT INTEGRATION POINT
    // Real money movement needs Stripe Connect (or similar) so funds
    // can be held and later split between CozyCare's commission and
    // the sitter's payout. That requires:
    //   1. A Stripe account for CozyCare with Connect enabled
    //   2. Each sitter onboarded as a connected account (Stripe handles
    //      their tax forms / payout details)
    //   3. A backend endpoint (Cloud Function) that creates a
    //      PaymentIntent with `application_fee_amount` set to the
    //      commission and `transfer_data.destination` set to the
    //      sitter's connected account ID
    //   4. This screen calling flutter_stripe's `confirmPayment` against
    //      that PaymentIntent's client secret
    // Until that's wired up, this creates the booking record directly
    // with status `pendingPayment` so the rest of the flow is testable.
    // ---------------------------------------------------------------

    final user = AuthService().currentUser;
    final booking = Booking(
      id: '',
      parentId: user?.uid ?? 'demo-parent',
      sitterId: widget.sitter.id,
      sitterName: widget.sitter.name,
      date: _date,
      startTime: _start.format(context),
      endTime: _end.format(context),
      hours: _hours,
      hourlyRate: widget.sitter.rate,
      commissionRate: kDefaultCommissionRate,
      address: _addressController.text,
      notes: _notesController.text,
      status: BookingStatus.pendingPayment, // flips to `confirmed` once payment + sitter acceptance succeed
      createdAt: DateTime.now(),
    );

    try {
      await FirestoreService().createBooking(booking);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ConfirmationScreen(sitter: widget.sitter, date: _date, startTime: _start.format(context))),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Something went wrong: $e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm booking')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [BoxShadow(color: AppColors.ink.withOpacity(0.06), blurRadius: 10)],
                  ),
                  child: Row(
                    children: [
                      Text(widget.sitter.name, style: AppTextStyles.display(size: 15)),
                      const Spacer(),
                      Text('\$${widget.sitter.rate.toStringAsFixed(0)}/hr', style: AppTextStyles.caption()),
                    ],
                  ),
                ),
                _fieldLabel(Icons.calendar_today_rounded, 'Date'),
                _selectRow('${_date.month}/${_date.day}/${_date.year}', _pickDate),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel(Icons.access_time_rounded, 'Start'),
                          _selectRow(_start.format(context), () => _pickTime(true)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel(Icons.access_time_rounded, 'End'),
                          _selectRow(_end.format(context), () => _pickTime(false)),
                        ],
                      ),
                    ),
                  ],
                ),
                _fieldLabel(Icons.location_on_rounded, 'Address'),
                TextField(controller: _addressController),
                const SizedBox(height: 14),
                Text('NOTES FOR SITTER', style: AppTextStyles.caption()),
                const SizedBox(height: 8),
                TextField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Allergies, bedtime routine, anything they should know...'),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [BoxShadow(color: AppColors.ink.withOpacity(0.06), blurRadius: 10)],
                  ),
                  child: Column(
                    children: [
                      _priceRow('$_hours hrs × \$${widget.sitter.rate.toStringAsFixed(0)}', '\$${_subtotal.toStringAsFixed(2)}'),
                      _priceRow('Service fee', '\$${_commission.toStringAsFixed(2)}'),
                      const Divider(height: 24),
                      _priceRow('Total', '\$${_total.toStringAsFixed(2)}', bold: true),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            decoration: BoxDecoration(color: AppColors.cream, border: Border(top: BorderSide(color: AppColors.ink.withOpacity(0.06)))),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submitting ? null : _confirmAndPay,
                child: _submitting
                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white))
                    : Text('Confirm & Pay \$${_total.toStringAsFixed(2)}'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(IconData icon, String label) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 8),
        child: Row(
          children: [
            Icon(icon, size: 13, color: AppColors.sageDeep),
            const SizedBox(width: 6),
            Text(label.toUpperCase(), style: AppTextStyles.caption()),
          ],
        ),
      );

  Widget _selectRow(String value, VoidCallback onTap) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(color: AppColors.ink.withOpacity(0.06), blurRadius: 10)],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(value, style: AppTextStyles.body(size: 14)),
              const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.inkSoft),
            ],
          ),
        ),
      );

  Widget _priceRow(String label, String value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTextStyles.body(size: bold ? 15 : 13.5, weight: bold ? FontWeight.w800 : FontWeight.w600, color: bold ? AppColors.ink : AppColors.inkSoft)),
            Text(value, style: bold ? AppTextStyles.display(size: 17, color: AppColors.sageDeep) : AppTextStyles.body(size: 13.5, weight: FontWeight.w700)),
          ],
        ),
      );
}
