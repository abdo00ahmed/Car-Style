import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/theme/theme_cubit.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view/customer_home_screen.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view/customer_order_status_screen.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view/personal_information_screen.dart';

class CustomerDashboard extends StatefulWidget {
  const CustomerDashboard({super.key});

  @override
  State<CustomerDashboard> createState() => _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const CustomerHomeScreen(),
    const CustomerOrderStatusScreen(),
    const PersonalInformationScreen(),
  ];

  final List<String> _titles = ['Home', 'Orders', 'Profile'];
  final List<IconData> _icons = [Icons.home, Icons.assignment, Icons.person];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BlocBuilder<ThemeCubit, bool>(
        builder: (context, value) {
          return BottomNavigationBar(
            backgroundColor: AppThemeDark.primaryColor,
            selectedItemColor: AppThemeDark.pink,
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
