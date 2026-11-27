import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view/personal_information_screen.dart';
import 'package:motory_project/features/roadside_assistance/presentation/models/roadside_chat_message.dart';
import 'package:motory_project/features/roadside_assistance/presentation/models/roadside_ui_models.dart';
import 'package:motory_project/features/roadside_assistance/presentation/view/roadside_chat_screen.dart';
import 'package:motory_project/features/roadside_assistance/presentation/widgets/roadside_chat_view.dart';
import 'package:motory_project/features/roadside_assistance/presentation/widgets/roadside_map_preview.dart';
import 'package:motory_project/features/roadside_assistance/presentation/widgets/roadside_page_shell.dart';
import 'package:motory_project/features/roadside_assistance/presentation/widgets/roadside_request_card.dart';
import 'package:motory_project/features/roadside_assistance/presentation/widgets/roadside_status_stepper.dart';

class RoadsideWorkerHomeScreen extends StatefulWidget {
  const RoadsideWorkerHomeScreen({super.key});

  @override
  State<RoadsideWorkerHomeScreen> createState() =>
      _RoadsideWorkerHomeScreenState();
}

class _RoadsideWorkerHomeScreenState extends State<RoadsideWorkerHomeScreen> {
  int _selectedTab = 0;
  bool _isOnline = true;
  final _worker = RoadsideDemoData.workers[0];
  final _currentTask = RoadsideDemoData.requests[1];
  final _queuedTask = RoadsideDemoData.requests[0];
  final _completedTask = RoadsideDemoData.requests[2];
  late final List<RoadsideChatMessage> _adminMessages = roadsideDemoChat(
    sender: 'Admin: stay available while the task is active.',
    greeting: 'Admin: assignment details are ready.',
  );

  @override
  Widget build(BuildContext context) {
    final title = switch (_selectedTab) {
      0 => 'Tasks',
      1 => 'Admin chat',
      _ => 'Profile',
    };

    return RoadsidePageShell(
      title: title,
      subtitle: _selectedTab == 0 ? 'Worker workspace' : null,
      actions: _selectedTab == 0
          ? [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 16),
                child: Row(
                  children: [
                    Text(
                      _isOnline ? 'Online' : 'Offline',
                      style: TextStyle(
                        color: _isOnline
                            ? AppThemeDark.greenColor
                            : AppThemeDark.textColor.withValues(alpha: 0.6),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Switch.adaptive(
                      value: _isOnline,
                      activeTrackColor: AppThemeDark.focusAndButtonColor,
                      onChanged: (value) => setState(() => _isOnline = value),
                    ),
                  ],
                ),
              ),
            ]
          : const [],
      body: IndexedStack(
        index: _selectedTab,
        children: [
          _buildTasksTab(),
          RoadsideChatView(
            messages: _adminMessages,
            quickReplies: const ['On my way', 'Need help'],
            onQuickReply: _addAdminMessage,
            onSend: _addAdminMessage,
          ),
          const PersonalInformationScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        backgroundColor: AppThemeDark.itemColor,
        indicatorColor: AppThemeDark.focusAndButtonColor.withValues(
          alpha: 0.18,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment_rounded),
            label: 'Tasks',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            label: 'Admin chat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildTasksTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _WorkerGreetingCard(
          online: _isOnline,
          onOpenTask: () => _openTask(_currentTask),
          task: _currentTask,
          workerName: _worker.name,
        ),
        const SizedBox(height: 22),
        _SectionTitle(title: 'Assigned by admin'),
        const SizedBox(height: 10),
        RoadsideRequestCard(
          vehicle: _queuedTask.vehicle,
          problem: _queuedTask.problem,
          location: _queuedTask.location,
          status: 'Assigned',
          price: _queuedTask.price,
          requestNumber: '#${_queuedTask.id}',
          onTap: () => _openTask(_queuedTask),
        ),
        const SizedBox(height: 22),
        _SectionTitle(title: 'Completed'),
        const SizedBox(height: 10),
        RoadsideRequestCard(
          vehicle: _completedTask.vehicle,
          problem: _completedTask.problem,
          location: _completedTask.location,
          status: 'Finished',
          price: _completedTask.price,
          requestNumber: '#${_completedTask.id}',
        ),
      ],
    );
  }

  void _openTask(RoadsideUiRequest request) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RoadsideWorkerActiveTaskScreen(request: request),
      ),
    );
  }

  void _addAdminMessage(String message) {
    setState(() {
      _adminMessages.add(
        RoadsideChatMessage(
          text: message,
          isMine: true,
          timestamp: DateTime.now(),
        ),
      );
    });
  }
}

class RoadsideWorkerActiveTaskScreen extends StatefulWidget {
  const RoadsideWorkerActiveTaskScreen({super.key, required this.request});

  final RoadsideUiRequest request;

  @override
  State<RoadsideWorkerActiveTaskScreen> createState() =>
      _RoadsideWorkerActiveTaskScreenState();
}

class _RoadsideWorkerActiveTaskScreenState
    extends State<RoadsideWorkerActiveTaskScreen> {
  late int _currentStep = widget.request.progress.clamp(0, 4);

  List<String> get _steps => widget.request.isTowTask
      ? const [
          'Order received',
          'On the way',
          'Arrived',
          'Taking to workshop',
          'Finished',
        ]
      : const [
          'Order received',
          'On the way',
          'Arrived',
          'Working on it',
          'Finished',
        ];

  @override
  Widget build(BuildContext context) {
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final isFinished = _currentStep == _steps.length - 1;
    final nextStatus = isFinished ? 'Finished' : _steps[_currentStep + 1];

    return RoadsidePageShell(
      title: 'Active task',
      subtitle: '#${widget.request.id}',
      showBackButton: true,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RoadsideMapPreview(
            height: 190,
            label: isArabic ? 'المسار إلى العميل' : 'Route to customer',
          ),
          const SizedBox(height: 14),
          _ContactCard(
            title: widget.request.customerName,
            subtitle: widget.request.location,
            onChat: () => _openChat(
              context,
              title: widget.request.customerName,
              sender: 'Customer: I am waiting by the roadside.',
              greeting: 'Customer: Please let me know when you arrive.',
            ),
            onCall: () => _showUiOnlyMessage(context, 'Call customer'),
          ),
          const SizedBox(height: 14),
          _VehicleProblemCard(request: widget.request),
          const SizedBox(height: 16),
          RoadsideStatusStepper(
            steps: _steps,
            currentStep: _currentStep,
            isVertical: true,
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: isFinished
                  ? null
                  : () => setState(() => _currentStep++),
              style: FilledButton.styleFrom(
                backgroundColor: AppThemeDark.focusAndButtonColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                isFinished
                    ? 'Task finished'
                    : (isArabic ? 'تحديث الحالة: $nextStatus' : nextStatus),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _openChat(
                  context,
                  title: 'Admin',
                  sender: 'Admin: contact me if you need help.',
                  greeting: 'Admin: let me know when you arrive.',
                ),
                icon: const Icon(Icons.chat_outlined),
                label: const Text('Chat with admin'),
              ),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        RoadsideWorkerReportScreen(request: widget.request),
                  ),
                ),
                icon: const Icon(Icons.flag_outlined),
                label: const Text('Report a problem'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _EmergencyCallCard(
            onPressed: () => _showUiOnlyMessage(
              context,
              'Emergency call and admin alert are UI placeholders.',
            ),
          ),
        ],
      ),
    );
  }

  void _openChat(
    BuildContext context, {
    required String title,
    required String sender,
    required String greeting,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RoadsideChatScreen(
          title: title,
          subtitle: 'Request #${widget.request.id}',
          initialMessages: roadsideDemoChat(sender: sender, greeting: greeting),
          quickReplies: const ['On my way', 'I have arrived'],
        ),
      ),
    );
  }
}

class RoadsideWorkerReportScreen extends StatefulWidget {
  const RoadsideWorkerReportScreen({super.key, required this.request});

  final RoadsideUiRequest request;

  @override
  State<RoadsideWorkerReportScreen> createState() =>
      _RoadsideWorkerReportScreenState();
}

class _RoadsideWorkerReportScreenState
    extends State<RoadsideWorkerReportScreen> {
  final _detailsController = TextEditingController();
  String? _selectedReason;
  String? _priceChange;
  bool _photoAttached = false;

  static const _reasons = [
    'Customer not responding',
    'Wrong location',
    'Needs a bigger truck',
    'Equipment issue',
    'My vehicle broke down',
    'Safety concern',
    'Other',
  ];

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RoadsidePageShell(
      title: 'Report a problem',
      subtitle: 'Request #${widget.request.id}',
      showBackButton: true,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Tell admin what happened. They will help you resolve it.',
            style: TextStyle(
              color: AppThemeDark.textColor.withValues(alpha: 0.68),
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _reasons.map((reason) {
              final selected = _selectedReason == reason;
              return ChoiceChip(
                label: Text(reason),
                selected: selected,
                onSelected: (_) => setState(() => _selectedReason = reason),
                selectedColor: AppThemeDark.focusAndButtonColor,
                backgroundColor: AppThemeDark.itemColor,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : AppThemeDark.textColor,
                  fontSize: 12,
                ),
                side: BorderSide.none,
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _detailsController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'What is happening?',
              filled: true,
              fillColor: AppThemeDark.itemColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => setState(() => _photoAttached = !_photoAttached),
            icon: Icon(
              _photoAttached ? Icons.check_circle_outline : Icons.add_a_photo,
            ),
            label: Text(_photoAttached ? 'Photo attached' : 'Attach photo'),
          ),
          if (_priceChange != null) ...[
            const SizedBox(height: 10),
            _InfoCard(
              icon: Icons.payments_outlined,
              title: 'Price change requested',
              value: _priceChange!,
            ),
          ],
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _requestPriceChange,
            icon: const Icon(Icons.currency_exchange),
            label: const Text('Request price change'),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: _submitReport,
              style: FilledButton.styleFrom(
                backgroundColor: AppThemeDark.focusAndButtonColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Send to admin'),
            ),
          ),
          const SizedBox(height: 20),
          _EmergencyCallCard(
            onPressed: () => _showUiOnlyMessage(
              context,
              'Emergency call and admin alert are UI placeholders.',
            ),
          ),
        ],
      ),
    );
  }

  void _requestPriceChange() {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppThemeDark.itemColor,
        title: const Text('Request price change'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.text,
          decoration: const InputDecoration(
            labelText: 'New price',
            hintText: 'Enter the requested price',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              setState(() => _priceChange = controller.text.trim());
              Navigator.pop(dialogContext);
            },
            child: const Text('Send request'),
          ),
        ],
      ),
    );
  }

  void _submitReport() {
    if (_selectedReason == null) {
      _showUiOnlyMessage(context, 'Select a reason before sending.');
      return;
    }
    _showUiOnlyMessage(context, 'Problem report sent to admin (UI preview).');
  }
}

class _WorkerGreetingCard extends StatelessWidget {
  const _WorkerGreetingCard({
    required this.online,
    required this.task,
    required this.workerName,
    required this.onOpenTask,
  });

  final bool online;
  final RoadsideUiRequest task;
  final String workerName;
  final VoidCallback onOpenTask;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppThemeDark.focusAndButtonColor.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hi, ${workerName.split(' ').first}',
            style: TextStyle(
              color: AppThemeDark.textColor,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            online
                ? 'You are available for assigned tasks.'
                : 'You are offline.',
            style: TextStyle(
              color: AppThemeDark.textColor.withValues(alpha: 0.62),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '${task.problem} · ${task.vehicle}',
            style: TextStyle(color: AppThemeDark.textColor, fontSize: 13),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onOpenTask,
              style: FilledButton.styleFrom(
                backgroundColor: AppThemeDark.focusAndButtonColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Open task'),
            ),
          ),
        ],
      ),
    );
  }
}

class _VehicleProblemCard extends StatelessWidget {
  const _VehicleProblemCard({required this.request});

  final RoadsideUiRequest request;

  @override
  Widget build(BuildContext context) {
    return _InfoCard(
      icon: Icons.directions_car_outlined,
      title: request.vehicle,
      value: '${request.problem} · ${request.location}',
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.title,
    required this.subtitle,
    required this.onChat,
    required this.onCall,
  });

  final String title;
  final String subtitle;
  final VoidCallback onChat;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppThemeDark.focusAndButtonColor.withValues(
              alpha: 0.16,
            ),
            child: Icon(Icons.person, color: AppThemeDark.focusAndButtonColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppThemeDark.textColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: AppThemeDark.textColor.withValues(alpha: 0.58),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(onPressed: onChat, icon: const Icon(Icons.chat_outlined)),
          IconButton(onPressed: onCall, icon: const Icon(Icons.call_outlined)),
        ],
      ),
    );
  }
}

class _EmergencyCallCard extends StatelessWidget {
  const _EmergencyCallCard({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppThemeDark.redColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppThemeDark.redColor.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: AppThemeDark.redColor),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'In danger or injured?',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          FilledButton.icon(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: AppThemeDark.redColor,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.call, size: 16),
            label: const Text('Emergency'),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppThemeDark.focusAndButtonColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppThemeDark.textColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: AppThemeDark.textColor.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        color: AppThemeDark.textColor,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

void _showUiOnlyMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
