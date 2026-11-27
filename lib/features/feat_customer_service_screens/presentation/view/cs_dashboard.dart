import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/theme/theme_cubit.dart';
import 'package:motory_project/features/feat_customer_service_screens/presentation/view/cs_my_tickets_screen.dart';
import 'package:motory_project/features/feat_customer_service_screens/presentation/view/cs_profile_screen.dart';
import 'package:motory_project/features/feat_customer_service_screens/presentation/view/cs_tickets_queue_screen.dart';

class CSDashboard extends StatefulWidget {
  const CSDashboard({super.key});

  @override
  State<CSDashboard> createState() => _CSDashboardState();
}

class _CSDashboardState extends State<CSDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const CSTicketsQueueScreen(),
    const CSMYTicketsScreen(),
    const CSProfileScreen(),
  ];

  final List<String> _titles = ['Tickets Queue', 'My Tickets', 'Profile'];
  final List<IconData> _icons = [Icons.queue, Icons.assignment, Icons.person];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BlocBuilder<ThemeCubit, bool>(
        builder: (context, value) {
          return BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: AppThemeDark.primaryColor,
            selectedItemColor: AppThemeDark.pink,
            unselectedItemColor: AppThemeDark.textColor.withOpacity(0.5),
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
