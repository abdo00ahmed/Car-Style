import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/view_model/add_to_cart_cubit.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/view_model/cart_item.dart';

class CartItemCard extends StatelessWidget {
  final CartItem item;

  const CartItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppThemeDark.textColor.withOpacity(0.06)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: AppThemeDark.primaryColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: item.service.imageUrl.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      item.service.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.build_circle,
                        color: AppThemeDark.focusAndButtonColor,
                        size: 32,
                      ),
                    ),
                  )
                : Icon(
                    Icons.build_circle,
                    color: AppThemeDark.focusAndButtonColor,
                    size: 32,
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.service.name,
                  style: TextStyle(
                    color: AppThemeDark.textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  '\$${item.service.price.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: AppThemeDark.focusAndButtonColor,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              InkWell(
                onTap: () {
                  context.read<CartCubit>().updateQuantity(
                    item.service.id,
                    item.quantity - 1,
                  );
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppThemeDark.primaryColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppThemeDark.textColor.withOpacity(0.1),
                    ),
                  ),
                  child: Icon(
                    item.quantity > 1 ? Icons.remove : Icons.delete_outline,
                    size: 16,
                    color: item.quantity > 1
                        ? AppThemeDark.textColor
                        : AppThemeDark.redColor,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  '${item.quantity}',
                  style: TextStyle(
                    color: AppThemeDark.textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              InkWell(
                onTap: () {
                  context.read<CartCubit>().updateQuantity(
                    item.service.id,
                    item.quantity + 1,
                  );
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppThemeDark.focusAndButtonColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.add, size: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
