import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/widgets/location_selection_sheet.dart';
import 'package:motory_project/features/roadside_assistance/presentation/models/roadside_chat_message.dart';
import 'package:motory_project/features/roadside_assistance/presentation/view/roadside_chat_screen.dart';
import 'package:motory_project/features/roadside_assistance/presentation/widgets/roadside_map_preview.dart';
import 'package:motory_project/features/roadside_assistance/presentation/widgets/roadside_page_shell.dart';
import 'package:motory_project/features/roadside_assistance/presentation/widgets/roadside_price_card.dart';
import 'package:motory_project/features/roadside_assistance/presentation/widgets/roadside_status_stepper.dart';
import 'package:motory_project/features/roadside_assistance/presentation/widgets/roadside_customer_request_widgets.dart';
import 'package:motory_project/features/roadside_assistance/presentation/widgets/roadside_customer_tracking_widgets.dart';
import 'package:motory_project/features/roadside_assistance/presentation/widgets/roadside_customer_completion_widgets.dart';
import 'package:motory_project/features/roadside_assistance/presentation/view_model/roadside_cubit.dart';
import 'package:motory_project/features/roadside_assistance/network/roadside_network.dart';
import 'package:motory_project/features/roadside_assistance/domain/entities/roadside_response_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RoadsideCustomerRequestScreen extends StatefulWidget {
  const RoadsideCustomerRequestScreen({super.key});

  @override
  State<RoadsideCustomerRequestScreen> createState() =>
      _RoadsideCustomerRequestScreenState();
}

class _RoadsideCustomerRequestScreenState
    extends State<RoadsideCustomerRequestScreen> {
  static const _problemOptions = [
    "Won't start",
    'Flat tire',
    'Dead battery',
    'Out of fuel',
    'Accident',
    'Overheating',
    'Other',
  ];

  final _locationController = TextEditingController();
  final _notesController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _vehicle;
  String _selectedProblem = _problemOptions.first;
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadSavedDetails();
  }

  @override
  void dispose() {
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedDetails() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _vehicle = prefs.getString('selected_vehicle');
        _locationController.text =
            prefs.getString('selected_location') ??
            prefs.getString('selected_address') ??
            '';
        _isLoading = false;
        _loadError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = error.toString();
      });
    }
  }

  Future<void> _chooseVehicle() async {
    await Navigator.of(context).pushNamed('/customer-vehicles');
    await _loadSavedDetails();
  }

  void _chooseLocation() {
    LocationSelectionSheet.show(
      context,
      selectedLocation: _locationController.text.trim(),
      onLocationSelected: (location) {
        if (!mounted) return;
        setState(() => _locationController.text = location);
      },
    );
  }

  Future<void> _requestHelp() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final location = _locationController.text.trim();
    if (_vehicle == null || _vehicle!.trim().isEmpty) {
      _showMessage('Select a saved vehicle before requesting help.');
      return;
    }
    if (location.isEmpty) {
      _showMessage('Enter your breakdown location.');
      return;
    }

    final result = await context.read<RoadsideCubit>().request(
      problem: _selectedProblem,
      vehicleType: _vehicle!,
      notes: _notesController.text.trim(),
      address: location,
    );

    if (!mounted) return;

    if (result is RoadsideSuccessState<RoadsideResponseEntity>) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => RoadsideCustomerTrackingScreen(
            vehicle: _vehicle!,
            problem: _selectedProblem,
            location: location,
            notes: _notesController.text.trim(),
          ),
        ),
      );
    } else if (result is RoadsideErrorState<RoadsideResponseEntity>) {
      _showMessage(result.error);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return RoadsidePageShell(
      title: isArabic ? 'طلب مساعدة على الطريق' : 'Roadside assistance',
      subtitle: isArabic
          ? 'أخبرنا بموقعك والمشكلة'
          : 'Tell us where you are and what happened',
      showBackButton: true,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
          ? RoadsideLoadError(message: _loadError!, onRetry: _loadSavedDetails)
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  RoadsideMapPreview(
                    height: 170,
                    label: isArabic ? 'موقعك الحالي' : 'Your current location',
                  ),
                  const SizedBox(height: 18),
                  RoadsideFormSection(
                    label: isArabic ? 'موقع التعطل' : 'Breakdown location',
                    child: TextFormField(
                      controller: _locationController,
                      textInputAction: TextInputAction.next,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? (isArabic
                                ? 'أدخل موقع التعطل'
                                : 'Enter your breakdown location')
                          : null,
                      decoration: roadsideInputDecoration(
                        hintText: isArabic
                            ? 'أدخل عنوانك أو وصف الموقع'
                            : 'Enter an address or location description',
                        prefixIcon: Icons.location_on_outlined,
                        suffixIcon: IconButton(
                          tooltip: isArabic
                              ? 'اختيار الموقع'
                              : 'Choose location',
                          onPressed: _chooseLocation,
                          icon: const Icon(Icons.my_location_rounded),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  RoadsideFormSection(
                    label: isArabic ? 'مركبتك' : 'Your vehicle',
                    child: RoadsideVehiclePickerTile(
                      vehicle: _vehicle,
                      onTap: _chooseVehicle,
                      isArabic: isArabic,
                    ),
                  ),
                  const SizedBox(height: 18),
                  RoadsideFormSection(
                    label: isArabic ? 'ما المشكلة؟' : 'What is the problem?',
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _problemOptions.map((problem) {
                        final selected = _selectedProblem == problem;
                        return ChoiceChip(
                          label: Text(problem),
                          selected: selected,
                          onSelected: (_) =>
                              setState(() => _selectedProblem = problem),
                          selectedColor: AppThemeDark.focusAndButtonColor,
                          backgroundColor: AppThemeDark.itemColor,
                          side: BorderSide.none,
                          labelStyle: TextStyle(
                            color: selected
                                ? Colors.white
                                : AppThemeDark.textColor,
                            fontSize: 12,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 18),
                  RoadsideFormSection(
                    label: isArabic ? 'ملاحظات' : 'Notes',
                    child: TextField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: roadsideInputDecoration(
                        hintText: isArabic
                            ? 'أضف أي تفاصيل تساعد الفني'
                            : 'Add details that may help the worker',
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  RoadsidePriceCard(
                    title: isArabic ? 'السعر التقديري' : 'Estimated price',
                    amount: isArabic
                        ? 'بعد تأكيد التسعير'
                        : 'Provided after pricing is configured',
                    subtitle: isArabic
                        ? 'سيظهر السعر قبل إرسال الطلب'
                        : 'The estimate will appear before the request is submitted.',
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: _requestHelp,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppThemeDark.focusAndButtonColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.support_agent_rounded),
                      label: Text(
                        isArabic ? 'اطلب المساعدة الآن' : 'Request Help Now',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class RoadsideCustomerTrackingScreen extends StatefulWidget {
  const RoadsideCustomerTrackingScreen({
    super.key,
    required this.vehicle,
    required this.problem,
    required this.location,
    this.notes = '',
  });

  final String vehicle;
  final String problem;
  final String location;
  final String notes;

  @override
  State<RoadsideCustomerTrackingScreen> createState() =>
      _RoadsideCustomerTrackingScreenState();
}

class _RoadsideCustomerTrackingScreenState
    extends State<RoadsideCustomerTrackingScreen> {
  final int _currentStep = 0;
  bool _cancelled = false;

  @override
  Widget build(BuildContext context) {
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final steps = [
      isArabic ? 'تم الطلب' : 'Requested',
      isArabic ? 'تم التعيين' : 'Assigned',
      isArabic ? 'في الطريق' : 'On the way',
      isArabic ? 'وصل' : 'Arrived',
    ];

    return RoadsidePageShell(
      title: isArabic ? 'مساعدة على الطريق' : 'Help on the way',
      subtitle: isArabic ? 'حالة طلبك' : 'Request status',
      showBackButton: true,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Stack(
            children: [
              RoadsideMapPreview(
                height: 250,
                label: isArabic
                    ? 'سيظهر مسار الفني بعد التعيين'
                    : 'Worker route appears after assignment',
              ),
              PositionedDirectional(
                end: 12,
                bottom: 12,
                child: RoadsideMapInfoBadge(
                  icon: Icons.schedule_rounded,
                  label: _currentStep == 0
                      ? (isArabic
                            ? 'بانتظار تعيين الفني'
                            : 'Waiting for worker assignment')
                      : (isArabic ? 'تم تحديث الحالة' : 'Status updated'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppThemeDark.itemColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _cancelled
                      ? (isArabic ? 'تم إلغاء الطلب' : 'Request cancelled')
                      : (isArabic
                            ? 'جاري البحث عن فني'
                            : 'Finding a nearby worker'),
                  style: TextStyle(
                    color: _cancelled
                        ? AppThemeDark.redColor
                        : AppThemeDark.textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                RoadsideStatusStepper(
                  steps: steps,
                  currentStep: _currentStep.clamp(0, steps.length - 1),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          RoadsideWorkerWaitingCard(
            isArabic: isArabic,
            onChat: () => _openChat(context),
            onCall: () => _showMessage(
              context,
              isArabic
                  ? 'سيظهر رقم الفني بعد تعيينه'
                  : 'Worker contact will appear after assignment.',
            ),
          ),
          const SizedBox(height: 14),
          RoadsideRequestSummaryCard(
            vehicle: widget.vehicle,
            problem: widget.problem,
            location: widget.location,
            notes: widget.notes,
            isArabic: isArabic,
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _cancelled
                ? null
                : () => _confirmCancel(context, isArabic),
            icon: const Icon(Icons.cancel_outlined),
            label: Text(isArabic ? 'إلغاء الطلب' : 'Cancel request'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppThemeDark.redColor,
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => RoadsideCustomerFinishedPayScreen(
                  vehicle: widget.vehicle,
                  problem: widget.problem,
                ),
              ),
            ),
            child: Text(
              isArabic
                  ? 'معاينة اكتمال الطلب والدفع'
                  : 'Preview completion & payment',
            ),
          ),
          OutlinedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => RoadsideCustomerPriceApprovalScreen(
                  vehicle: widget.vehicle,
                  problem: widget.problem,
                ),
              ),
            ),
            child: Text(
              isArabic ? 'معاينة تعديل السعر' : 'Preview price change approval',
            ),
          ),
        ],
      ),
    );
  }

  void _openChat(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RoadsideChatScreen(
          title: Directionality.of(context) == TextDirection.rtl
              ? 'محادثة الفني'
              : 'Chat with worker',
          subtitle: widget.vehicle,
          initialMessages: [
            RoadsideChatMessage(
              text: Directionality.of(context) == TextDirection.rtl
                  ? 'سيتمكن الفني من مراسلتك بعد تعيينه.'
                  : 'The worker can message you after assignment.',
              isMine: false,
              type: RoadsideChatMessageType.system,
            ),
          ],
          quickReplies: const ['I am waiting here', 'Please call me'],
        ),
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context, bool isArabic) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppThemeDark.itemColor,
        title: Text(isArabic ? 'إلغاء الطلب؟' : 'Cancel this request?'),
        content: Text(
          isArabic
              ? 'هل تريد إلغاء طلب المساعدة؟'
              : 'Do you want to cancel your roadside assistance request?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(isArabic ? 'رجوع' : 'Keep request'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              isArabic ? 'إلغاء الطلب' : 'Cancel request',
              style: TextStyle(color: AppThemeDark.redColor),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      setState(() => _cancelled = true);
    }
  }
}

class RoadsideCustomerPriceApprovalScreen extends StatefulWidget {
  const RoadsideCustomerPriceApprovalScreen({
    super.key,
    required this.vehicle,
    required this.problem,
  });

  final String vehicle;
  final String problem;

  @override
  State<RoadsideCustomerPriceApprovalScreen> createState() =>
      _RoadsideCustomerPriceApprovalScreenState();
}

class _RoadsideCustomerPriceApprovalScreenState
    extends State<RoadsideCustomerPriceApprovalScreen> {
  String? _decision;

  @override
  Widget build(BuildContext context) {
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return RoadsidePageShell(
      title: isArabic ? 'تأكيد تعديل السعر' : 'Price change approval',
      subtitle: widget.vehicle,
      showBackButton: true,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Icon(
            Icons.price_change_outlined,
            color: AppThemeDark.focusAndButtonColor,
            size: 46,
          ),
          const SizedBox(height: 12),
          Text(
            isArabic
                ? 'تمت مراجعة طلب تعديل السعر من الإدارة'
                : 'The admin reviewed a worker’s price change request.',
            style: TextStyle(
              color: AppThemeDark.textColor,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.problem,
            style: TextStyle(
              color: AppThemeDark.textColor.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 18),
          RoadsidePriceCard(
            title: isArabic ? 'السعر المقترح الجديد' : 'Proposed new price',
            amount: isArabic
                ? 'يظهر السعر بعد الربط'
                : 'Shown when pricing is connected',
            subtitle: isArabic
                ? 'السبب: احتياجات الخدمة'
                : 'Reason: additional service requirements',
          ),
          if (_decision != null) ...[
            const SizedBox(height: 16),
            RoadsideInfoBanner(message: _decision!),
          ] else ...[
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(
                      () => _decision = isArabic
                          ? 'تم رفض السعر المقترح'
                          : 'Proposed price declined',
                    ),
                    child: Text(isArabic ? 'رفض' : 'Decline'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () => setState(
                      () => _decision = isArabic
                          ? 'تم تأكيد السعر المقترح'
                          : 'Proposed price confirmed',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppThemeDark.focusAndButtonColor,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(isArabic ? 'موافقة' : 'Approve'),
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

class RoadsideCustomerFinishedPayScreen extends StatefulWidget {
  const RoadsideCustomerFinishedPayScreen({
    super.key,
    required this.vehicle,
    required this.problem,
  });

  final String vehicle;
  final String problem;

  @override
  State<RoadsideCustomerFinishedPayScreen> createState() =>
      _RoadsideCustomerFinishedPayScreenState();
}

class _RoadsideCustomerFinishedPayScreenState
    extends State<RoadsideCustomerFinishedPayScreen> {
  String _paymentMethod = 'card';
  int _rating = 0;

  @override
  Widget build(BuildContext context) {
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return RoadsidePageShell(
      title: isArabic ? 'اكتملت الخدمة' : 'Service completed',
      subtitle: widget.vehicle,
      showBackButton: true,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const RoadsideCompletionIllustration(),
          const SizedBox(height: 18),
          Text(
            isArabic ? 'ملخص السعر' : 'Price breakdown',
            style: TextStyle(
              color: AppThemeDark.textColor,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          RoadsidePriceBreakdownCard(
            problem: widget.problem,
            amountLabel: isArabic
                ? 'سيظهر السعر النهائي بعد الربط'
                : 'Final price appears when payment is connected',
          ),
          const SizedBox(height: 18),
          Text(
            isArabic ? 'طريقة الدفع' : 'Payment method',
            style: TextStyle(
              color: AppThemeDark.textColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(
                value: 'card',
                label: Text(isArabic ? 'بطاقة' : 'Card'),
                icon: const Icon(Icons.credit_card_rounded),
              ),
              ButtonSegment(
                value: 'cash',
                label: Text(isArabic ? 'نقدي' : 'Cash'),
                icon: const Icon(Icons.payments_outlined),
              ),
            ],
            selected: {_paymentMethod},
            onSelectionChanged: (value) =>
                setState(() => _paymentMethod = value.first),
          ),
          const SizedBox(height: 20),
          Text(
            isArabic ? 'قيّم الخدمة' : 'Rate the service',
            style: TextStyle(
              color: AppThemeDark.textColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          Row(
            children: List.generate(
              5,
              (index) => IconButton(
                onPressed: () => setState(() => _rating = index + 1),
                icon: Icon(
                  index < _rating
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: AppThemeDark.focusAndButtonColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 50,
            child: FilledButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isArabic
                        ? 'الدفع والتقييم غير متصلين في معاينة الواجهة'
                        : 'Payment and rating are not connected in this UI preview.',
                  ),
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppThemeDark.focusAndButtonColor,
                foregroundColor: Colors.white,
              ),
              child: Text(
                _paymentMethod == 'cash'
                    ? (isArabic ? 'تأكيد الدفع النقدي' : 'Confirm cash payment')
                    : (isArabic ? 'ادفع الآن' : 'Pay now'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
