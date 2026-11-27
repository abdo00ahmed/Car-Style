part of '../payment_screen.dart';

mixin _PaymentOrderWidgets on State<PaymentScreen> {
  String? get _selectedVehicle;
  List<OrderItemEntity> get _orderItems;
  double get _subtotal;
  double get _deliveryFee;
  double get _grandTotal;
  TextEditingController get _addressController;
  TextEditingController get _phoneController;
  TextEditingController get _notesController;

  Widget _buildOrderSummaryCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppThemeDark.textColor.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Vehicle indicator
          if (_selectedVehicle != null) ...[
            Row(
              children: [
                Icon(
                  Icons.directions_car,
                  color: AppThemeDark.focusAndButtonColor,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${context.tr('vehicle_details')}: $_selectedVehicle',
                    style: TextStyle(
                      color: AppThemeDark.textColor.withOpacity(0.8),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
          ],

          // Items list
          ..._orderItems.map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${item.name} ${item.quantity > 1 ? "x${item.quantity}" : ""}',
                      style: TextStyle(
                        color: AppThemeDark.textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Text(
                    '\$${item.totalPrice.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: AppThemeDark.textColor,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Divider(height: 24),

          // Subtotal & Fee
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr('subtotal'),
                style: TextStyle(
                  color: AppThemeDark.textColor.withOpacity(0.7),
                  fontSize: 13,
                ),
              ),
              Text(
                '\$${_subtotal.toStringAsFixed(2)}',
                style: TextStyle(
                  color: AppThemeDark.textColor.withOpacity(0.8),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (_deliveryFee > 0) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.tr('delivery_fee'),
                  style: TextStyle(
                    color: AppThemeDark.textColor.withOpacity(0.7),
                    fontSize: 13,
                  ),
                ),
                Text(
                  '\$${_deliveryFee.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: AppThemeDark.textColor.withOpacity(0.8),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr('total'),
                style: TextStyle(
                  color: AppThemeDark.textColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '\$${_grandTotal.toStringAsFixed(2)}',
                style: TextStyle(
                  color: AppThemeDark.focusAndButtonColor,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryAndContactCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppThemeDark.textColor.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Address field
          Text(
            context.tr('delivery_address'),
            style: TextStyle(
              color: AppThemeDark.textColor.withOpacity(0.7),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _addressController,
            style: TextStyle(color: AppThemeDark.textColor, fontSize: 14),
            decoration: InputDecoration(
              prefixIcon: Icon(
                Icons.location_on,
                color: AppThemeDark.focusAndButtonColor,
                size: 20,
              ),
              hintText: context.tr('enter_address'),
              hintStyle: TextStyle(
                color: AppThemeDark.textColor.withOpacity(0.4),
                fontSize: 13,
              ),
              filled: true,
              fillColor: AppThemeDark.primaryColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Contact phone field
          Text(
            context.tr('contact_phone'),
            style: TextStyle(
              color: AppThemeDark.textColor.withOpacity(0.7),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            style: TextStyle(color: AppThemeDark.textColor, fontSize: 14),
            decoration: InputDecoration(
              prefixIcon: Icon(
                Icons.phone,
                color: AppThemeDark.focusAndButtonColor,
                size: 20,
              ),
              hintText: context.tr('enter_phone'),
              hintStyle: TextStyle(
                color: AppThemeDark.textColor.withOpacity(0.4),
                fontSize: 13,
              ),
              filled: true,
              fillColor: AppThemeDark.primaryColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Notes field
          Text(
            context.tr('order_notes'),
            style: TextStyle(
              color: AppThemeDark.textColor.withOpacity(0.7),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _notesController,
            style: TextStyle(color: AppThemeDark.textColor, fontSize: 14),
            maxLines: 2,
            decoration: InputDecoration(
              hintText: context.tr('notes_placeholder'),
              hintStyle: TextStyle(
                color: AppThemeDark.textColor.withOpacity(0.4),
                fontSize: 13,
              ),
              filled: true,
              fillColor: AppThemeDark.primaryColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
