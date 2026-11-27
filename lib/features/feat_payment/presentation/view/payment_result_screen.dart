import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/features/feat_payment/presentation/view_model/payment_cubit.dart';
import 'package:motory_project/features/feat_payment/presentation/view_model/payment_cubit_states.dart';

class PaymentResultScreen extends StatefulWidget {
  final String? orderId;
  const PaymentResultScreen({super.key, this.orderId});

  @override
  State<PaymentResultScreen> createState() => _PaymentResultScreenState();
}

class _PaymentResultScreenState extends State<PaymentResultScreen> {
  initState() {
    super.initState();
    final paymentCubit = context.read<PaymentCubit>();
    paymentCubit.intent(
      intent: CheckStatusIntent(),
      orderId: widget.orderId ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment status')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BlocBuilder<PaymentCubit, PaymentCubitStates>(
                builder: (BuildContext context, PaymentCubitStates state) {
                  if (state is PaymentLoading) {
                    return PaymentPendingState();
                  } else if (state is PaymentCubitSuccess) {
                    return const PaymentSuccessState();
                  } else if (state is PaymentCubitError) {
                    return const PaymentFailedState();
                  } else {
                    return const PaymentPendingState();
                  }
                },
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: const Text('Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PaymentSuccessState extends StatelessWidget {
  const PaymentSuccessState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.check_circle, color: Colors.green, size: 48),
        SizedBox(height: 16),
        Text('Payment successful.', textAlign: TextAlign.center),
      ],
    );
  }
}

class PaymentFailedState extends StatelessWidget {
  const PaymentFailedState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.error, color: Colors.red, size: 48),
        SizedBox(height: 16),
        Text('Payment failed. Please try again.', textAlign: TextAlign.center),
      ],
    );
  }
}

class PaymentPendingState extends StatelessWidget {
  const PaymentPendingState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.hourglass_top, size: 48),
        SizedBox(height: 16),
        Text(
          'You have returned from checkout. Check your orders for the latest payment status.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
