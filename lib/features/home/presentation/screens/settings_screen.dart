import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _orderAlerts = true;
  bool _reviewAlerts = true;
  bool _bookingAlerts = false;
  String _restaurantName = 'Foodie Restaurant';
  String _operatingHours = '09:00 AM - 10:00 PM';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Restaurant Settings'),
        centerTitle: false,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Settings saved successfully!'),
                    backgroundColor: Colors.green.shade600,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              },
              icon: const Icon(Icons.save, size: 18),
              label: const Text('Save Changes'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── General Information ───────────────────────
            _buildSectionHeader('General Information', Icons.store),
            const SizedBox(height: 16),
            _buildCard(
              child: Column(
                children: [
                  _buildTextField('Restaurant Name', _restaurantName, (val) => _restaurantName = val),
                  const Divider(),
                  _buildTextField('Operating Hours', _operatingHours, (val) => _operatingHours = val),
                  const Divider(),
                  _buildTextField('Contact Email', 'admin@foodie.com', (val) {}),
                  const Divider(),
                  _buildTextField('Contact Phone', '+1 (555) 123-4567', (val) {}),
                ],
              ),
            ),
            
            const SizedBox(height: 32),

            // ─── Notification Preferences ────────────────────
            _buildSectionHeader('Notification Preferences', Icons.notifications_active),
            const SizedBox(height: 16),
            _buildCard(
              child: Column(
                children: [
                  _buildSwitchTile(
                    'Push Notifications',
                    'Receive push notifications on this device',
                    _notificationsEnabled,
                    (val) => setState(() => _notificationsEnabled = val),
                  ),
                  const Divider(),
                  _buildSwitchTile(
                    'Order Alerts',
                    'Get notified when a new order arrives',
                    _orderAlerts,
                    (val) => setState(() => _orderAlerts = val),
                  ),
                  const Divider(),
                  _buildSwitchTile(
                    'Review Alerts',
                    'Get notified when a new review is posted',
                    _reviewAlerts,
                    (val) => setState(() => _reviewAlerts = val),
                  ),
                  const Divider(),
                  _buildSwitchTile(
                    'Booking Alerts',
                    'Get notified for new table reservations',
                    _bookingAlerts,
                    (val) => setState(() => _bookingAlerts = val),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // ─── Danger Zone ──────────────────────────────────
            _buildSectionHeader('Danger Zone', Icons.warning_rounded, color: Colors.red),
            const SizedBox(height: 16),
            _buildCard(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Close Restaurant Temporarily', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 4),
                        Text('Pause all incoming orders and bookings.', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                      ],
                    ),
                    OutlinedButton(
                      onPressed: () {
                        // Demo action
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: BorderSide(color: Colors.red.shade200),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Close Store'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, {Color? color}) {
    final effectiveColor = color ?? Colors.orange.shade800;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: effectiveColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: effectiveColor, size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade800),
        ),
      ],
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildTextField(String label, String initialValue, Function(String) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 1,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
          Expanded(
            flex: 2,
            child: TextFormField(
              initialValue: initialValue,
              onChanged: onChanged,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.orange.shade300),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, Function(bool) onChanged) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
      value: value,
      onChanged: onChanged,
      activeColor: Colors.orange,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    );
  }
}
