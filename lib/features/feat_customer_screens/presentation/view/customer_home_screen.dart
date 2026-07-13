import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/extension/responsive_extension.dart';
import 'package:motory_project/features/feat_admin_screens/domain/entity/service_entity.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view_model/service_cubit.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view_model/service_cubit_states.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit_states.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<ServiceCubit>().intend(event: GetAllServicesIntend());
    });
  }

  List<ServiceEntity> services = [];

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ServiceCubit, ServiceCubitStates>(
      builder: (BuildContext context, ServiceCubitStates state) {
        if (state is ServiceLoadingState) {
          return Center(child: const CircularProgressIndicator());
        } else if (state is ServiceErrorState) {
          return Center(child: Text('${state.message}'));
        } else {
          return BlocListener<OrderCubit, OrderCubitStates>(
            listener: (BuildContext context, OrderCubitStates state) {
              if (state is AddOrderSuccessState) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Order placed successfully!'),
                    backgroundColor: Colors.green,
                  ),
                );
              } else if (state is OrderErrorState) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: Scaffold(
              backgroundColor: AppThemeDark.primaryColor,
              appBar: AppBar(
                backgroundColor: AppThemeDark.primaryColor,
                elevation: 3,
                title: Text(
                  'Available Services',
                  style: TextStyle(
                    color: AppThemeDark.textColor,
                    fontSize: context.fontLarge,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              body: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(context.paddingMedium),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Welcome Message
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(context.paddingMedium),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppThemeDark.focusAndButtonColor,
                              AppThemeDark.pink,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome Back! 👋',
                              style: TextStyle(
                                color: AppThemeDark.textColor,
                                fontSize: context.fontMedium,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: context.paddingSmall),
                            Text(
                              'Choose a service and book now',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: context.fontSmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: context.paddingMedium),
                      // Services Grid
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: context.isMobile ? 2 : 3,
                          childAspectRatio: 0.9,
                          crossAxisSpacing: context.paddingSmall,
                          mainAxisSpacing: context.paddingSmall,
                        ),
                        itemCount: services.length,
                        itemBuilder: (context, index) {
                          return _buildServiceCard(context, services[index]);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
      },
      listener: (BuildContext context, ServiceCubitStates state) {
        if (state is GetAllServicesSuccessState) {
          services = state.services;
        }
      },
    );
  }

  Widget _buildServiceCard(BuildContext context, ServiceEntity service) {
    return GestureDetector(
      onTap: () {
        _showOrderConfirmationDialog(context, service);
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppThemeDark.itemColor.withOpacity(0.7),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppThemeDark.itemColor, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Service Image
            Container(
              height: 100,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: AppThemeDark.itemColor, width: 1),
                borderRadius: const BorderRadius.all(Radius.circular(12)),
                color: AppThemeDark.itemColor.withOpacity(0.5),
              ),
              child: Stack(
                children: [
                  Image.network(
                    service.imageUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: 100,
                    errorBuilder: (_, __, ___) {
                      return Container(
                        color: AppThemeDark.itemColor,
                        child: const Icon(
                          Icons.image,
                          color: Colors.grey,
                          size: 30,
                        ),
                      );
                    },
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
                        fontSize: context.fontSmall,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: context.paddingSmall / 2),
                    // Description
                    Expanded(
                      child: Text(
                        service.description,
                        style: TextStyle(
                          color: AppThemeDark.textColor,
                          fontSize: 10,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Spacer(),
                    // Price
                    Text(
                      '\$${service.price.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: AppThemeDark.focusAndButtonColor,
                        fontSize: context.fontMedium,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showOrderConfirmationDialog(
    BuildContext context,
    ServiceEntity service,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppThemeDark.secondaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            'Confirm Order',
            style: TextStyle(
              color: AppThemeDark.textColor,
              fontSize: context.fontMedium,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Do you want to order this service?',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: context.fontSmall,
                ),
              ),
              SizedBox(height: context.paddingMedium),
              Container(
                padding: EdgeInsets.all(context.paddingSmall),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A0A18),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF2A2A4A)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      style: TextStyle(
                        color: AppThemeDark.textColor,
                        fontSize: context.fontSmall,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: context.paddingSmall / 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Price:',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: context.fontSmall,
                          ),
                        ),
                        Text(
                          '\$${service.price.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: AppThemeDark.focusAndButtonColor,
                            fontSize: context.fontSmall,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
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
                context.read<OrderCubit>().intend(
                  event: AddOrderIntend(),
                  price: service.price,
                  type: service.name,
                );
              },
              child: BlocBuilder<OrderCubit, OrderCubitStates>(
                builder: (BuildContext context, OrderCubitStates state) {
                  if (state is OrderLoadingState) {
                    return const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    );
                  }
                  return Text(
                    'Order Now',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: context.fontSmall,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
