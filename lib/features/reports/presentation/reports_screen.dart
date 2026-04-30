import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart' as app_date;
import '../../../core/utils/money_formatter.dart';
import '../../../core/widgets/app_shell.dart';
import '../../sales/domain/sale.dart';
import '../../sales/presentation/sales_controller.dart';

final selectedReportsDateProvider =
StateProvider<DateTime>((ref) => DateTime.now());

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salesAsync = ref.watch(salesControllerProvider);
    final selectedDate = ref.watch(selectedReportsDateProvider);

    return AppShell(
      subtitle: 'Rapports',
      currentIndex: 3,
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
          final averageCart = salesCount == 0 ? 0 : total ~/ salesCount;

          int cashTotal = 0;
          int orangeMoneyTotal = 0;

          final productCounts = <String, int>{};
          final salesByHour = <int, int>{};

          for (final sale in filteredSales) {
            if (sale.paymentMethod == SalePaymentMethod.cash) {
              cashTotal += sale.total;
            } else {
              orangeMoneyTotal += sale.total;
            }

            final hour = sale.createdAt.hour;
            salesByHour[hour] = (salesByHour[hour] ?? 0) + sale.total;

            for (final item in sale.items) {
              productCounts[item.productName] =
                  (productCounts[item.productName] ?? 0) + item.quantity;
            }
          }

          final topProducts = productCounts.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));

          final bestHour = salesByHour.entries.isEmpty
              ? null
              : (salesByHour.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value)))
              .first;

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Rapports',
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
                          ref.read(selectedReportsDateProvider.notifier).state =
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
                      child: _MetricCard(
                        title: 'Chiffre du jour',
                        value: formatGnf(total),
                        icon: Icons.account_balance_wallet,
                        color: AppTheme.primary,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _MetricCard(
                        title: 'Nombre de ventes',
                        value: '$salesCount',
                        icon: Icons.shopping_cart,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _MetricCard(
                        title: 'Panier moyen',
                        value: formatGnf(averageCart),
                        icon: Icons.bar_chart,
                        color: Colors.purple,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _MetricCard(
                        title: 'Meilleure heure',
                        value: bestHour == null ? '-' : '${bestHour.key}h',
                        icon: Icons.trending_up,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: _PaymentBreakdownCard(
                          cashTotal: cashTotal,
                          orangeMoneyTotal: orangeMoneyTotal,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        flex: 3,
                        child: _TopProductsCard(
                          products: topProducts.take(5).toList(),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        flex: 3,
                        child: _SalesByHourCard(
                          salesByHour: salesByHour,
                        ),
                      ),
                    ],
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

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 130,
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF4B5563),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 26,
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

class _PaymentBreakdownCard extends StatelessWidget {
  final int cashTotal;
  final int orangeMoneyTotal;

  const _PaymentBreakdownCard({
    required this.cashTotal,
    required this.orangeMoneyTotal,
  });

  @override
  Widget build(BuildContext context) {
    final total = cashTotal + orangeMoneyTotal;

    final cashPercent = total == 0 ? 0 : ((cashTotal / total) * 100).round();
    final orangePercent =
    total == 0 ? 0 : ((orangeMoneyTotal / total) * 100).round();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Paiements',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 24),
          _PaymentLine(
            label: 'Espèces',
            value: formatGnf(cashTotal),
            percent: '$cashPercent%',
            color: Colors.green,
            icon: Icons.payments,
          ),
          const SizedBox(height: 20),
          _PaymentLine(
            label: 'Orange Money',
            value: formatGnf(orangeMoneyTotal),
            percent: '$orangePercent%',
            color: Colors.orange,
            icon: Icons.phone_android,
          ),
          const Spacer(),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : cashTotal / total,
              minHeight: 12,
              backgroundColor: Colors.orange.withOpacity(0.18),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Vert = espèces, orange = Orange Money',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Color(0xFF6B7280),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentLine extends StatelessWidget {
  final String label;
  final String value;
  final String percent;
  final Color color;
  final IconData icon;

  const _PaymentLine({
    required this.label,
    required this.value,
    required this.percent,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: color.withOpacity(0.12),
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 3),
              Text(
                percent,
                style: const TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _TopProductsCard extends StatelessWidget {
  final List<MapEntry<String, int>> products;

  const _TopProductsCard({
    required this.products,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Top produits',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: products.isEmpty
                ? const Center(
              child: Text('Aucun produit vendu'),
            )
                : ListView.separated(
              itemCount: products.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final product = products[index];

                return Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: const Color(0xFFFFF1E8),
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        product.key,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '${product.value}',
                      style: const TextStyle(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SalesByHourCard extends StatelessWidget {
  final Map<int, int> salesByHour;

  const _SalesByHourCard({
    required this.salesByHour,
  });

  @override
  Widget build(BuildContext context) {
    final hours = salesByHour.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    final maxAmount = hours.isEmpty
        ? 0
        : hours.map((entry) => entry.value).reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ventes par heure',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: hours.isEmpty
                ? const Center(
              child: Text('Aucune vente par heure'),
            )
                : ListView.separated(
              itemCount: hours.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final entry = hours[index];
                final progress =
                maxAmount == 0 ? 0.0 : entry.value / maxAmount;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${entry.key.toString().padLeft(2, '0')}h',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          formatGnf(entry.value),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor:
                        AppTheme.primary.withOpacity(0.12),
                        valueColor:
                        const AlwaysStoppedAnimation<Color>(
                          AppTheme.primary,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _SummaryLine({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: color.withOpacity(0.12),
          child: Icon(icon, color: color, size: 26),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: const Color(0xFFEDEDED)),
  );
}