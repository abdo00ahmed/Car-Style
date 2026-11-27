import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/localization/app_localizations.dart';
import 'package:motory_project/core/theme/theme_cubit.dart';

class AdminBottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final List<String> titleKeys;
  final List<IconData> icons;
  final ValueChanged<int> onTap;

  const AdminBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.titleKeys,
    required this.icons,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, bool>(
      builder: (context, value) {
        return BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppThemeDark.primaryColor,
          selectedItemColor: AppThemeDark.focusAndButtonColor,
          unselectedItemColor: AppThemeDark.textColor.withOpacity(0.4),
          currentIndex: selectedIndex,
          elevation: 8,
          onTap: onTap,
          items: List.generate(
            titleKeys.length,
            (index) => BottomNavigationBarItem(
              icon: Icon(icons[index]),
              label: context.tr(titleKeys[index]),
            ),
          ),
        );
      },
    );
  }
}
