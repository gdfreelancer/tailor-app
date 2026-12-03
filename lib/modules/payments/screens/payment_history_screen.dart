import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../orders/services/order_store.dart';
import '../models/payment_transaction.dart';
import '../services/payment_store.dart';
import 'payment_receipt_screen.dart';

class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({super.key});
  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  @override
  Widget build(BuildContext context) {
    final rows = PaymentStore.instance.transactions;
    return Scaffold(
      appBar: AppBar(title: const Text('Transaction history')),
      body: rows.isEmpty
          ? const Center(child: Text('No transactions recorded yet.'))
          : ListView.separated(
              padding: const EdgeInsets.all(18),
              itemCount: rows.length,
              separatorBuilder: (_, __) => const SizedBox(height: 9),
              itemBuilder: (context, index) {
                final transaction = rows[index];
                final isRefund = transaction.type == PaymentType.refund;
                return ListTile(
                  tileColor: AppColors.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.background,
                    child: FaIcon(
                      isRefund ? FontAwesomeIcons.arrowRotateLeft : FontAwesomeIcons.wallet,
                      color: isRefund ? AppColors.danger : AppColors.olive,
                      size: 14,
                    ),
                  ),
                  title: Text(
                    OrderStore.instance.customerName(transaction.customerId),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                  subtitle: Text(
                    '${transaction.orderId} • ${transaction.method} • ${transaction.date.day}/${transaction.date.month}/${transaction.date.year}',
                    style: const TextStyle(fontSize: 10, color: AppColors.muted),
                  ),
                  trailing: Text(
                    '${isRefund ? '-' : '+'}₹${transaction.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: isRefund ? AppColors.danger : AppColors.olive,
                    ),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => PaymentReceiptScreen(transaction: transaction)),
                    ).then((_) {
                      if (mounted) setState(() {});
                    });
                  },
                );
              },
            ),
    );
  }
}
