import 'package:flutter/material.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/admin_customer_service_management_screen.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/admin_home_screen.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/order_management_screen.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/service_management_screen.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/user_management_screen.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/vehicle_management_screen.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/widget/admin_dashboard/admin_bottom_navigation.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view/personal_information_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    AdminHomeScreen(),
    OrderManagementScreen(),
    AdminCustomerServiceManagementScreen(),
    ServiceManagementScreen(),
    UserManagementScreen(),
    VehicleManagementScreen(),
    PersonalInformationScreen(),
  ];

  final List<String> _titleKeys = [
    'nav_home',
    'nav_transactions',
    'nav_support',
    'nav_services',
    'nav_users',
    'Vehicles',
    'nav_profile',
  ];

  final List<IconData> _icons = const [
    Icons.home,
    Icons.receipt_long,
    Icons.support_agent,
    Icons.miscellaneous_services,
    Icons.people,
    Icons.directions_car,
    Icons.person,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: AdminBottomNavigation(
        selectedIndex: _selectedIndex,
        titleKeys: _titleKeys,
        icons: _icons,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}
