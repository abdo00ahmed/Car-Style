import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/theme/theme_cubit.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:motory_project/features/feat_authentication/presentation/view_model/login_cubit.dart';
import 'package:motory_project/features/feat_authentication/presentation/view_model/login_cubit_states.dart';
import 'package:motory_project/features/register_feature/data/firebase/register_firebase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_fonts.dart';
import 'package:motory_project/core/helpers/extensions.dart';

class PersonalInformationScreen extends StatefulWidget {
  const PersonalInformationScreen({super.key});

  @override
  State<PersonalInformationScreen> createState() =>
      _PersonalInformationScreenState();
}

class _PersonalInformationScreenState extends State<PersonalInformationScreen> {
  String _selectedLanguage = 'en';
  // data populated from firestore
  String _userName = '';
  String _userEmail = '';
  String _userPhone = '';
  String _userRole = 'Customer';
  int _ordersCount = 0;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final dto = await FirebaseFirestoreDatabase.getUserById(user.uid);
      setState(() {
        _userName = dto.userName ?? '';
        _userEmail = dto.email ?? '';
        _userPhone = dto.phone ?? '';
        _userRole = dto.role ?? 'Customer';
      });
    } catch (e) {
      // ignore errors for now
    }
  }

  void _showLanguageSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppThemeDark.secondaryColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: context.calcHeight(20)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppThemeDark.itemColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                SizedBox(height: context.calcHeight(20)),
                Text('Choose Language', style: AppFonts.sectionTitle(context)),
                SizedBox(height: context.calcHeight(10)),
                _languageOption('English', 'en', '🇬🇧'),
                _languageOption('العربية', 'ar', '🇪🇬'),
                SizedBox(height: context.calcHeight(10)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _languageOption(String title, String code, String flag) {
    final isSelected = _selectedLanguage == code;
    return InkWell(
      onTap: () {
        setState(() => _selectedLanguage = code);
        Navigator.pop(context);
      },
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: context.calcWidth(20),
          vertical: context.calcHeight(4),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: context.calcWidth(16),
          vertical: context.calcHeight(14),
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppThemeDark.pink.withOpacity(0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppThemeDark.pink : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Text(
              flag,
              style: TextStyle(
                fontSize: context.calcFonts(22),
                color: AppThemeDark.textColor,
              ),
            ),
            SizedBox(width: context.calcWidth(12)),
            Expanded(
              child: Text(
                title,
                style: AppFonts.bodyText(context).copyWith(
                  color: isSelected
                      ? AppThemeDark.pink
                      : AppThemeDark.textColor,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: AppThemeDark.pink, size: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeDark.primaryColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppThemeDark.primaryColor,
            elevation: 0,
            pinned: true,
            expandedHeight: context.calcHeight(230),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 18),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _buildProfileHeader(context),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: context.calcWidth(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: context.calcHeight(24)),
                  _buildStatsRow(context),
                  SizedBox(height: context.calcHeight(28)),
                  _buildSectionTitle(context, 'Account Information'),
                  SizedBox(height: context.calcHeight(12)),
                  _buildInfoCard(context, [
                    _InfoItemData(
                      icon: Icons.person_outline_rounded,
                      label: 'Full Name',
                      value: _userName,
                    ),
                    _InfoItemData(
                      icon: Icons.email_outlined,
                      label: 'Email Address',
                      value: _userEmail,
                    ),
                    _InfoItemData(
                      icon: Icons.phone_outlined,
                      label: 'Phone Number',
                      value: _userPhone,
                    ),
                  ]),
                  SizedBox(height: context.calcHeight(28)),
                  _buildSectionTitle(context, 'Settings'),
                  SizedBox(height: context.calcHeight(12)),
                  _buildSettingsCard(context),
                  SizedBox(height: context.calcHeight(28)),
                  _buildLogoutButton(context),
                  SizedBox(height: context.calcHeight(30)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppThemeDark.secondaryColor, AppThemeDark.primaryColor],
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        AppThemeDark.pink,
                        AppThemeDark.focusAndButtonColor,
                      ],
                    ),
                  ),
                  child: CircleAvatar(
                    radius: context.calcWidth(42),
                    backgroundColor: AppThemeDark.textColor.withOpacity(0.1),
                    child: Icon(
                      Icons.person,
                      size: context.calcWidth(42),
                      color: AppThemeDark.itemColor,
                    ),
                  ),
                ),
                Positioned(
                  bottom: -2,
                  right: -2,
                  child: Container(
                    padding: EdgeInsets.all(context.calcWidth(6)),
                    decoration: BoxDecoration(
                      color: AppThemeDark.pink,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppThemeDark.primaryColor,
                        width: 2.5,
                      ),
                    ),
                    child: Icon(
                      Icons.camera_alt,
                      size: context.calcWidth(14),
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: context.calcHeight(12)),
            Text(_userName, style: AppFonts.cardTitle(context)),
            SizedBox(height: context.calcHeight(4)),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.calcWidth(12),
                vertical: context.calcHeight(4),
              ),
              decoration: BoxDecoration(
                color: AppThemeDark.pink.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _userRole,
                style: AppFonts.captionText(context).copyWith(
                  color: AppThemeDark.pink,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.calcWidth(16),
        vertical: context.calcHeight(18),
      ),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _statItem(
            context,
            Icons.receipt_long_outlined,
            '$_ordersCount',
            'Orders',
          ),
          _statDivider(context),
          _statItem(context, Icons.star_outline_rounded, '4.9', 'Rating'),
          _statDivider(context),
          _statItem(context, Icons.verified_outlined, 'Active', 'Status'),
        ],
      ),
    );
  }

  Widget _statDivider(BuildContext context) {
    return Container(
      width: 1,
      height: context.calcHeight(36),
      color: AppThemeDark.textColor.withOpacity(0.3),
    );
  }

  Widget _statItem(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    return Column(
      children: [
        Icon(icon, color: AppThemeDark.pink, size: context.calcWidth(22)),
        SizedBox(height: context.calcHeight(6)),
        Text(value, style: AppFonts.cardTitle(context)),
        SizedBox(height: context.calcHeight(2)),
        Text(
          label,
          style: AppFonts.captionText(
            context,
          ).copyWith(color: AppThemeDark.itemColor),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(title, style: AppFonts.sectionTitle(context));
  }

  Widget _buildInfoCard(BuildContext context, List<_InfoItemData> items) {
    return Container(
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          return Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.calcWidth(16),
                  vertical: context.calcHeight(6),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(context.calcWidth(10)),
                      decoration: BoxDecoration(
                        color: AppThemeDark.pink.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        item.icon,
                        color: AppThemeDark.pink,
                        size: 20,
                      ),
                    ),
                    SizedBox(width: context.calcWidth(14)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.label,
                            style: AppFonts.captionText(
                              context,
                            ).copyWith(color: AppThemeDark.itemColor),
                          ),
                          SizedBox(height: context.calcHeight(3)),
                          Text(item.value, style: AppFonts.bodyText(context)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (index != items.length - 1)
                Divider(
                  color: AppThemeDark.primaryColor,
                  height: context.calcHeight(1),
                  indent: context.calcWidth(56),
                  endIndent: context.calcWidth(16),
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildSettingsCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          BlocBuilder<ThemeCubit, bool>(
            builder: (context, isLight) {
              return _settingsTile(
                context,
                icon: isLight
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
                title: 'Dark Mode',
                subtitle: isLight ? 'Light' : 'Dark',
                trailing: Switch.adaptive(
                  value: isLight,
                  activeColor: AppThemeDark.pink,
                  onChanged: (value) {
                    context.read<ThemeCubit>().setLight(value);
                    setState(() {});
                  },
                ),
              );
            },
          ),
          Divider(
            color: AppThemeDark.primaryColor,
            height: context.calcHeight(1),
            indent: context.calcWidth(56),
            endIndent: context.calcWidth(16),
          ),
          _settingsTile(
            context,
            icon: Icons.language_rounded,
            title: 'Language',
            subtitle: _selectedLanguage == 'en' ? 'English' : 'العربية',
            trailing: Icon(Icons.chevron_right, color: AppThemeDark.itemColor),
            onTap: _showLanguageSheet,
          ),
          Divider(
            color: AppThemeDark.primaryColor,
            height: context.calcHeight(1),
            indent: context.calcWidth(56),
            endIndent: context.calcWidth(16),
          ),
          _settingsTile(
            context,
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            subtitle: 'Manage alerts',
            trailing: Icon(Icons.chevron_right, color: AppThemeDark.itemColor),
            onTap: () {},
          ),
          Divider(
            color: AppThemeDark.primaryColor,
            height: context.calcHeight(1),
            indent: context.calcWidth(56),
            endIndent: context.calcWidth(16),
          ),
          _settingsTile(
            context,
            icon: Icons.lock_outline_rounded,
            title: 'Privacy & Security',
            subtitle: 'Password, permissions',
            trailing: Icon(Icons.chevron_right, color: AppThemeDark.itemColor),
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _settingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.calcWidth(16),
          vertical: context.calcHeight(8),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(context.calcWidth(10)),
              decoration: BoxDecoration(
                color: AppThemeDark.pink.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppThemeDark.pink, size: 20),
            ),
            SizedBox(width: context.calcWidth(14)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppFonts.bodyText(context)),
                  SizedBox(height: context.calcHeight(2)),
                  Text(
                    subtitle,
                    style: AppFonts.captionText(
                      context,
                    ).copyWith(color: AppThemeDark.itemColor),
                  ),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: BlocConsumer<LoginCupit, LoginStates>(
        listener: (context, state) {
          if (state is LogoutSuccess) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/login',
              (route) => false,
            );
          } else if (state is LoginError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          final isLoading = state is LoginLoading;
          return OutlinedButton.icon(
            onPressed: isLoading
                ? null
                : () => context.read<LoginCupit>().logout(),
            icon: isLoading
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppThemeDark.redColor,
                    ),
                  )
                : Icon(
                    Icons.logout_rounded,
                    color: AppThemeDark.redColor,
                    size: 18,
                  ),
            label: Text(
              isLoading ? 'Logging out...' : 'Log Out',
              style: AppFonts.buttonText(
                context,
              ).copyWith(color: AppThemeDark.redColor),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: AppThemeDark.redColor.withOpacity(0.4)),
              padding: EdgeInsets.symmetric(vertical: context.calcHeight(14)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _InfoItemData {
  final IconData icon;
  final String label;
  final String value;

  _InfoItemData({required this.icon, required this.label, required this.value});
}
