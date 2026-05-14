import 'package:admin_app/features/order/data/models/order_model.dart';
import 'package:admin_app/features/order/presentation/bloc/order_bloc.dart';
import 'package:admin_app/features/order/presentation/bloc/order_event.dart';
import 'package:admin_app/features/order/presentation/bloc/order_state.dart';
import 'package:admin_app/features/order/presentation/widgets/order_detail_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  String _statusFilter = 'ALL';

  @override
  void initState() {
    super.initState();
    context.read<OrderBloc>().add(LoadAllOrdersRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () => context.read<OrderBloc>().add(LoadAllOrdersRequested()),
          ),
        ],
      ),
      body: BlocListener<OrderBloc, OrderState>(
        listener: (context, state) {
          if (state is OrderUpdateSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Order #${state.order.id} updated to ${state.order.orderStatus}'),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          }
        },
        child: Column(
          children: [
            // ─── Status Filter Chips ────────────────────────────
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              child: Row(
                children: ['ALL', 'PENDING', 'ACCEPTED', 'PREPARING', 'READY', 'OUT_FOR_DELIVERY', 'DELIVERED', 'CANCELLED']
                    .map((status) {
                  final isSelected = _statusFilter == status;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(status.replaceAll('_', ' ')),
                      selected: isSelected,
                      onSelected: (_) => setState(() => _statusFilter = status),
                      selectedColor: _getStatusColor(status).withOpacity(0.2),
                      checkmarkColor: _getStatusColor(status),
                      labelStyle: TextStyle(
                        color: isSelected ? _getStatusColor(status) : Colors.grey.shade600,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected ? _getStatusColor(status) : Colors.grey.shade300,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            // ─── Order Table ────────────────────────────────────
            Expanded(
              child: BlocBuilder<OrderBloc, OrderState>(
                builder: (context, state) {
                  if (state is OrderLoading && state is! AllOrdersLoaded) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is AllOrdersLoaded) {
                    final orders = _statusFilter == 'ALL'
                        ? state.orders
                        : state.orders.where((o) => o.orderStatus == _statusFilter).toList();

                    if (orders.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.grey.shade300),
                            const SizedBox(height: 16),
                            Text('No orders found',
                                style: TextStyle(fontSize: 18, color: Colors.grey.shade500)),
                          ],
                        ),
                      );
                    }

                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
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
                          columnSpacing: 24,
                          headingRowColor: WidgetStatePropertyAll(Colors.grey.shade50),
                          headingTextStyle: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade700,
                          ),
                          columns: const [
                            DataColumn(label: Text('ID')),
                            DataColumn(label: Text('Type')),
                            DataColumn(label: Text('Amount')),
                            DataColumn(label: Text('Status')),
                            DataColumn(label: Text('Created At')),
                            DataColumn(label: Text('Actions')),
                          ],
                          rows: orders.map((order) {
                            return DataRow(cells: [
                              DataCell(Text('#${order.id}',
                                  style: const TextStyle(fontWeight: FontWeight.w600))),
                              DataCell(_buildTypeChip(order.orderType)),
                              DataCell(Text('\$${order.totalAmount.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade700,
                                  ))),
                              DataCell(_buildStatusChip(order.orderStatus)),
                              DataCell(Text(_formatDate(order.createdAt),
                                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13))),
                              DataCell(_buildActionButtons(order)),
                            ]);
                          }).toList(),
                        ),
                      ),
                    );
                  } else if (state is OrderFailure) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
                          const SizedBox(height: 16),
                          Text(state.message, style: TextStyle(color: Colors.red.shade400)),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => context.read<OrderBloc>().add(LoadAllOrdersRequested()),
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
          ],
        ),
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[date.month - 1]} ${date.day.toString().padLeft(2, '0')}, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return dateStr;
    }
  }

  Widget _buildTypeChip(String type) {
    final isDelivery = type == 'DELIVERY';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isDelivery ? Colors.blue.shade50 : Colors.purple.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isDelivery ? Icons.delivery_dining : Icons.store,
            size: 14,
            color: isDelivery ? Colors.blue.shade700 : Colors.purple.shade700,
          ),
          const SizedBox(width: 4),
          Text(
            type,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isDelivery ? Colors.blue.shade700 : Colors.purple.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.replaceAll('_', ' '),
        style: TextStyle(
          color: _getStatusColor(status),
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildActionButtons(OrderModel order) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(Icons.visibility_outlined, color: Colors.blue.shade400),
          tooltip: 'View Details',
          onPressed: () {
            showDialog(
              context: context,
              builder: (_) => OrderDetailDialog(order: order),
            );
          },
        ),
        PopupMenuButton<String>(
          onSelected: (String status) {
            context.read<OrderBloc>().add(UpdateOrderStatusRequested(order.id, status));
          },
          tooltip: 'Update Status',
          icon: Icon(Icons.more_vert, color: Colors.grey.shade600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          itemBuilder: (BuildContext context) {
            return [
              'PENDING',
              'ACCEPTED',
              'PREPARING',
              'READY',
              'OUT_FOR_DELIVERY',
              'DELIVERED',
              'CANCELLED',
            ].map((String status) {
              final isCurrentStatus = order.orderStatus == status;
              return PopupMenuItem<String>(
                value: status,
                enabled: !isCurrentStatus,
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _getStatusColor(status),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      status.replaceAll('_', ' '),
                      style: TextStyle(
                        fontWeight: isCurrentStatus ? FontWeight.bold : FontWeight.normal,
                        color: isCurrentStatus ? Colors.grey : null,
                      ),
                    ),
                    if (isCurrentStatus) ...[
                      const SizedBox(width: 8),
                      Icon(Icons.check, size: 16, color: Colors.grey.shade400),
                    ],
                  ],
                ),
              );
            }).toList();
          },
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'ALL': return Colors.blueGrey;
      case 'PENDING': return Colors.orange;
      case 'ACCEPTED': return Colors.blue;
      case 'PREPARING': return Colors.indigo;
      case 'READY': return Colors.cyan;
      case 'OUT_FOR_DELIVERY': return Colors.teal;
      case 'DELIVERED': return Colors.green;
      case 'CANCELLED': return Colors.red;
      default: return Colors.grey;
    }
  }
}
