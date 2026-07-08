import 'package:admin_app/features/booking/presentation/screens/booking_list_screen.dart';
import 'package:admin_app/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:admin_app/features/menu/presentation/screens/menu_management_screen.dart';
import "package:admin_app/features/order/presentation/screens/order_list_screen.dart";
import 'package:admin_app/features/review/presentation/screens/review_moderation_screen.dart';
import 'package:admin_app/features/home/presentation/screens/settings_screen.dart';
import 'package:admin_app/features/coupon/presentation/screens/coupon_management_screen.dart';
import 'package:flutter/material.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    // SSE requires a cross-platform package like flutter_client_sse for Android/iOS
    // Removed dart:html to unblock Android compilation
  }

  @override
  void dispose() {
    super.dispose();
  }

  final List<Widget> _screens = [
    const DashboardScreen(),
    const MenuManagementScreen(),
    const OrderListScreen(),
    const BookingListScreen(),
    const ReviewModerationScreen(),
    const CouponManagementScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 800) {
          // Mobile/Small Screen Layout
          return Scaffold(
            key: _scaffoldKey,
            appBar: AppBar(
              title: const Text('Foodie Admin', style: TextStyle(fontWeight: FontWeight.bold)),
              backgroundColor: const Color(0xFF1A1A2E),
              foregroundColor: Colors.white,
            ),
            drawer: Drawer(child: _buildSideBar(isMobile: true)),
            body: IndexedStack(
              index: _selectedIndex,
              children: _screens,
            ),
          );
        }
        
        // Desktop/Tablet Layout
        return Scaffold(
          body: Row(
            children: [
              _buildSideBar(isMobile: false),
              Expanded(
                child: IndexedStack(
                  index: _selectedIndex,
                  children: _screens,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSideBar({required bool isMobile}) {
    return Container(
      width: isMobile ? double.infinity : 260,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 36),

          // ─── Logo / Brand ─────────────────────────────────
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange.shade600, Colors.deepOrange.shade400],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.restaurant, color: Colors.white, size: 22),
                SizedBox(width: 10),
                Text(
                  'FOODIE ADMIN',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 36),

          // ─── Navigation Items ─────────────────────────────
          _buildNavItem(0, Icons.dashboard_rounded, 'Dashboard'),
          _buildNavItem(1, Icons.restaurant_menu_rounded, 'Menu'),
          _buildNavItem(2, Icons.shopping_bag_rounded, 'Orders'),
          _buildNavItem(3, Icons.event_seat_rounded, 'Bookings'),
          _buildNavItem(4, Icons.rate_review_rounded, 'Reviews'),
          _buildNavItem(5, Icons.local_offer_rounded, 'Coupons'),
          _buildNavItem(6, Icons.settings_rounded, 'Settings'),

          const Spacer(),

          // ─── Logout ───────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Divider(color: Colors.white.withOpacity(0.08)),
          ),
          _buildNavItem(-1, Icons.logout_rounded, 'Logout'),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _selectedIndex == index;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: isSelected ? Colors.orange.withOpacity(0.15) : Colors.transparent,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            if (index == -1) {
              _showLogoutDialog();
              return;
            }
            setState(() => _selectedIndex = index);
            if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
              _scaffoldKey.currentState?.closeDrawer();
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isSelected ? Colors.orange : Colors.grey.shade500,
                  size: 22,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.grey.shade500,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      fontSize: 14,
                    ),
                  ),
                ),
                if (isSelected)
                  Container(
                    width: 4,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.logout_rounded, color: Colors.red.shade400),
            ),
            const SizedBox(width: 12),
            const Text('Logout'),
          ],
        ),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Navigate to login
              Navigator.of(context).pushReplacementNamed('/login');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
