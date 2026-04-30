import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart' as app_date;
import '../../../core/utils/money_formatter.dart';
import '../../../core/widgets/app_shell.dart';
import '../../sales/domain/sale.dart';
import '../../sales/presentation/sales_controller.dart';
import 'sale_detail_dialog.dart';

final selectedHistoryDateProvider =
StateProvider<DateTime>((ref) => DateTime.now());

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salesAsync = ref.watch(salesControllerProvider);
    final selectedDate = ref.watch(selectedHistoryDateProvider);

    return AppShell(
      subtitle: 'Historique',
      currentIndex: 1,
      child: salesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('Erreur : $error')),
        data: (sales) {
          final filteredSales = sales.where((sale) {
            return app_date.isSameDay(sale.createdAt, selectedDate);
          }).toList();

          final total = filteredSales.fold<int>(
            0,
                (sum, sale) => sum + sale.total,
          );

          final salesCount = filteredSales.length;

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Ventes du jour',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Spacer(),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final pickedDate = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2024),
                          lastDate: DateTime.now(),
                        );

                        if (pickedDate != null) {
                          ref.read(selectedHistoryDateProvider.notifier).state =
                              pickedDate;
                        }
                      },
                      icon: const Icon(Icons.calendar_month),
                      label: Text(app_date.formatDateLabel(selectedDate)),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        title: 'Total du jour',
                        value: formatGnf(total),
                        icon: Icons.account_balance_wallet,
                        color: AppTheme.primary,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _SummaryCard(
                        title: 'Nombre de ventes',
                        value: '$salesCount',
                        icon: Icons.shopping_cart,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'Liste des ventes',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: filteredSales.isEmpty
                      ? const Center(
                    child: Text(
                      'Aucune vente enregistrée pour cette date',
                    ),
                  )
                      : ListView.separated(
                    itemCount: filteredSales.length,
                    separatorBuilder: (_, __) =>
                    const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final sale = filteredSales[index];
                      return _SaleRow(sale: sale);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 130, // aligné avec MetricCard
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.18)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: color.withOpacity(0.15),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),

          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF4B5563),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SaleRow extends StatelessWidget {
  final Sale sale;

  const _SaleRow({
    required this.sale,
  });

  @override
  Widget build(BuildContext context) {
    final hour = sale.createdAt.hour.toString().padLeft(2, '0');
    final minute = sale.createdAt.minute.toString().padLeft(2, '0');

    final paymentLabel = sale.paymentMethod == SalePaymentMethod.cash
        ? 'Espèces'
        : 'Orange Money';

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        showDialog(
          context: context,
          builder: (_) => SaleDetailDialog(sale: sale),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEDEDED)),
        ),
        child: Row(
          children: [
            Icon(Icons.access_time, color: Colors.grey.shade600),
            const SizedBox(width: 12),
            Text(
              '$hour:$minute',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 40),
            const Icon(Icons.shopping_bag_outlined, color: AppTheme.primary),
            const SizedBox(width: 12),
            Text(
              '${sale.itemCount} articles',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            Text(
              formatGnf(sale.total),
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
            ),
            const SizedBox(width: 40),
            Chip(
              label: Text(paymentLabel),
              backgroundColor: sale.paymentMethod == SalePaymentMethod.cash
                  ? const Color(0xFFEFFAF2)
                  : const Color(0xFFEFF6FF),
            ),
            const SizedBox(width: 12),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}