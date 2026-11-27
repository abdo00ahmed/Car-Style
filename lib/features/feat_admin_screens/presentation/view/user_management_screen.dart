import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/constant/user_roles.dart';
import 'package:motory_project/core/extension/responsive_extension.dart';
import 'package:motory_project/features/register_feature/data/DTO/register_dto.dart';
import 'package:motory_project/features/register_feature/domain/Entity/register_user_entity.dart';
import 'package:motory_project/features/register_feature/presentation/view_model/register_cubit.dart';
import 'package:motory_project/features/register_feature/presentation/view_model/register_cubit_states.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/widget/user_management/user_management_add_user_fields.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/widget/user_management/user_management_filter_bar.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/widget/user_management/user_management_user_card.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final List<String> roleFilters = [
    'All',
    UserRoles.admin,
    UserRoles.mechanic,
    UserRoles.customer,
    UserRoles.customerService,
    UserRoles.roadsideWorker,
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<RegisterCubit>().intend(GetAllUserIntend());
    });
  }

  String roleLabel(String role) {
    switch (role) {
      case UserRoles.admin:
        return 'Admin';
      case UserRoles.mechanic:
        return 'Mechanic';
      case UserRoles.customer:
        return 'Customer';
      case UserRoles.customerService:
        return 'Customer Service';
      case UserRoles.roadsideWorker:
        return 'Roadside Worker';
      default:
        return role;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegisterCubit, RegisterCubitStates>(
      listener: (context, state) {
        if (state is RegisterCubitSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('User added successfully'),
              backgroundColor: AppThemeDark.greenColor,
            ),
          );
        } else if (state is UpdateRoleSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Role updated successfully'),
              backgroundColor: AppThemeDark.greenColor,
            ),
          );
        } else if (state is UserActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppThemeDark.greenColor,
            ),
          );
        } else if (state is RegisterCubitError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      builder: (context, state) {
        final cubit = context.watch<RegisterCubit>();
        final visibleUsers = cubit.users;

        return Scaffold(
          backgroundColor: AppThemeDark.primaryColor,
          appBar: AppBar(
            backgroundColor: AppThemeDark.primaryColor,
            elevation: 0,
            title: Text(
              'User Management',
              style: TextStyle(
                color: AppThemeDark.textColor,
                fontSize: context.fontLarge,
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              Padding(
                padding: EdgeInsets.only(right: context.paddingMedium),
                child: Center(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppThemeDark.focusAndButtonColor,
                    ),
                    onPressed: () {
                      _showAddUserDialog(context);
                    },
                    child: Text(
                      '+ Add User',
                      style: TextStyle(
                        color: AppThemeDark.textColor,
                        fontSize: context.fontSmall,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: state is RegisterCubitLoading && cubit.users.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.all(context.paddingMedium),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        UserManagementFilterBar(
                          roles: roleFilters,
                          selectedRole: cubit.currentFilter,
                          roleLabel: roleLabel,
                          onRoleSelected: (role) {
                            if (role == 'All') {
                              context.read<RegisterCubit>().intend(
                                GetAllUserIntend(),
                              );
                            } else {
                              context.read<RegisterCubit>().intend(
                                GetUserByRoleIntend(),
                                role: role,
                              );
                            }
                          },
                        ),
                        SizedBox(height: context.paddingMedium),
                        // Users List
                        visibleUsers.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    top: context.paddingMedium * 4,
                                  ),
                                  child: Text(
                                    'No users found',
                                    style: TextStyle(
                                      color: AppThemeDark.textColor,
                                      fontSize: context.fontMedium,
                                    ),
                                  ),
                                ),
                              )
                            : ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: visibleUsers.length,
                                itemBuilder: (context, index) {
                                  final user = visibleUsers[index];
                                  return UserManagementUserCard(
                                    user: user,
                                    roleLabel: roleLabel,
                                    onToggleAdmin: () =>
                                        _toggleAdminRole(context, user),
                                    onToggleRoadsideWorker: () =>
                                        _toggleRoadsideWorkerRole(
                                          context,
                                          user,
                                        ),
                                    onToggleBan: () =>
                                        _toggleBanUser(context, user),
                                    onDelete: () => _deleteUser(context, user),
                                  );
                                },
                              ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }

  void _toggleBanUser(BuildContext context, RegisterUserEntity user) {
    if (user.isBaned) {
      _showUserActionDialog(
        context,
        user,
        title: 'Unban User',
        message: 'Allow ${user.userName} to use the application again?',
        confirmLabel: 'Unban',
        onConfirmed: () => context.read<RegisterCubit>().intend(
          UpdateBanIntend(),
          id: user.id,
          banReason: '',
        ),
      );
      return;
    }

    final reasonController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppThemeDark.primaryColor,
        title: Text(
          'Ban ${user.userName}',
          style: TextStyle(color: AppThemeDark.textColor),
        ),
        content: TextField(
          controller: reasonController,
          maxLines: 4,
          autofocus: true,
          style: TextStyle(color: AppThemeDark.textColor),
          decoration: InputDecoration(
            hintText: 'Explain the reason for the ban',
            hintStyle: TextStyle(
              color: AppThemeDark.textColor.withOpacity(0.6),
            ),
            filled: true,
            fillColor: AppThemeDark.itemColor,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppThemeDark.textColor),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final reason = reasonController.text.trim();
              if (reason.isEmpty) return;
              FocusScope.of(dialogContext).unfocus();
              Navigator.pop(dialogContext);
              context.read<RegisterCubit>().intend(
                UpdateBanIntend(),
                id: user.id,
                banReason: reason,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppThemeDark.redColor,
            ),
            child: const Text('Ban'),
          ),
        ],
      ),
    ).then((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        reasonController.dispose();
      });
    });
  }

  void _deleteUser(BuildContext context, RegisterUserEntity user) {
    _showUserActionDialog(
      context,
      user,
      title: 'Delete User',
      message: 'Remove ${user.userName} from this list?',
      confirmLabel: 'Delete',
      onConfirmed: () =>
          context.read<RegisterCubit>().intend(DeleteUserIntend(), id: user.id),
    );
  }

  void _showUserActionDialog(
    BuildContext context,
    RegisterUserEntity user, {
    required String title,
    required String message,
    required String confirmLabel,
    required VoidCallback onConfirmed,
  }) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppThemeDark.primaryColor,
          title: Text(title, style: TextStyle(color: AppThemeDark.textColor)),
          content: Text(
            message,
            style: TextStyle(color: AppThemeDark.textColor.withOpacity(0.7)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: TextStyle(color: AppThemeDark.textColor),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppThemeDark.redColor,
              ),
              onPressed: () {
                Navigator.pop(dialogContext);
                onConfirmed();
              },
              child: Text(confirmLabel),
            ),
          ],
        );
      },
    );
  }

  void _toggleAdminRole(BuildContext context, RegisterUserEntity user) {
    final isAdmin = user.role == UserRoles.admin;
    _confirmRoleChange(
      context,
      user,
      newRole: isAdmin ? UserRoles.customer : UserRoles.admin,
      title: isAdmin ? 'Remove Admin Role' : 'Make Admin',
      message: isAdmin
          ? 'Are you sure you want to remove admin rights from ${user.userName}?'
          : 'Are you sure you want to make ${user.userName} an admin?',
      confirmColor: isAdmin ? AppThemeDark.redColor : AppThemeDark.pink,
    );
  }

  void _toggleRoadsideWorkerRole(
    BuildContext context,
    RegisterUserEntity user,
  ) {
    final isRoadsideWorker = user.role == UserRoles.roadsideWorker;
    _confirmRoleChange(
      context,
      user,
      newRole: isRoadsideWorker ? UserRoles.customer : UserRoles.roadsideWorker,
      title: isRoadsideWorker
          ? 'Remove Roadside Worker Role'
          : 'Make Roadside Worker',
      message: isRoadsideWorker
          ? 'Remove the roadside worker role from ${user.userName}?'
          : 'Assign the roadside worker role to ${user.userName}?',
      confirmColor: isRoadsideWorker
          ? AppThemeDark.redColor
          : AppThemeDark.focusAndButtonColor,
    );
  }

  void _confirmRoleChange(
    BuildContext context,
    RegisterUserEntity user, {
    required String newRole,
    required String title,
    required String message,
    required Color confirmColor,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppThemeDark.primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: AppThemeDark.pink.withOpacity(0.18),
              width: 1,
            ),
          ),
          title: Text(
            title,
            style: TextStyle(
              color: AppThemeDark.textColor,
              fontSize: context.fontMedium,
            ),
          ),
          content: Text(
            message,
            style: TextStyle(
              color: AppThemeDark.textColor.withOpacity(0.7),
              fontSize: context.fontSmall,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: AppThemeDark.textColor.withOpacity(0.7),
                  fontSize: context.fontSmall,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: confirmColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.pop(dialogContext);
                context.read<RegisterCubit>().intend(
                  UpdateRoleIntend(),
                  role: newRole,
                  id: user.id,
                );
              },
              child: Text(
                'Confirm',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: context.fontSmall,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showAddUserDialog(BuildContext context) {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    String selectedRole = UserRoles.mechanic;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              backgroundColor: AppThemeDark.primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: AppThemeDark.pink.withOpacity(0.18),
                  width: 1,
                ),
              ),
              title: Text(
                'Add New User',
                style: TextStyle(
                  color: AppThemeDark.textColor,
                  fontSize: context.fontMedium,
                ),
              ),
              content: SingleChildScrollView(
                child: UserManagementAddUserFields(
                  nameController: nameController,
                  emailController: emailController,
                  passwordController: passwordController,
                  selectedRole: selectedRole,
                  onRoleChanged: (value) {
                    setDialogState(() {
                      selectedRole = value;
                    });
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      color: AppThemeDark.textColor.withOpacity(0.7),
                      fontSize: context.fontSmall,
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppThemeDark.pink,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    if (nameController.text.isNotEmpty &&
                        emailController.text.isNotEmpty &&
                        passwordController.text.isNotEmpty) {
                      Navigator.pop(dialogContext);
                      context.read<RegisterCubit>().intend(
                        RegisterIntend(),
                        dto: RegisterUserDTO(
                          id: '',
                          email: emailController.text,
                          password: passwordController.text,
                          userName: nameController.text,
                          role: selectedRole,
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please fill all fields'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  child: Text(
                    'Add User',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: context.fontSmall,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
