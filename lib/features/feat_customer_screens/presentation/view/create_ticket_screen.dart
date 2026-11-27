import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/features/feat_customer_service_screens/data/tickets_dto/tickets_dto.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/tickets_entity/tickets_entity.dart';
import 'package:motory_project/features/feat_customer_service_screens/presentation/model_view/tickets_cubit.dart';
import 'package:motory_project/features/feat_customer_service_screens/presentation/model_view/tickets_cubit_states.dart';

class CreateTicketScreen extends StatefulWidget {
  const CreateTicketScreen({super.key});

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedCategory = 'Order Issue';

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TicketsCubit, TicketsState>(
      listener: (context, state) {
        if (state is AddTicketSuccessState) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ticket created successfully')),
          );
        } else if (state is TicketsError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Scaffold(
        backgroundColor: AppThemeDark.primaryColor,
        appBar: AppBar(title: const Text('Create Ticket')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Issue Title'),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(labelText: 'Category'),
                items: const [
                  DropdownMenuItem(
                    value: 'Order Issue',
                    child: Text('Order Issue'),
                  ),
                  DropdownMenuItem(value: 'Payment', child: Text('Payment')),
                  DropdownMenuItem(
                    value: 'Technical',
                    child: Text('Technical'),
                  ),
                  DropdownMenuItem(value: 'Other', child: Text('Other')),
                ],
                onChanged: (value) =>
                    setState(() => _selectedCategory = value ?? 'Other'),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _descriptionController,
                minLines: 4,
                maxLines: 6,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppThemeDark.pink,
                  ),
                  onPressed: () async {
                    final ticketsCubit = context.read<TicketsCubit>();
                    if (_titleController.text.trim().isEmpty ||
                        _descriptionController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please fill all fields')),
                      );
                      return;
                    }

                    await ticketsCubit.intend(
                      event: AddTicketIntent(),
                      dto: TicketsDto(
                        agent: '',
                        opendAt: DateTime.now(),
                        closedAt: null,
                        customer: 'Layla Al Mansoori',
                        desc: _descriptionController.text.trim(),
                        title: _titleController.text.trim(),

                        priority: 'Medium',
                        status: TicketStatus.waitingForAgent,
                        type: _selectedCategory,
                        messages: [],
                      ),
                    );
                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                  child: BlocBuilder<TicketsCubit, TicketsState>(
                    builder: (BuildContext context, TicketsState state) {
                      if (state is TicketsLoading) {
                        return const CircularProgressIndicator(
                          color: Colors.white,
                        );
                      }
                      return const Text('Submit Ticket');
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
