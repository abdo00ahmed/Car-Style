import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/localization/app_localizations.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/view/cart_screen.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/view_model/add_to_cart_cubit.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/view_model/add_to_cart_states.dart';

class CustomerHomeHeader extends StatelessWidget {
  final String? selectedLocation;
  final VoidCallback onSelectLocation;

  const CustomerHomeHeader({
    super.key,
    required this.selectedLocation,
    required this.onSelectLocation,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: GestureDetector(
            onTap: onSelectLocation,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.near_me,
                      size: 14,
                      color: AppThemeDark.focusAndButtonColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      context.tr('booking_at'),
                      style: TextStyle(
                        color: AppThemeDark.textColor.withOpacity(0.6),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        selectedLocation ?? context.tr('default_address'),
                        style: TextStyle(
                          color: AppThemeDark.textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: AppThemeDark.textColor,
                      size: 20,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        BlocBuilder<CartCubit, CartState>(
          builder: (context, cartState) {
            final count = cartState.totalItemsCount;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppThemeDark.itemColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppThemeDark.textColor.withOpacity(0.08),
                    ),
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.shopping_bag_outlined,
                      color: AppThemeDark.textColor,
                      size: 22,
                    ),
                    tooltip: context.tr('shopping_cart'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CartScreen()),
                      );
                    },
                  ),
                ),
                if (count > 0)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: AppThemeDark.focusAndButtonColor,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 20,
                        minHeight: 20,
                      ),
                      child: Center(
                        child: Text(
                          '$count',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
