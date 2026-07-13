import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/extension/responsive_extension.dart';
import 'package:motory_project/features/feat_admin_screens/data/dto/service_dto.dart';
import 'package:motory_project/features/feat_admin_screens/domain/entity/service_entity.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view_model/service_cubit.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view_model/service_cubit_states.dart';

class ServiceManagementScreen extends StatefulWidget {
  const ServiceManagementScreen({super.key});

  @override
  State<ServiceManagementScreen> createState() =>
      _ServiceManagementScreenState();
}

class _ServiceManagementScreenState extends State<ServiceManagementScreen> {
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
                        childAspectRatio: 0.85,
                        crossAxisSpacing: context.paddingMedium,
                        mainAxisSpacing: context.paddingMedium,
                      ),
                      itemCount: services.length,
                      itemBuilder: (context, index) {
                        return _buildServiceCard(context, services[index]);
                      },
                    ),
                  ),
                ),
        );
      },
    );
  }

  Widget _buildServiceCard(BuildContext context, ServiceEntity service) {
    return Container(
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppThemeDark.pink.withOpacity(0.18),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
              ),
              color: AppThemeDark.primaryColor,
            ),
            child: Stack(
              children: [
                Image.network(
                  service.imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: 120,
                  errorBuilder: (_, __, ___) {
                    return Container(
                      color: AppThemeDark.primaryColor,
                      child: Icon(
                        Icons.image,
                        color: AppThemeDark.itemColor,
                        size: 40,
                      ),
                    );
                  },
                ),
                // Status Badge
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.paddingSmall,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: service.isActive
                          ? AppThemeDark.greenColor.withOpacity(0.16)
                          : AppThemeDark.redColor.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: service.isActive
                            ? AppThemeDark.greenColor.withOpacity(0.35)
                            : AppThemeDark.redColor.withOpacity(0.35),
                      ),
                    ),
                    child: Text(
                      service.isActive ? 'Active' : 'Inactive',
                      style: TextStyle(
                        color: service.isActive
                            ? AppThemeDark.greenColor
                            : AppThemeDark.redColor,
                        fontSize: context.fontSmall,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(context.paddingSmall),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Service Name
                  Text(
                    service.name,
                    style: TextStyle(
                      color: AppThemeDark.textColor,
                      fontSize: context.fontMedium,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),
                  // Price
                  Text(
                    '\$${service.price.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: AppThemeDark.pink,
                      fontSize: context.fontMedium,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: context.paddingSmall),
                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 35,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppThemeDark.pink,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              _showEditServiceDialog(context, service);
                            },
                            child: Text(
                              'Edit',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: context.fontSmall,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: context.paddingSmall),
                      Expanded(
                        child: SizedBox(
                          height: 35,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppThemeDark.redColor,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              context.read<ServiceCubit>().intend(
                                event: DeleteServiceIntend(),
                                id: service.id,
                              );
                            },
                            child: Text(
                              'Delete',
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
            ),
          ),
        ],
      ),
    );
  }

  void _showAddServiceDialog(BuildContext context) {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final imageController = TextEditingController();
    final descController = TextEditingController();
    bool isActive = true;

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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildDialogTextField(
                      context,
                      'Service Name',
                      nameController,
                    ),
                    SizedBox(height: context.paddingSmall),
                    _buildDialogTextField(context, 'Price', priceController),
                    SizedBox(height: context.paddingSmall),
                    _buildDialogTextField(
                      context,
                      'Image URL',
                      imageController,
                    ),
                    SizedBox(height: context.paddingSmall),
                    _buildDialogTextField(
                      context,
                      'Description',
                      descController,
                    ),
                    SizedBox(height: context.paddingMedium),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Status: ${isActive ? 'Active' : 'Inactive'}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: context.fontSmall,
                          ),
                        ),
                        Switch(
                          value: isActive,
                          onChanged: (value) {
                            setState(() {
                              isActive = value;
                            });
                          },
                          activeColor: AppThemeDark.greenColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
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
                    backgroundColor: AppThemeDark.focusAndButtonColor,
                  ),
                  onPressed: () {
                    final dto = ServiceDTO(
                      id: '',
                      name: nameController.text,
                      price: double.tryParse(priceController.text) ?? 0.0,
                      imageUrl: imageController.text,
                      isActive: isActive,
                      description: descController.text,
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildDialogTextField(
                      context,
                      'Service Name',
                      nameController,
                    ),
                    SizedBox(height: context.paddingSmall),
                    _buildDialogTextField(context, 'Price', priceController),
                    SizedBox(height: context.paddingSmall),
                    _buildDialogTextField(
                      context,
                      'Image URL',
                      imageController,
                    ),
                    SizedBox(height: context.paddingSmall),
                    _buildDialogTextField(
                      context,
                      'Description',
                      descController,
                    ),
                    SizedBox(height: context.paddingMedium),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Status: ${isActive ? 'Active' : 'Inactive'}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: context.fontSmall,
                          ),
                        ),
                        Switch(
                          value: isActive,
                          onChanged: (value) {
                            setState(() {
                              isActive = value;
                            });
                          },
                          activeColor: AppThemeDark.greenColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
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
                    backgroundColor: AppThemeDark.focusAndButtonColor,
                  ),
                  onPressed: () {
                    final dto = ServiceDTO(
                      id: service.id,
                      name: nameController.text,
                      price: double.tryParse(priceController.text) ?? 0.0,
                      imageUrl: imageController.text,
                      isActive: isActive,
                      description: descController.text,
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

  Widget _buildDialogTextField(
    BuildContext context,
    String label,
    TextEditingController controller,
  ) {
    return TextField(
      controller: controller,
      style: TextStyle(
        color: AppThemeDark.textColor,
        fontSize: context.fontSmall,
      ),
      decoration: InputDecoration(
        hintText: label,
        hintStyle: TextStyle(
          color: AppThemeDark.textColor,
          fontSize: context.fontSmall,
        ),
        filled: true,
        fillColor: AppThemeDark.itemColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppThemeDark.pink.withOpacity(0.18)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppThemeDark.pink.withOpacity(0.18)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppThemeDark.pink),
        ),
      ),
    );
  }
}
