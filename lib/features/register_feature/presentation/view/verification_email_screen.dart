import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/features/feat_authentication/presentation/view_model/login_cubit.dart';
import 'package:motory_project/features/feat_authentication/presentation/view_model/login_cubit_states.dart';
import 'package:motory_project/features/register_feature/presentation/view_model/register_cubit.dart';
import 'package:motory_project/features/register_feature/presentation/view_model/register_cubit_states.dart';

class VerificationEmailScreen extends StatefulWidget {
  const VerificationEmailScreen({super.key, required this.email});

  final String email;

  @override
  State<VerificationEmailScreen> createState() =>
      _VerificationEmailScreenState();
}

class _VerificationEmailScreenState extends State<VerificationEmailScreen> {
  bool _isConfirming = false;
  bool _isResending = false;

  bool get _isBusy => _isConfirming || _isResending;

  Future<void> _confirmEmail() async {
    setState(() => _isConfirming = true);
    final result = await context.read<LoginCupit>().intend(
      ConfirmEmailIntend(),
      widget.email,
      '',
    );
    if (!mounted) return;

    setState(() => _isConfirming = false);
    if (result == 'email_confirmed') {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    final state = context.read<LoginCupit>().state;
    final message = state is LoginError<String>
        ? state.message
        : 'Email not verified yet. Open the link in your inbox and try again.';
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _resendVerificationEmail() async {
    setState(() => _isResending = true);
    await context.read<RegisterCubit>().sendVerificationEmail();
    if (mounted) setState(() => _isResending = false);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RegisterCubit, RegisterCubitStates>(
      listener: (context, state) {
        if (state is UserActionSuccess &&
            (state.message == 'Verification email sent' ||
                state.message == 'Failed to send email')) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        } else if (state is RegisterCubitError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Scaffold(
        backgroundColor: AppThemeDark.primaryColor,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildMailIcon(),
                    const SizedBox(height: 32),
                    Text(
                      'Check your email',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppThemeDark.textColor,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'We sent a verification link to',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppThemeDark.textColor.withValues(alpha: 0.72),
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.email,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppThemeDark.pink,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Open the link in your inbox to verify your account. '
                      'If you can’t find it, check your spam folder.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppThemeDark.textColor.withValues(alpha: 0.62),
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 36),
                    _buildConfirmButton(),
                    const SizedBox(height: 14),
                    _buildResendButton(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMailIcon() {
    return Container(
      width: 104,
      height: 104,
      decoration: BoxDecoration(
        color: AppThemeDark.pink.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.mark_email_read_outlined,
        size: 52,
        color: AppThemeDark.pink,
      ),
    );
  }

  Widget _buildConfirmButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _isBusy ? null : _confirmEmail,
        icon: _isConfirming
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.check_circle_outline),
        label: Text(
          _isConfirming ? 'Checking verification...' : "I've verified my email",
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppThemeDark.pink,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  Widget _buildResendButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _isBusy ? null : _resendVerificationEmail,
        icon: _isResending
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppThemeDark.pink,
                ),
              )
            : const Icon(Icons.refresh),
        label: Text(
          _isResending ? 'Sending link...' : "I haven't received a link",
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppThemeDark.textColor,
          side: BorderSide(
            color: AppThemeDark.textColor.withValues(alpha: 0.2),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
