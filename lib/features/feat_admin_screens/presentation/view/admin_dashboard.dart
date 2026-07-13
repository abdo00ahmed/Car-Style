import 'package:flutter/material.dart';
// theme colors are read from ThemeCubit state in the builder
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/theme/theme_cubit.dart';

import 'package:motory_project/features/feat_admin_screens/presentation/view/order_management_screen.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/service_management_screen.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/user_management_screen.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view/personal_information_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const OrderManagementScreen(),
    const ServiceManagementScreen(),
    const UserManagementScreen(),
    const PersonalInformationScreen(),
  ];

  final List<String> _titles = ['Orders', 'Services', 'Users', 'Profile'];
  final List<IconData> _icons = [
    Icons.shopping_bag,
    Icons.miscellaneous_services,
    Icons.people,
    Icons.person,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BlocBuilder<ThemeCubit, bool>(
        builder: (context, value) {
          return BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: value
                ? const Color(0xFFFFFFFF)
                : const Color(0xFF010116),
            selectedItemColor: value
                ? const Color(0xFF3561FF)
                : const Color(0xFFE84D8A),
            unselectedItemColor: Colors.grey,
            currentIndex: _selectedIndex,
            onTap: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            items: List.generate(
              _titles.length,
              (index) => BottomNavigationBarItem(
                icon: Icon(_icons[index]),
                label: _titles[index],
              ),
            ),
          );
        },
      ),
    );
  }
}
