import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/constant/user_roles.dart';

class RoadsideRoleRouteGuard extends StatefulWidget {
  const RoadsideRoleRouteGuard({
    super.key,
    required this.requiredRole,
    required this.child,
  });

  final String requiredRole;
  final Widget child;

  @override
  State<RoadsideRoleRouteGuard> createState() => _RoadsideRoleRouteGuardState();
}

class _RoadsideRoleRouteGuardState extends State<RoadsideRoleRouteGuard> {
  late Future<String> _roleFuture;

  @override
  void initState() {
    super.initState();
    _roleFuture = _loadRole();
  }

  Future<String> _loadRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('No signed-in user.');

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) {
      throw StateError('User profile not found.');
    }

    return UserRoles.normalize(data['role']);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _roleFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            backgroundColor: AppThemeDark.primaryColor,
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return _AccessDeniedScreen(
            message: snapshot.error.toString(),
            onRetry: () => setState(() => _roleFuture = _loadRole()),
          );
        }

        final role = snapshot.data;
        if (role == widget.requiredRole) return widget.child;

        return _AccessDeniedScreen(
          message: Directionality.of(context) == TextDirection.rtl
              ? 'ليس لديك صلاحية لفتح هذه الصفحة.'
              : 'Your account does not have access to this page.',
          onRetry: () => Navigator.of(
            context,
          ).pushReplacementNamed(UserRoles.homeRouteFor(role)),
        );
      },
    );
  }
}

class _AccessDeniedScreen extends StatelessWidget {
  const _AccessDeniedScreen({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeDark.primaryColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 44,
                color: AppThemeDark.focusAndButtonColor,
              ),
              const SizedBox(height: 14),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppThemeDark.textColor),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: onRetry,
                style: FilledButton.styleFrom(
                  backgroundColor: AppThemeDark.focusAndButtonColor,
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  Directionality.of(context) == TextDirection.rtl
                      ? 'العودة'
                      : 'Continue',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
