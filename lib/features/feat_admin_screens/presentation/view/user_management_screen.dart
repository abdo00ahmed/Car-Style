import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/extension/responsive_extension.dart';
import 'package:motory_project/features/register_feature/data/DTO/register_dto.dart';
import 'package:motory_project/features/register_feature/domain/Entity/register_user_entity.dart';
import 'package:motory_project/features/register_feature/presentation/view_model/register_cubit.dart';
import 'package:motory_project/features/register_feature/presentation/view_model/register_cubit_states.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final List<String> roleFilters = ['All', 'admin', 'mechanic', 'customer'];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<RegisterCubit>().intend(GetAllUserIntend());
    });
  }

  String roleLabel(String role) {
    switch (role) {
      case 'admin':
        return 'Admin';
      case 'mechanic':
        return 'Mechanic';
      case 'customer':
        return 'Customer';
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
        } else if (state is RegisterCubitError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      builder: (context, state) {
        final cubit = context.watch<RegisterCubit>();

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
                        // Role Filter
                        SizedBox(
                          height: 50,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: roleFilters.length,
                            itemBuilder: (context, index) {
                              final role = roleFilters[index];
                              final isSelected = cubit.currentFilter == role;
                              return Padding(
                                padding: EdgeInsets.only(
                                  right: context.paddingSmall,
                                ),
                                child: FilterChip(
                                  label: Text(
                                    role == 'All' ? 'All' : roleLabel(role),
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : AppThemeDark.textColor,
                                      fontSize: context.fontSmall,
                                    ),
                                  ),
                                  backgroundColor: isSelected
                                      ? AppThemeDark.pink
                                      : AppThemeDark.itemColor,
                                  onSelected: (_) {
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
                              );
                            },
                          ),
                        ),
                        SizedBox(height: context.paddingMedium),
                        // Users List
                        cubit.users.isEmpty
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
                                itemCount: cubit.users.length,
                                itemBuilder: (context, index) {
                                  return _buildUserCard(
                                    context,
                                    cubit.users[index],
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

  Widget _buildUserCard(BuildContext context, RegisterUserEntity user) {
    return Container(
      margin: EdgeInsets.only(bottom: context.paddingMedium),
      padding: EdgeInsets.all(context.paddingMedium),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppThemeDark.pink.withOpacity(0.18),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.userName,
                      style: TextStyle(
                        color: AppThemeDark.textColor,
                        fontSize: context.fontMedium,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: context.paddingSmall / 2),
                    Text(
                      user.email,
                      style: TextStyle(
                        color: AppThemeDark.textColor.withOpacity(0.7),
                        fontSize: context.fontSmall,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.paddingSmall,
                  vertical: context.paddingSmall / 2,
                ),
                decoration: BoxDecoration(
                  color: user.role == 'admin'
                      ? AppThemeDark.pink
                      : AppThemeDark.focusAndButtonColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  roleLabel(user.role),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: context.fontSmall,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: context.paddingMedium),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: user.role == 'admin'
                          ? AppThemeDark.redColor
                          : AppThemeDark.pink,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      _toggleAdminRole(context, user);
                    },
                    child: Text(
                      user.role == 'admin' ? 'Remove Admin' : 'Make Admin',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: context.fontSmall,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _toggleAdminRole(BuildContext context, RegisterUserEntity user) {
    final newRole = user.role == 'admin' ? 'customer' : 'admin';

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
            user.role == 'admin' ? 'Remove Admin Role' : 'Make Admin',
            style: TextStyle(
              color: AppThemeDark.textColor,
              fontSize: context.fontMedium,
            ),
          ),
          content: Text(
            user.role == 'admin'
                ? 'Are you sure you want to remove admin rights from ${user.userName}?'
                : 'Are you sure you want to make ${user.userName} an admin?',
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
                  color: Colors.grey,
                  fontSize: context.fontSmall,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: user.role == 'admin'
                    ? AppThemeDark.redColor
                    : AppThemeDark.pink,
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
    String selectedRole = 'mechanic';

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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: context.fontSmall,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Full Name',
                        hintStyle: TextStyle(
                          color: AppThemeDark.textColor.withOpacity(0.65),
                          fontSize: context.fontSmall,
                        ),
                        filled: true,
                        fillColor: AppThemeDark.itemColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: AppThemeDark.pink.withOpacity(0.18),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: AppThemeDark.pink.withOpacity(0.18),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppThemeDark.pink),
                        ),
                      ),
                    ),
                    SizedBox(height: context.paddingMedium),
                    TextField(
                      controller: emailController,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: context.fontSmall,
                      ),
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: 'Email Address',
                        hintStyle: TextStyle(
                          color: Colors.grey,
                          fontSize: context.fontSmall,
                        ),
                        filled: true,
                        fillColor: const Color(0xFF0A0A18),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFF2A2A4A),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFF2A2A4A),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFF4F6EF7),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: context.paddingMedium),
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: context.fontSmall,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Password',
                        hintStyle: TextStyle(
                          color: Colors.grey,
                          fontSize: context.fontSmall,
                        ),
                        filled: true,
                        fillColor: const Color(0xFF0A0A18),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFF2A2A4A),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFF2A2A4A),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFF4F6EF7),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: context.paddingMedium),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.paddingSmall,
                      ),
                      decoration: BoxDecoration(
                        color: AppThemeDark.itemColor,
                        border: Border.all(
                          color: AppThemeDark.pink.withOpacity(0.18),
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButton<String>(
                        value: selectedRole,
                        dropdownColor: AppThemeDark.secondaryColor,
                        isExpanded: true,
                        underline: const SizedBox(),
                        style: TextStyle(
                          color: AppThemeDark.textColor,
                          fontSize: context.fontSmall,
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'mechanic',
                            child: Text('Mechanic'),
                          ),
                          DropdownMenuItem(
                            value: 'admin',
                            child: Text('Admin'),
                          ),
                          DropdownMenuItem(
                            value: 'customer',
                            child: Text('Customer'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() {
                              selectedRole = value;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      color: Colors.grey,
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
