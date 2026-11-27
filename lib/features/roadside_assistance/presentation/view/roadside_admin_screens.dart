import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/features/roadside_assistance/presentation/models/roadside_ui_models.dart';
import 'package:motory_project/features/roadside_assistance/presentation/view/roadside_chat_screen.dart';
import 'package:motory_project/features/roadside_assistance/presentation/widgets/roadside_map_preview.dart';
import 'package:motory_project/features/roadside_assistance/presentation/widgets/roadside_page_shell.dart';
import 'package:motory_project/features/roadside_assistance/presentation/widgets/roadside_price_card.dart';
import 'package:motory_project/features/roadside_assistance/presentation/widgets/roadside_request_card.dart';
import 'package:motory_project/features/roadside_assistance/presentation/widgets/roadside_status_stepper.dart';

class RoadsideAdminScreens extends StatefulWidget {
  const RoadsideAdminScreens({super.key});

  @override
  State<RoadsideAdminScreens> createState() => _RoadsideAdminScreensState();
}

class _RoadsideAdminScreensState extends State<RoadsideAdminScreens> {
  int _selectedTab = 0;
  final Set<String> _assignedRequestIds = {'0002'};

  @override
  Widget build(BuildContext context) {
    final title = switch (_selectedTab) {
      0 => 'Dispatch',
      1 => 'Workers',
      2 => 'Chats',
      _ => 'Reports',
    };
    final tabs = [
      _DispatchView(
        assignedRequestIds: _assignedRequestIds,
        onAssign: _assignRequest,
        onMonitor: _openMonitor,
      ),
      const _WorkersView(),
      const _ChatsView(),
      const _ReportsView(),
    ];

    return RoadsidePageShell(
      title: title,
      subtitle: 'Roadside assistance · Admin',
      body: IndexedStack(index: _selectedTab, children: tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        backgroundColor: AppThemeDark.itemColor,
        indicatorColor: AppThemeDark.focusAndButtonColor.withValues(
          alpha: 0.18,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map_rounded),
            label: 'Dispatch',
          ),
          NavigationDestination(
            icon: Icon(Icons.engineering_outlined),
            label: 'Workers',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            label: 'Chats',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            label: 'Reports',
          ),
        ],
      ),
    );
  }

  Future<void> _assignRequest(RoadsideUiRequest request) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (pageContext) => RoadsideAssignRequestScreen(
          request: request,
          onAssigned: (worker) {
            setState(() => _assignedRequestIds.add(request.id));
            Navigator.of(pageContext).pop();
            _showNotice('Assigned to ${worker.name} (UI preview).');
          },
        ),
      ),
    );
  }

  void _openMonitor(RoadsideUiRequest request) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => RoadsideLiveMonitorScreen(request: request),
      ),
    );
  }

  void _showNotice(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class RoadsideAssignRequestScreen extends StatefulWidget {
  const RoadsideAssignRequestScreen({
    super.key,
    required this.request,
    required this.onAssigned,
  });

  final RoadsideUiRequest request;
  final ValueChanged<RoadsideUiWorker> onAssigned;

  @override
  State<RoadsideAssignRequestScreen> createState() =>
      _RoadsideAssignRequestScreenState();
}

class _RoadsideAssignRequestScreenState
    extends State<RoadsideAssignRequestScreen> {
  late final TextEditingController _priceController = TextEditingController(
    text: widget.request.price,
  );
  int _selectedWorker = 0;

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final workers = RoadsideDemoData.workers;

    return RoadsidePageShell(
      title: 'Assign request',
      subtitle: '#${widget.request.id}',
      showBackButton: true,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                RoadsideRequestCard(
                  vehicle: widget.request.vehicle,
                  problem: widget.request.problem,
                  location: widget.request.location,
                  status: widget.request.status,
                  price: widget.request.price,
                  requestNumber: widget.request.customerName,
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppThemeDark.itemColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _priceController,
                          decoration: const InputDecoration(
                            labelText: 'Price shown to customer',
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      TextButton(onPressed: () {}, child: const Text('Edit')),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const _SectionHeading(
                  title: 'Available workers, nearest first',
                ),
                const SizedBox(height: 8),
                for (var index = 0; index < workers.length; index++)
                  _WorkerChoiceTile(
                    worker: workers[index],
                    selected: _selectedWorker == index,
                    onTap: workers[index].isOnline
                        ? () => setState(() => _selectedWorker = index)
                        : null,
                  ),
                const SizedBox(height: 12),
                Text(
                  'The customer is notified and the worker gets the task.',
                  style: TextStyle(
                    color: AppThemeDark.textColor.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(16, 8, 16, 14),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: workers[_selectedWorker].isOnline
                    ? () => widget.onAssigned(workers[_selectedWorker])
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: AppThemeDark.focusAndButtonColor,
                  foregroundColor: Colors.white,
                ),
                child: Text('Assign ${workers[_selectedWorker].name}'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RoadsideLiveMonitorScreen extends StatefulWidget {
  const RoadsideLiveMonitorScreen({super.key, required this.request});

  final RoadsideUiRequest request;

  @override
  State<RoadsideLiveMonitorScreen> createState() =>
      _RoadsideLiveMonitorScreenState();
}

class _RoadsideLiveMonitorScreenState extends State<RoadsideLiveMonitorScreen> {
  String? _priceDecision;

  @override
  Widget build(BuildContext context) {
    final request = widget.request;

    return RoadsidePageShell(
      title: 'Live monitor',
      subtitle: '#${request.id}',
      showBackButton: true,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const RoadsideMapPreview(height: 190, label: 'Worker route preview'),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Task #${request.id}',
                  style: TextStyle(
                    color: AppThemeDark.textColor,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _StatusBadge(status: request.status),
            ],
          ),
          const SizedBox(height: 12),
          RoadsideStatusStepper(
            steps: const [
              'Assigned',
              'On the way',
              'Arrived',
              'Working',
              'Finished',
            ],
            currentStep: request.progress.clamp(0, 4),
          ),
          const SizedBox(height: 14),
          if (request.requestedPrice != null)
            _PriceChangeCard(
              request: request,
              decision: _priceDecision,
              onDecision: (decision) =>
                  setState(() => _priceDecision = decision),
            ),
          _PersonActionCard(
            role: 'Worker',
            name: request.workerName ?? 'Assigned worker',
            detail: request.serviceType,
            onChat: () => _openChat(
              context,
              title: request.workerName ?? 'Worker',
              subtitle: 'Admin · Request #${request.id}',
            ),
          ),
          _PersonActionCard(
            role: 'Customer',
            name: request.customerName,
            detail: request.location,
            onChat: () => _openChat(
              context,
              title: request.customerName,
              subtitle: 'Customer · Request #${request.id}',
            ),
          ),
          const SizedBox(height: 12),
          RoadsidePriceCard(
            title: 'Estimated price',
            amount: request.price,
            subtitle: request.problem,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _reassign(context, request),
                  icon: const Icon(Icons.swap_horiz_rounded),
                  label: const Text('Reassign'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _openChat(
                    context,
                    title: 'Chat log',
                    subtitle: 'Customer ↔ worker · Request #${request.id}',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppThemeDark.itemColor,
                    foregroundColor: AppThemeDark.textColor,
                  ),
                  icon: const Icon(Icons.forum_outlined),
                  label: const Text('View chat log'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _openChat(
    BuildContext context, {
    required String title,
    required String subtitle,
  }) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => RoadsideChatScreen(
          title: title,
          subtitle: subtitle,
          initialMessages: roadsideDemoChat(
            sender: 'Worker: update received.',
            greeting: 'Customer: Thank you for the update.',
          ),
          quickReplies: const ['Thanks', 'Please update status'],
        ),
      ),
    );
  }

  void _reassign(BuildContext context, RoadsideUiRequest request) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => RoadsideAssignRequestScreen(
          request: request,
          onAssigned: (worker) {
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Reassigned to ${worker.name} (UI preview).'),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DispatchView extends StatefulWidget {
  const _DispatchView({
    required this.assignedRequestIds,
    required this.onAssign,
    required this.onMonitor,
  });

  final Set<String> assignedRequestIds;
  final ValueChanged<RoadsideUiRequest> onAssign;
  final ValueChanged<RoadsideUiRequest> onMonitor;

  @override
  State<_DispatchView> createState() => _DispatchViewState();
}

class _DispatchViewState extends State<_DispatchView> {
  int _filterIndex = 0;

  @override
  Widget build(BuildContext context) {
    final requests = RoadsideDemoData.requests.where((request) {
      if (_filterIndex == 0) {
        return !request.isComplete &&
            !widget.assignedRequestIds.contains(request.id);
      }
      if (_filterIndex == 1) {
        return !request.isComplete &&
            widget.assignedRequestIds.contains(request.id);
      }
      return request.isComplete;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const RoadsideMapPreview(height: 180, label: 'Live dispatch map'),
        const SizedBox(height: 10),
        Row(
          children: [
            Icon(Icons.circle, size: 9, color: AppThemeDark.greenColor),
            const SizedBox(width: 5),
            Text(
              'Online workers',
              style: TextStyle(
                color: AppThemeDark.textColor.withValues(alpha: 0.65),
                fontSize: 11,
              ),
            ),
            const SizedBox(width: 14),
            Icon(
              Icons.circle,
              size: 9,
              color: AppThemeDark.focusAndButtonColor,
            ),
            const SizedBox(width: 5),
            Text(
              'New request',
              style: TextStyle(
                color: AppThemeDark.textColor.withValues(alpha: 0.65),
                fontSize: 11,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('New')),
            ButtonSegment(value: 1, label: Text('Active')),
            ButtonSegment(value: 2, label: Text('Done')),
          ],
          selected: {_filterIndex},
          onSelectionChanged: (selection) =>
              setState(() => _filterIndex = selection.first),
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? AppThemeDark.focusAndButtonColor
                  : AppThemeDark.itemColor,
            ),
            foregroundColor: WidgetStateProperty.all(Colors.white),
          ),
        ),
        const SizedBox(height: 14),
        if (requests.isEmpty)
          const _EmptyPanel(
            title: 'No requests here',
            subtitle:
                'New requests and assigned tasks will appear in this tab.',
            icon: Icons.inbox_outlined,
          )
        else
          for (final request in requests) ...[
            RoadsideRequestCard(
              vehicle: request.vehicle,
              problem: request.problem,
              location: request.location,
              status: widget.assignedRequestIds.contains(request.id)
                  ? request.status
                  : 'New',
              price: request.price,
              requestNumber: request.customerName,
              onTap: () => widget.onMonitor(request),
            ),
            const SizedBox(height: 10),
            if (!widget.assignedRequestIds.contains(request.id))
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton.icon(
                  onPressed: () => widget.onAssign(request),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppThemeDark.focusAndButtonColor,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.person_add_alt_1, size: 17),
                  label: const Text('Assign'),
                ),
              ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}

class _WorkersView extends StatelessWidget {
  const _WorkersView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _SectionHeading(title: 'Workers'),
        const SizedBox(height: 12),
        for (final worker in RoadsideDemoData.workers)
          _WorkerListTile(worker: worker),
      ],
    );
  }
}

class _ChatsView extends StatelessWidget {
  const _ChatsView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _SectionHeading(title: 'Roadside chats'),
        const SizedBox(height: 12),
        for (final request in RoadsideDemoData.requests.where(
          (request) => request.workerName != null,
        ))
          _ChatListTile(
            title: request.customerName,
            subtitle: 'Customer ↔ worker · Request #${request.id}',
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => RoadsideChatScreen(
                  title: request.customerName,
                  subtitle: 'Customer ↔ worker · Request #${request.id}',
                  initialMessages: roadsideDemoChat(
                    sender: 'Worker: I am close to your location.',
                    greeting: 'Customer: I am waiting by the roadside.',
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ReportsView extends StatelessWidget {
  const _ReportsView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _SectionHeading(title: 'Reports'),
        const SizedBox(height: 12),
        for (final request in RoadsideDemoData.requests)
          _ReportTile(request: request),
      ],
    );
  }
}

class _PriceChangeCard extends StatelessWidget {
  const _PriceChangeCard({
    required this.request,
    required this.decision,
    required this.onDecision,
  });

  final RoadsideUiRequest request;
  final String? decision;
  final ValueChanged<String> onDecision;

  @override
  Widget build(BuildContext context) {
    final accent = AppThemeDark.focusAndButtonColor;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        border: Border.all(
          color: AppThemeDark.redColor.withValues(alpha: 0.45),
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            decision == null ? 'Worker requests a price change' : decision!,
            style: TextStyle(
              color: AppThemeDark.textColor,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            request.priceChangeReason ?? '',
            style: TextStyle(
              color: AppThemeDark.textColor.withValues(alpha: 0.65),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${request.price} → ${request.requestedPrice}',
            style: TextStyle(color: accent, fontWeight: FontWeight.w800),
          ),
          if (decision == null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => onDecision('Approved by admin'),
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Approve'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => onDecision('Declined by admin'),
                    child: const Text('Decline'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PersonActionCard extends StatelessWidget {
  const _PersonActionCard({
    required this.role,
    required this.name,
    required this.detail,
    required this.onChat,
  });

  final String role;
  final String name;
  final String detail;
  final VoidCallback onChat;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            role == 'Worker'
                ? Icons.engineering_outlined
                : Icons.person_outline,
            color: AppThemeDark.focusAndButtonColor,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  role,
                  style: TextStyle(
                    color: AppThemeDark.textColor.withValues(alpha: 0.5),
                    fontSize: 10,
                  ),
                ),
                Text(
                  name,
                  style: TextStyle(
                    color: AppThemeDark.textColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  detail,
                  style: TextStyle(
                    color: AppThemeDark.textColor.withValues(alpha: 0.6),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          IconButton(onPressed: onChat, icon: const Icon(Icons.chat_outlined)),
          IconButton(
            onPressed: () => ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('$role call (UI preview).'))),
            icon: const Icon(Icons.call_outlined),
          ),
        ],
      ),
    );
  }
}

class _WorkerChoiceTile extends StatelessWidget {
  const _WorkerChoiceTile({
    required this.worker,
    required this.selected,
    required this.onTap,
  });

  final RoadsideUiWorker worker;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppThemeDark.itemColor,
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          Icons.engineering_rounded,
          color: worker.isOnline
              ? AppThemeDark.focusAndButtonColor
              : AppThemeDark.textColor.withValues(alpha: 0.35),
        ),
        title: Text(worker.name),
        subtitle: Text(
          '${worker.serviceType} · ${worker.distance} · ETA ${worker.eta}',
        ),
        trailing: Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_off,
          color: selected ? AppThemeDark.focusAndButtonColor : null,
        ),
        enabled: worker.isOnline,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

class _WorkerListTile extends StatelessWidget {
  const _WorkerListTile({required this.worker});

  final RoadsideUiWorker worker;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppThemeDark.itemColor,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppThemeDark.focusAndButtonColor.withValues(
            alpha: 0.14,
          ),
          child: Icon(
            Icons.engineering_rounded,
            color: AppThemeDark.focusAndButtonColor,
          ),
        ),
        title: Text(worker.name),
        subtitle: Text('${worker.serviceType} · ${worker.distance}'),
        trailing: _StatusBadge(status: worker.isOnline ? 'Online' : 'Offline'),
      ),
    );
  }
}

class _ChatListTile extends StatelessWidget {
  const _ChatListTile({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppThemeDark.itemColor,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppThemeDark.focusAndButtonColor.withValues(
            alpha: 0.14,
          ),
          child: Icon(Icons.chat, color: AppThemeDark.focusAndButtonColor),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}

class _ReportTile extends StatelessWidget {
  const _ReportTile({required this.request});

  final RoadsideUiRequest request;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppThemeDark.itemColor,
      child: ListTile(
        leading: Icon(
          Icons.description_outlined,
          color: AppThemeDark.focusAndButtonColor,
        ),
        title: Text('${request.problem} · ${request.vehicle}'),
        subtitle: Text('${request.customerName} · ${request.location}'),
        trailing: Text(
          '#${request.id}',
          style: TextStyle(
            color: AppThemeDark.textColor.withValues(alpha: 0.6),
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title});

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

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = roadsideStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, size: 36, color: AppThemeDark.focusAndButtonColor),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              color: AppThemeDark.textColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppThemeDark.textColor.withValues(alpha: 0.58),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
