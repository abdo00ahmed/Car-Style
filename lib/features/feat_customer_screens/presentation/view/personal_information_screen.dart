import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:motory_project/core/constant/app_fonts.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/helpers/extensions.dart';
import 'package:motory_project/core/localization/app_localizations.dart';
import 'package:motory_project/core/localization/locale_cubit.dart';
import 'package:motory_project/core/theme/theme_cubit.dart';
import 'package:motory_project/core/widgets/premium_confirmation_dialog.dart';
import 'package:motory_project/features/feat_authentication/presentation/view_model/login_cubit.dart';
import 'package:motory_project/features/feat_authentication/presentation/view_model/login_cubit_states.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit_states.dart';
import 'package:motory_project/features/feat_customer_service_screens/presentation/model_view/tickets_cubit.dart';
import 'package:motory_project/features/feat_customer_service_screens/presentation/model_view/tickets_cubit_states.dart';
import 'package:motory_project/features/register_feature/presentation/view_model/register_cubit.dart';
import 'package:motory_project/features/register_feature/presentation/view_model/register_cubit_states.dart';
import 'package:motory_project/features/register_feature/data/firebase/register_firebase.dart';

class PersonalInformationScreen extends StatefulWidget {
  const PersonalInformationScreen({super.key});

  @override
  State<PersonalInformationScreen> createState() =>
      _PersonalInformationScreenState();
}

class _PersonalInformationScreenState extends State<PersonalInformationScreen> {
  // data populated from firestore
  String _userName = '';
  String _userEmail = '';
  String _userPhone = '';
  String _userRole = 'Customer';

  Future<void> _confirmLogout() async {
    final isArabic = context.isArabic;
    final confirmed = await showPremiumConfirmationDialog(
      context: context,
      title: isArabic ? 'تأكيد تسجيل الخروج' : 'Confirm sign out',
      message: isArabic
          ? 'هل أنت متأكد من رغبتك في تسجيل الخروج من حسابك؟'
          : 'Are you sure you want to sign out of your account?',
      confirmLabel: isArabic ? 'تسجيل الخروج' : 'Sign out',
      cancelLabel: isArabic ? 'إلغاء' : 'Cancel',
      icon: Icons.logout_rounded,
      accentColor: AppThemeDark.redColor,
    );
    if (!confirmed || !mounted) return;

    context.read<LoginCupit>().logout();
  }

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
      _loadRoleStats();
    } catch (e) {
      // ignore errors for now
    }
  }

  void _loadRoleStats() {
    switch (_userRole.toLowerCase()) {
      case 'customer_service':
      case 'agent':
        context.read<TicketsCubit>().intend(event: GetTicketsByAgentIntent());
        break;
      case 'mechanic':
        context.read<OrderCubit>().intend(
          event: GetOrdersByMechanicianIntend(),
        );
        break;
      case 'roadside_worker':
        break;
      case 'admin':
        context.read<RegisterCubit>().intend(GetAllUserIntend());
        context.read<OrderCubit>().intend(event: GetAllOrdersIntend());
        context.read<TicketsCubit>().intend(event: GetAllTicketsIntent());
        break;
      default:
        context.read<OrderCubit>().intend(event: GetOrdersByCustomerIntend());
    }
  }

  void _showLanguageSheet() {
    final currentCode = context.read<LocaleCubit>().state.languageCode;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppThemeDark.primaryColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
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
                Text(
                  context.tr('choose_language'),
                  style: AppFonts.sectionTitle(context),
                ),
                SizedBox(height: context.calcHeight(10)),
                _languageOption(
                  sheetContext,
                  'English',
                  'en',
                  '🇬🇧',
                  currentCode == 'en',
                ),
                _languageOption(
                  sheetContext,
                  'العربية',
                  'ar',
                  '🇪🇬',
                  currentCode == 'ar',
                ),
                SizedBox(height: context.calcHeight(10)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _languageOption(
    BuildContext sheetContext,
    String title,
    String code,
    String flag,
    bool isSelected,
  ) {
    return InkWell(
      onTap: () {
        context.read<LocaleCubit>().changeLanguage(code);
        Navigator.pop(sheetContext);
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
            automaticallyImplyLeading: false,

            backgroundColor: AppThemeDark.primaryColor,
            elevation: 0,
            pinned: true,
            expandedHeight: context.calcHeight(230),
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
                  if (_userRole.toLowerCase() != 'roadside_worker')
                    _buildStatsRow(context),
                  SizedBox(height: context.calcHeight(28)),
                  _buildSectionTitle(context, context.tr('account_info')),
                  SizedBox(height: context.calcHeight(12)),
                  _buildInfoCard(context, [
                    _InfoItemData(
                      icon: Icons.person_outline_rounded,
                      label: context.tr('full_name'),
                      value: _userName.isNotEmpty ? _userName : 'User',
                    ),
                    _InfoItemData(
                      icon: Icons.email_outlined,
                      label: context.tr('email_address'),
                      value: _userEmail.isNotEmpty ? _userEmail : 'Email',
                    ),
                    _InfoItemData(
                      icon: Icons.phone_outlined,
                      label: context.tr('phone_number'),
                      value: _userPhone.isNotEmpty ? _userPhone : 'Phone',
                    ),
                  ]),
                  SizedBox(height: context.calcHeight(28)),
                  _buildSectionTitle(context, context.tr('settings')),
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
                _userRole.toLowerCase() == 'roadside_worker'
                    ? 'Roadside Worker'
                    : _userRole,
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
        children: _buildRoleStats(context),
      ),
    );
  }

  List<Widget> _buildRoleStats(BuildContext context) {
    switch (_userRole.toLowerCase()) {
      case 'customer_service':
      case 'agent':
        return [
          _statItem(
            context,
            Icons.support_agent_rounded,
            'assigned tickets',
            _agentTicketCount(context),
          ),
        ];
      case 'mechanic':
        return [
          _statItem(
            context,
            Icons.build_circle_outlined,
            'assigned orders',
            _mechanicOrderCount(context),
          ),
        ];
      case 'admin':
        return [
          _statItem(
            context,
            Icons.people_outline,
            'users',
            _adminUserCount(context),
          ),
          _statItem(
            context,
            Icons.receipt_long_outlined,
            'orders',
            _adminOrderCount(context),
          ),
          _statItem(
            context,
            Icons.support_outlined,
            'tickets',
            _adminTicketCount(context),
          ),
        ];
      default:
        return [
          _statItem(
            context,
            Icons.receipt_long_outlined,
            'orders',
            _customerOrderCount(context),
          ),
        ];
    }
  }

  Widget _statItem(
    BuildContext context,
    IconData icon,
    String label,
    Widget count,
  ) {
    return Column(
      children: [
        Icon(icon, color: AppThemeDark.pink, size: context.calcWidth(22)),
        SizedBox(height: context.calcHeight(6)),
        count,
        SizedBox(height: context.calcHeight(2)),
        Text(
          label,
          style: AppFonts.captionText(
            context,
          ).copyWith(color: AppThemeDark.textColor),
        ),
      ],
    );
  }

  Widget _customerOrderCount(BuildContext context) {
    return BlocBuilder<OrderCubit, OrderCubitStates>(
      builder: (context, state) => Text(
        state is GetOrdersByCustomerSuccessState
            ? '${state.orders.length}'
            : '0',
        style: AppFonts.cardTitle(
          context,
        ).copyWith(color: AppThemeDark.textColor),
      ),
    );
  }

  Widget _mechanicOrderCount(BuildContext context) {
    return BlocBuilder<OrderCubit, OrderCubitStates>(
      builder: (context, state) => Text(
        state is GetOrdersByMechanicianSuccessState
            ? '${state.orders.length}'
            : '0',
        style: AppFonts.cardTitle(
          context,
        ).copyWith(color: AppThemeDark.textColor),
      ),
    );
  }

  Widget _agentTicketCount(BuildContext context) {
    return BlocBuilder<TicketsCubit, TicketsState>(
      builder: (context, state) => Text(
        state is GetTicketsByAgentSuccessState
            ? '${state.tickets.length}'
            : '0',
        style: AppFonts.cardTitle(
          context,
        ).copyWith(color: AppThemeDark.textColor),
      ),
    );
  }

  Widget _adminUserCount(BuildContext context) {
    return BlocBuilder<RegisterCubit, RegisterCubitStates>(
      builder: (context, state) => Text(
        state is GetAllUsersSuccess ? '${state.data?.length ?? 0}' : '0',
        style: AppFonts.cardTitle(
          context,
        ).copyWith(color: AppThemeDark.textColor),
      ),
    );
  }

  Widget _adminOrderCount(BuildContext context) {
    return BlocBuilder<OrderCubit, OrderCubitStates>(
      builder: (context, state) => Text(
        state is GetAllOrdersSuccessState ? '${state.orders.length}' : '0',
        style: AppFonts.cardTitle(
          context,
        ).copyWith(color: AppThemeDark.textColor),
      ),
    );
  }

  Widget _adminTicketCount(BuildContext context) {
    return BlocBuilder<TicketsCubit, TicketsState>(
      builder: (context, state) => Text(
        state is GetAllTicketsSuccessState ? '${state.tickets.length}' : '0',
        style: AppFonts.cardTitle(
          context,
        ).copyWith(color: AppThemeDark.textColor),
      ),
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
                            ).copyWith(color: AppThemeDark.textColor),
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
          BlocBuilder<LocaleCubit, Locale>(
            builder: (context, locale) {
              final isAr = locale.languageCode == 'ar';
              return _settingsTile(
                context,
                icon: Icons.language_rounded,
                title: context.tr('language'),
                subtitle: isAr ? 'العربية' : 'English',
                trailing: Icon(
                  Icons.chevron_right,
                  color: AppThemeDark.textColor.withOpacity(0.4),
                ),
                onTap: _showLanguageSheet,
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
            icon: Icons.notifications_none_rounded,
            title: context.tr('notifications'),
            subtitle: context.tr('manage_alerts'),
            trailing: Icon(
              Icons.chevron_right,
              color: AppThemeDark.textColor.withOpacity(0.4),
            ),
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
            title: context.tr('privacy_security'),
            subtitle: context.tr('password_permissions'),
            trailing: Icon(
              Icons.chevron_right,
              color: AppThemeDark.textColor.withOpacity(0.4),
            ),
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
                    ).copyWith(color: AppThemeDark.textColor),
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
            onPressed: isLoading ? null : _confirmLogout,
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
