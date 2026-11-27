part of '../payment_screen.dart';

mixin _PaymentMethodWidgets on State<PaymentScreen> {
  int get _selectedPaymentMethod;
  set _selectedPaymentMethod(int value);
  bool get _isProcessingPayment;
  double get _grandTotal;
  void _onConfirmPayment();

  Widget _buildPaymentMethodOptions(BuildContext context) {
    return Column(
      children: [
        _buildPaymentMethodTile(
          index: 0,
          title: context.tr('credit_debit_card'),
          icon: Icons.credit_card_rounded,
        ),
        const SizedBox(height: 10),
        _buildPaymentMethodTile(
          index: 1,
          title: context.tr('cash_on_delivery'),
          icon: Icons.payments_outlined,
        ),
        const SizedBox(height: 10),
        _buildPaymentMethodTile(
          index: 2,
          title: context.tr('digital_wallet'),
          icon: Icons.account_balance_wallet_outlined,
        ),
      ],
    );
  }

  Widget _buildPaymentMethodTile({
    required int index,
    required String title,
    required IconData icon,
  }) {
    final isSelected = _selectedPaymentMethod == index;
    return InkWell(
      onTap: () => setState(() => _selectedPaymentMethod = index),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppThemeDark.focusAndButtonColor.withOpacity(0.12)
              : AppThemeDark.itemColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppThemeDark.focusAndButtonColor
                : AppThemeDark.textColor.withOpacity(0.06),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppThemeDark.focusAndButtonColor
                    : AppThemeDark.primaryColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : AppThemeDark.textColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: AppThemeDark.textColor,
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected
                  ? AppThemeDark.focusAndButtonColor
                  : AppThemeDark.textColor.withOpacity(0.3),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCashInstructions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppThemeDark.focusAndButtonColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppThemeDark.focusAndButtonColor.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            color: AppThemeDark.focusAndButtonColor,
            size: 28,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              context.tr('cash_instructions'),
              style: TextStyle(
                color: AppThemeDark.textColor,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHostedCheckoutInstructions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppThemeDark.textColor.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppThemeDark.focusAndButtonColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.lock_outline,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Secure hosted checkout',
                  style: TextStyle(
                    color: AppThemeDark.textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'After your order is created, you will continue to the payment provider to complete payment.',
                  style: TextStyle(
                    color: AppThemeDark.textColor.withOpacity(0.6),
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

  Widget _buildConfirmButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppThemeDark.focusAndButtonColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 2,
        ),
        onPressed: _isProcessingPayment ? null : _onConfirmPayment,
        child: _isProcessingPayment
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                '${context.tr('pay_now')} (\$${_grandTotal.toStringAsFixed(2)})',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}
