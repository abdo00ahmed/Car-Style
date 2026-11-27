import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/localization/app_localizations.dart';
import 'package:motory_project/core/theme/theme_cubit.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view/customer_home_screen.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view/customer_order_status_screen.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view/customer_support_screen.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view/personal_information_screen.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view/vehicle_selection_screen.dart';

class CustomerDashboard extends StatefulWidget {
  const CustomerDashboard({super.key});

  @override
  State<CustomerDashboard> createState() => _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {
  int _selectedIndex = 0;

  List<Widget> _buildScreens() => [
    CustomerHomeScreen(),
    VehicleSelectionScreen(),
    CustomerOrderStatusScreen(),
    CustomerSupportScreen(),
    PersonalInformationScreen(),
  ];

  final List<String> _titleKeys = [
    'nav_home',
    'nav_vehicle',
    'nav_orders',
    'nav_support',
    'nav_profile',
  ];

  final List<IconData> _icons = const [
    Icons.home_outlined,
    Icons.directions_car_outlined,
    Icons.receipt_long_outlined,
    Icons.support_agent_outlined,
    Icons.person_outline,
  ];

  final List<IconData> _selectedIcons = const [
    Icons.home,
    Icons.directions_car,
    Icons.receipt_long,
    Icons.support_agent,
    Icons.person,
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, bool>(
      builder: (context, _) => Scaffold(
        body: IndexedStack(index: _selectedIndex, children: _buildScreens()),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: AppThemeDark.primaryColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: AppThemeDark.primaryColor,
            selectedItemColor: AppThemeDark.focusAndButtonColor,
            unselectedItemColor: AppThemeDark.textColor.withValues(alpha: 0.4),
            selectedFontSize: 12,
            unselectedFontSize: 11,
            currentIndex: _selectedIndex,
            elevation: 0,
            onTap: (index) {
              setState(() => _selectedIndex = index);
            },
            items: List.generate(
              _titleKeys.length,
              (index) => BottomNavigationBarItem(
                icon: Icon(_icons[index]),
                activeIcon: Icon(_selectedIcons[index]),
                label: context.tr(_titleKeys[index]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
