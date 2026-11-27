import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/extension/responsive_extension.dart';
import 'package:motory_project/features/feat_admin_screens/data/dto/service_dto.dart';
import 'package:motory_project/features/feat_admin_screens/domain/entity/service_entity.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view_model/service_cubit.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view_model/service_cubit_states.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/widget/service_management/service_card.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/widget/service_management/service_form_fields.dart';

class ServiceManagementScreen extends StatefulWidget {
  const ServiceManagementScreen({super.key});

  @override
  State<ServiceManagementScreen> createState() =>
      _ServiceManagementScreenState();
}

class _ServiceManagementScreenState extends State<ServiceManagementScreen> {
  static const List<String> _vehicleTypes = [
    'any',
    'Sedan',
    'SUV',
    'Pickup',
    'Motorcycle',
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<ServiceCubit>().intend(event: GetAllServicesIntend());
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ServiceCubit, ServiceCubitStates>(
      listener: (context, state) {
        if (state is AddServiceSuccessState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Service added successfully'),
              backgroundColor: AppThemeDark.greenColor,
            ),
          );
        } else if (state is UpdateServiceSuccessState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Service updated successfully'),
              backgroundColor: AppThemeDark.greenColor,
            ),
          );
        } else if (state is DeleteServiceSuccessState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Service deleted successfully'),
              backgroundColor: Colors.red,
            ),
          );
        } else if (state is ServiceErrorState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      builder: (context, state) {
        final cubit = context.read<ServiceCubit>();
        final services = cubit.servicesList;

        return Scaffold(
          backgroundColor: AppThemeDark.primaryColor,
          appBar: AppBar(
            backgroundColor: AppThemeDark.primaryColor,
            elevation: 0,
            title: Text(
              'Service Management',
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
                      _showAddServiceDialog(context);
                    },
                    child: Text(
                      '+ Add Service',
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
          body: state is ServiceLoadingState && services.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.all(context.paddingMedium),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: context.isMobile ? 1 : 2,
                        childAspectRatio: context.isMobile ? 1.3 : 0.85,
                        crossAxisSpacing: context.paddingMedium,
                        mainAxisSpacing: context.paddingMedium,
                      ),
                      itemCount: services.length,
                      itemBuilder: (context, index) {
                        return ServiceCard(
                          service: services[index],
                          onEdit: () =>
                              _showEditServiceDialog(context, services[index]),
                          onDelete: () {
                            context.read<ServiceCubit>().intend(
                              event: DeleteServiceIntend(),
                              id: services[index].id,
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
        );
      },
    );
  }

  void _showAddServiceDialog(BuildContext context) {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final imageController = TextEditingController();
    final descController = TextEditingController();
    bool isActive = true;
    String vehicleType = 'any';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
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
                'Add Service',
                style: TextStyle(
                  color: AppThemeDark.textColor,
                  fontSize: context.fontMedium,
                ),
              ),
              content: SingleChildScrollView(
                child: ServiceFormFields(
                  nameController: nameController,
                  priceController: priceController,
                  imageController: imageController,
                  descriptionController: descController,
                  vehicleType: vehicleType,
                  vehicleTypes: _vehicleTypes,
                  onVehicleTypeChanged: (value) {
                    if (value != null) {
                      setState(() => vehicleType = value);
                    }
                  },
                  isActive: isActive,
                  onActiveChanged: (value) {
                    setState(() {
                      isActive = value;
                    });
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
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
                    backgroundColor: AppThemeDark.focusAndButtonColor,
                  ),
                  onPressed: () {
                    final dto = ServiceDTO(
                      id: '',
                      name: nameController.text,
                      price: double.tryParse(priceController.text) ?? 0.0,
                      imageUrl: imageController.text.trim(),
                      isActive: isActive,
                      description: descController.text,
                      vehicleType: vehicleType,
                    );
                    context.read<ServiceCubit>().intend(
                      event: AddServiceIntend(),
                      dto: dto,
                    );
                    Navigator.pop(context);
                  },
                  child: Text(
                    'Add',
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

  void _showEditServiceDialog(BuildContext context, ServiceEntity service) {
    final nameController = TextEditingController(text: service.name);
    final priceController = TextEditingController(
      text: service.price.toString(),
    );
    final imageController = TextEditingController(text: service.imageUrl);
    final descController = TextEditingController(text: service.description);
    bool isActive = service.isActive;
    String vehicleType = _vehicleTypes.firstWhere(
      (type) => type.toLowerCase() == service.vehicleType.trim().toLowerCase(),
      orElse: () => 'any',
    );

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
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
                'Edit Service',
                style: TextStyle(
                  color: AppThemeDark.textColor,
                  fontSize: context.fontMedium,
                ),
              ),
              content: SingleChildScrollView(
                child: ServiceFormFields(
                  nameController: nameController,
                  priceController: priceController,
                  imageController: imageController,
                  descriptionController: descController,
                  vehicleType: vehicleType,
                  vehicleTypes: _vehicleTypes,
                  onVehicleTypeChanged: (value) {
                    if (value != null) {
                      setState(() => vehicleType = value);
                    }
                  },
                  isActive: isActive,
                  onActiveChanged: (value) {
                    setState(() {
                      isActive = value;
                    });
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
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
                    backgroundColor: AppThemeDark.focusAndButtonColor,
                  ),
                  onPressed: () {
                    final dto = ServiceDTO(
                      id: service.id,
                      name: nameController.text,
                      price: double.tryParse(priceController.text) ?? 0.0,
                      imageUrl: imageController.text.trim(),
                      isActive: isActive,
                      description: descController.text,
                      vehicleType: vehicleType,
                    );
                    context.read<ServiceCubit>().intend(
                      event: UpdateServiceIntend(),
                      id: service.id,
                      dto: dto,
                    );
                    Navigator.pop(context);
                  },
                  child: Text(
                    'Save',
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
