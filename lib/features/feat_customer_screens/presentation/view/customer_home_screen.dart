import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/localization/app_localizations.dart';
import 'package:motory_project/features/feat_admin_screens/domain/entity/service_entity.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view_model/service_cubit.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view_model/service_cubit_states.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/view/cart_screen.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/view_model/add_to_cart_cubit.dart';
import 'package:motory_project/features/feat_payment/presentation/view/payment_screen.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/widgets/customer_home_header.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/widgets/customer_vehicle_card.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/widgets/location_selection_sheet.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/widgets/popular_service_card.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/widgets/service_category_selector.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/widgets/service_options_dialog.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/widgets/services_grid.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/widgets/vehicle_required_dialog.dart';
import 'package:motory_project/features/roadside_assistance/presentation/view/roadside_customer_screens.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  static const List<String> _categoryKeys = [
    'cat_all',
    'cat_oil',
    'cat_tires',
    'cat_electrical',
    'cat_brakes',
    'cat_detailing',
  ];

  int _selectedCategoryIndex = 0;
  String? _selectedVehicleName;
  String? _selectedLocation;
  List<ServiceEntity> _allServices = [];

  @override
  void initState() {
    super.initState();
    _loadSelections();
    context.read<ServiceCubit>().intend(event: GetAllServicesIntend());
  }

  Future<void> _loadSelections() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    setState(() {
      _selectedVehicleName = prefs.getString('selected_vehicle');
      _selectedLocation =
          prefs.getString('selected_location') ??
          prefs.getString('selected_address') ??
          'Downtown Auto Care, Central Hub';
    });
  }

  Future<bool> _isVehicleSelected() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('selected_vehicle') != null;
  }

  void _showAddressSelectionSheet() {
    LocationSelectionSheet.show(
      context,
      selectedLocation: _selectedLocation,
      onLocationSelected: (location) {
        if (mounted) setState(() => _selectedLocation = location);
      },
    );
  }

  void _showNoVehicleDialog() {
    VehicleRequiredDialog.show(context);
  }

  List<ServiceEntity> get _filteredServices {
    if (_selectedCategoryIndex == 0) return _allServices;

    final categoryKey = _categoryKeys[_selectedCategoryIndex];
    if (categoryKey == 'cat_oil') {
      return _allServices
          .where(
            (service) =>
                service.name.toLowerCase().contains('oil') ||
                service.name.toLowerCase().contains('fluid'),
          )
          .toList();
    } else if (categoryKey == 'cat_tires') {
      return _allServices
          .where(
            (service) =>
                service.name.toLowerCase().contains('tire') ||
                service.name.toLowerCase().contains('wheel') ||
                service.name.toLowerCase().contains('rim'),
          )
          .toList();
    } else if (categoryKey == 'cat_electrical') {
      return _allServices
          .where(
            (service) =>
                service.name.toLowerCase().contains('electric') ||
                service.name.toLowerCase().contains('battery'),
          )
          .toList();
    } else if (categoryKey == 'cat_brakes') {
      return _allServices
          .where(
            (service) =>
                service.name.toLowerCase().contains('brake') ||
                service.name.toLowerCase().contains('suspension'),
          )
          .toList();
    }
    return _allServices;
  }

  Future<void> _handleAddToCart(ServiceEntity service) async {
    final added = await context.read<CartCubit>().addToCart(service);
    if (!mounted) return;
    if (!added) {
      _showNoVehicleDialog();
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${service.name}: ${context.tr('added_to_cart')}'),
        backgroundColor: AppThemeDark.greenColor,
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: context.tr('view_cart'),
          textColor: Colors.white,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartScreen()),
            );
          },
        ),
      ),
    );
  }

  Future<void> _showPopularServiceOptions(ServiceEntity service) async {
    if (!await _isVehicleSelected()) {
      if (mounted) _showNoVehicleDialog();
      return;
    }
    if (!mounted) return;

    ServiceOptionsDialog.show(
      context,
      service: service,
      onAddToCart: () => _handleAddToCart(service),
      onBookNow: () => _openPaymentForService(service),
    );
  }

  Future<void> _openPaymentForService(ServiceEntity service) async {
    if (!await _isVehicleSelected()) {
      if (mounted) _showNoVehicleDialog();
      return;
    }
    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PaymentScreen(service: service)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ServiceCubit, ServiceCubitStates>(
      listener: (context, state) {
        if (state is GetAllServicesSuccessState) {
          setState(() {
            _allServices = state.services;
          });
        }
      },
      builder: (context, state) {
        final services = _filteredServices;
        return Scaffold(
          backgroundColor: AppThemeDark.primaryColor,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomerHomeHeader(
                    selectedLocation: _selectedLocation,
                    onSelectLocation: _showAddressSelectionSheet,
                  ),
                  const SizedBox(height: 20),
                  CustomerVehicleCard(
                    vehicleName: _selectedVehicleName,
                    onTap: () {
                      Navigator.pushNamed(context, '/customer');
                    },
                  ),
                  const SizedBox(height: 20),
                  _RoadsideAssistanceEntry(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const RoadsideCustomerRequestScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  ServiceCategorySelector(
                    categoryKeys: _categoryKeys,
                    selectedIndex: _selectedCategoryIndex,
                    onSelected: (index) {
                      setState(() => _selectedCategoryIndex = index);
                    },
                  ),
                  const SizedBox(height: 26),
                  if (_allServices.isNotEmpty) ...[
                    Text(
                      context.tr('book_again'),
                      style: TextStyle(
                        color: AppThemeDark.textColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    PopularServiceCard(
                      service: _allServices.first,
                      onAddToCart: () => _handleAddToCart(_allServices.first),
                      onRebook: () =>
                          _showPopularServiceOptions(_allServices.first),
                    ),
                    const SizedBox(height: 26),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.tr('all_services'),
                        style: TextStyle(
                          color: AppThemeDark.textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '(${services.length})',
                        style: TextStyle(
                          color: AppThemeDark.textColor.withOpacity(0.5),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (state is ServiceLoadingState && _allServices.isEmpty)
                    const SizedBox(
                      height: 200,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (state is ServiceErrorState && _allServices.isEmpty)
                    Center(
                      child: Text(
                        'Error: ${state.message}',
                        style: TextStyle(color: AppThemeDark.textColor),
                      ),
                    )
                  else
                    ServicesGrid(
                      services: services,
                      onAddToCart: _handleAddToCart,
                      onBookNow: _openPaymentForService,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RoadsideAssistanceEntry extends StatelessWidget {
  const _RoadsideAssistanceEntry({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = AppThemeDark.focusAndButtonColor;
    return Material(
      color: AppThemeDark.itemColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: accent.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.car_crash_rounded, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Directionality.of(context) == TextDirection.rtl
                          ? 'مساعدة على الطريق'
                          : 'Roadside assistance',
                      style: TextStyle(
                        color: AppThemeDark.textColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      Directionality.of(context) == TextDirection.rtl
                          ? 'اطلب المساعدة إذا تعطلت مركبتك'
                          : 'Request help if your car breaks down',
                      style: TextStyle(
                        color: AppThemeDark.textColor.withValues(alpha: 0.62),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_rounded, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}
