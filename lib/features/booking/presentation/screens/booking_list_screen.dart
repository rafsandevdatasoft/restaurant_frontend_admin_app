import 'package:admin_app/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BookingListScreen extends StatefulWidget {
  const BookingListScreen({super.key});

  @override
  State<BookingListScreen> createState() => _BookingListScreenState();
}

class _BookingListScreenState extends State<BookingListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<BookingBloc>().add(LoadAllBookingsRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () => context.read<BookingBloc>().add(LoadAllBookingsRequested()),
          ),
        ],
      ),
      body: BlocListener<BookingBloc, BookingState>(
        listener: (context, state) {
          if (state is BookingActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          }
        },
        child: BlocBuilder<BookingBloc, BookingState>(
          builder: (context, state) {
            if (state is BookingLoading) {
              return const Center(child: CircularProgressIndicator(color: Colors.orange));
            } else if (state is AllBookingsLoaded) {
              final bookings = state.bookings;
              if (bookings.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.event_busy, size: 80, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      Text('No bookings yet',
                          style: TextStyle(fontSize: 18, color: Colors.grey.shade500)),
                    ],
                  ),
                );
              }
              return SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
                    ],
                  ),
                  child: DataTable(
                    headingRowColor: WidgetStatePropertyAll(Colors.grey.shade50),
                    headingTextStyle: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade700,
                    ),
                    columns: const [
                      DataColumn(label: Text('Table')),
                      DataColumn(label: Text('Date')),
                      DataColumn(label: Text('Time')),
                      DataColumn(label: Text('Guests')),
                      DataColumn(label: Text('Status')),
                      DataColumn(label: Text('Actions')),
                    ],
                    rows: bookings.map((booking) {
                      return DataRow(cells: [
                        DataCell(Row(
                          children: [
                            Icon(Icons.table_restaurant, size: 18, color: Colors.orange.shade400),
                            const SizedBox(width: 8),
                            Text('Table ${booking.tableNumber}',
                                style: const TextStyle(fontWeight: FontWeight.w600)),
                          ],
                        )),
                        DataCell(Text(booking.bookingDate)),
                        DataCell(Text(booking.timeSlot)),
                        DataCell(Row(
                          children: [
                            Icon(Icons.people_outline, size: 16, color: Colors.grey.shade500),
                            const SizedBox(width: 4),
                            Text(booking.guestsCount.toString()),
                          ],
                        )),
                        DataCell(_buildStatusChip(booking.status ?? 'PENDING')),
                        DataCell(_buildActionButtons(booking)),
                      ]);
                    }).toList(),
                  ),
                ),
              );
            } else if (state is BookingFailure) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
                    const SizedBox(height: 16),
                    Text(state.message, style: TextStyle(color: Colors.red.shade400)),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => context.read<BookingBloc>().add(LoadAllBookingsRequested()),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    IconData icon;
    if (status == 'CONFIRMED') {
      color = Colors.green;
      icon = Icons.check_circle_outline;
    } else if (status == 'PENDING') {
      color = Colors.orange;
      icon = Icons.schedule;
    } else if (status == 'CANCELLED') {
      color = Colors.red;
      icon = Icons.cancel_outlined;
    } else {
      color = Colors.grey;
      icon = Icons.help_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(status,
              style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildActionButtons(booking) {
    final status = booking.status ?? 'PENDING';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (status == 'PENDING') ...[
          IconButton(
            icon: const Icon(Icons.check_circle, color: Colors.green),
            tooltip: 'Confirm Booking',
            onPressed: () =>
                context.read<BookingBloc>().add(UpdateBookingStatusRequested(booking.id!, 'CONFIRMED')),
          ),
          IconButton(
            icon: const Icon(Icons.cancel, color: Colors.red),
            tooltip: 'Cancel Booking',
            onPressed: () => _showCancelConfirmation(booking),
          ),
        ] else if (status == 'CONFIRMED') ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('Confirmed',
                style: TextStyle(color: Colors.green.shade700, fontSize: 12, fontWeight: FontWeight.w500)),
          ),
        ] else ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(status,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          ),
        ],
      ],
    );
  }

  void _showCancelConfirmation(booking) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.warning_amber_rounded, color: Colors.red.shade400),
            ),
            const SizedBox(width: 12),
            const Text('Cancel Booking'),
          ],
        ),
        content: Text('Are you sure you want to cancel booking for Table ${booking.tableNumber}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('No, Keep It'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<BookingBloc>().add(UpdateBookingStatusRequested(booking.id!, 'CANCELLED'));
              Navigator.of(dialogContext).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Cancel Booking'),
          ),
        ],
      ),
    );
  }
}
