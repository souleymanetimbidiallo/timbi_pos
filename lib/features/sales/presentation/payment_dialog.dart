import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money_formatter.dart';
import '../domain/sale.dart';

enum PaymentMethod {
  cash,
  orangeMoney,
}

class PaymentDialog extends StatefulWidget {
  final int total;

  const PaymentDialog({
    super.key,
    required this.total,
  });

  @override
  State<PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<PaymentDialog> {
  static const String orangeMoneyMerchantCode = '123456';

  PaymentMethod selectedMethod = PaymentMethod.cash;
  final receivedAmountController = TextEditingController();

  int get receivedAmount {
    return int.tryParse(
      receivedAmountController.text.replaceAll(' ', ''),
    ) ??
        0;
  }

  int get changeAmount {
    final change = receivedAmount - widget.total;
    return change < 0 ? 0 : change;
  }

  bool get canConfirm {
    if (selectedMethod == PaymentMethod.orangeMoney) return true;
    return receivedAmount >= widget.total;
  }

  @override
  void initState() {
    super.initState();
    receivedAmountController.text = widget.total.toString();
  }

  @override
  void dispose() {
    receivedAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 520,
          maxHeight: 650,
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Spacer(),
                    const Text(
                      'Paiement',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFEDEDED)),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Total à payer',
                        style: TextStyle(
                          color: Color(0xFF374151),
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        formatGnf(widget.total),
                        style: const TextStyle(
                          color: AppTheme.primary,
                          fontSize: 42,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Méthode de paiement',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _PaymentMethodButton(
                        label: 'Espèces',
                        icon: Icons.payments_outlined,
                        selected: selectedMethod == PaymentMethod.cash,
                        onTap: () {
                          setState(() {
                            selectedMethod = PaymentMethod.cash;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _PaymentMethodButton(
                        label: 'Orange Money',
                        icon: Icons.phone_android,
                        selected: selectedMethod == PaymentMethod.orangeMoney,
                        onTap: () {
                          setState(() {
                            selectedMethod = PaymentMethod.orangeMoney;
                          });
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                if (selectedMethod == PaymentMethod.cash) ...[
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Montant reçu',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: receivedAmountController,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      suffixText: 'GNF',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFFAF2),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFC9EBD3)),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Monnaie à rendre',
                          style: TextStyle(
                            color: Color(0xFF166534),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          formatGnf(changeAmount),
                          style: const TextStyle(
                            color: Color(0xFF166534),
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                if (selectedMethod == PaymentMethod.orangeMoney) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFFFD7A8)),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.phone_android,
                          color: AppTheme.primary,
                          size: 42,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Code marchand Orange Money',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SelectableText(
                          orangeMoneyMerchantCode,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Dictez ce code au client, puis confirmez la vente après réception du paiement.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF6B7280),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 62,
                  child: FilledButton.icon(
                    onPressed: canConfirm
                        ? () {
                      Navigator.pop(
                        context,
                        selectedMethod == PaymentMethod.cash
                            ? SalePaymentMethod.cash
                            : SalePaymentMethod.orangeMoney,
                      );
                    }
                        : null,
                    icon: const Icon(Icons.account_balance_wallet),
                    label: const Text(
                      'CONFIRMER',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PaymentMethodButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentMethodButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: selected ? AppTheme.primary : const Color(0xFF111827),
        side: BorderSide(
          color: selected ? AppTheme.primary : const Color(0xFFE5E7EB),
        ),
        padding: const EdgeInsets.symmetric(vertical: 22),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}