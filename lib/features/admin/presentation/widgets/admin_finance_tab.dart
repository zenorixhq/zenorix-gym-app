import 'dart:io';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/features/admin/models/admin_models.dart';
import 'package:fitnessapp/features/admin/presentation/widgets/admin_ui_components.dart';
import 'package:fitnessapp/features/admin/services/admin_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class AdminFinanceTab extends StatefulWidget {
  const AdminFinanceTab({super.key});

  @override
  State<AdminFinanceTab> createState() => _AdminFinanceTabState();
}

class _AdminFinanceTabState extends State<AdminFinanceTab> {
  String? _selectedTxId;

  void _openRecordPaymentModal() {
    final members = AdminService.membersNotifier.value;
    var selectedMember = members.isNotEmpty ? members.first.name : 'Arjun Rao';
    var source = 'Membership';
    var status = 'Received';
    final amountCtrl = TextEditingController(text: '2500');

    showAdminModal(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Record payment',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w600,
                fontFamily: 'ClashDisplay',
                color: AdminTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            const Text('Member', style: TextStyle(fontSize: 12.5, color: AdminTheme.textSecondary)),
            const SizedBox(height: 6),
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: const Color(0xFFD6D1DD)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedMember,
                  isExpanded: true,
                  items: members
                      .map((m) => DropdownMenuItem(value: m.name, child: Text(m.name)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => selectedMember = v);
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Revenue source', style: TextStyle(fontSize: 12.5, color: AdminTheme.textSecondary)),
            const SizedBox(height: 6),
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: const Color(0xFFD6D1DD)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: source,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: 'Membership', child: Text('Membership')),
                    DropdownMenuItem(value: 'PT', child: Text('PT')),
                    DropdownMenuItem(value: 'Classes', child: Text('Classes')),
                    DropdownMenuItem(value: 'Store', child: Text('Store')),
                  ],
                  onChanged: (v) {
                    if (v != null) setModalState(() => source = v);
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Amount (₹)', style: TextStyle(fontSize: 12.5, color: AdminTheme.textSecondary)),
            const SizedBox(height: 6),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Payment status', style: TextStyle(fontSize: 12.5, color: AdminTheme.textSecondary)),
            const SizedBox(height: 6),
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: const Color(0xFFD6D1DD)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: status,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: 'Received', child: Text('Received')),
                    DropdownMenuItem(value: 'Pending', child: Text('Pending')),
                  ],
                  onChanged: (v) {
                    if (v != null) setModalState(() => status = v);
                  },
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel', style: TextStyle(color: AdminTheme.textSecondary)),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () async {
                    final amt = int.tryParse(amountCtrl.text.trim()) ?? 0;
                    if (amt <= 0) return;
                    await AdminService.recordPayment(
                      memberName: selectedMember,
                      source: source,
                      amount: amt,
                      status: status,
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminTheme.primaryPurple,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.full),
                    ),
                  ),
                  child: const Text('Save', style: TextStyle(fontFamily: 'ClashDisplay', fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showExportDialog() {
    final bySource = AdminService.revenueBySource;
    final txs = AdminService.transactionsNotifier.value;
    final now = DateTime.now();
    final dateStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final csvLines = [
      'Unit 45 Finance Report — $dateStr',
      '',
      'Invoice,Member,Source,Timestamp,Status,Amount',
      ...txs.map((t) =>
          '${t.invoiceNumber},${t.memberName},${t.source},${t.displayTimestamp},${t.status},${t.amount}'),
      '',
      'Revenue by source,,,,',
      'Membership,${bySource['Membership'] ?? 0}',
      'PT,${bySource['PT'] ?? 0}',
      'Classes,${bySource['Classes'] ?? 0}',
      'Store,${bySource['Store'] ?? 0}',
    ].join('\n');

    showAdminModal(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Financial report',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w600,
              fontFamily: 'ClashDisplay',
              color: AdminTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Membership: ${AdminService.formatCurrency(bySource['Membership'] ?? 0)} · '
            'PT: ${AdminService.formatCurrency(bySource['PT'] ?? 0)} · '
            'Classes: ${AdminService.formatCurrency(bySource['Classes'] ?? 0)} · '
            'Store: ${AdminService.formatCurrency(bySource['Store'] ?? 0)}',
            style: const TextStyle(fontSize: 12.5, color: AdminTheme.textSecondary),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AdminTheme.border),
            ),
            child: SelectableText(
              csvLines,
              style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close'),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await _downloadFinanceCsv(csvLines, dateStr);
                },
                icon: const Icon(Icons.download_rounded, size: 15),
                label: const Text('Download CSV',
                    style: TextStyle(fontFamily: 'ClashDisplay')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminTheme.primaryPurple,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.full)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _downloadFinanceCsv(String csvLines, String dateStr) async {
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/unit45_finance_$dateStr.csv');
      await file.writeAsString(csvLines);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'text/csv')],
        subject: 'Unit 45 Finance Report — $dateStr',
      );
    } catch (_) {
      // Fallback: clipboard
      await Clipboard.setData(ClipboardData(text: csvLines));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Financial CSV copied to clipboard.'),
            backgroundColor: AdminTheme.primaryPurple,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<AdminTransaction>>(
      valueListenable: AdminService.transactionsNotifier,
      builder: (context, txs, _) {
        if (_selectedTxId != null) {
          final tx = txs.firstWhere(
            (t) => t.id == _selectedTxId,
            orElse: () => txs.first,
          );
          return _buildReceiptView(tx);
        }

        final todayTotal = AdminService.todayCollectedAmount;
        final bySource = AdminService.revenueBySource;

        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(19, 18, 19, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Finance',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'ClashDisplay',
                  color: AdminTheme.textPrimary,
                  letterSpacing: -0.7,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: _openRecordPaymentModal,
                    child: const Text(
                      'Record payment',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AdminTheme.linkPurple,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: _showExportDialog,
                    child: const Text(
                      'Export report',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AdminTheme.linkPurple,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Net collected today hero card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: AdminTheme.purpleHeroGradient,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'NET COLLECTED TODAY',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Satoshi',
                        color: Color(0xFFEEE1FC),
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AdminService.formatCurrency(todayTotal),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'ClashDisplay',
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Revenue by source
              AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Revenue by source · all records',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'ClashDisplay',
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...bySource.entries.toList().asMap().entries.map((entry) {
                      final kv = entry.value;
                      final isLast = entry.key == bySource.length - 1;
                      return Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  kv.key,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AdminTheme.textSecondary,
                                  ),
                                ),
                                Text(
                                  AdminService.formatCurrency(kv.value),
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'ClashDisplay',
                                    color: AdminTheme.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!isLast) const Divider(color: AdminTheme.border, height: 1),
                        ],
                      );
                    }),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Transactions
              AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Transactions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'ClashDisplay',
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...txs.asMap().entries.map((entry) {
                      final tx = entry.value;
                      final isLast = entry.key == txs.length - 1;
                      return Column(
                        children: [
                          InkWell(
                            onTap: () => setState(() => _selectedTxId = tx.id),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          tx.memberName,
                                          style: const TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w600,
                                            fontFamily: 'ClashDisplay',
                                            color: AdminTheme.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${tx.displayTimestamp} · ${tx.description} · ${tx.status}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AdminTheme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    AdminService.formatCurrency(tx.amount),
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'ClashDisplay',
                                      color: tx.status == 'Refunded'
                                          ? const Color(0xFFDC2626)
                                          : AdminTheme.textPrimary,
                                      decoration: tx.status == 'Refunded'
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (!isLast) const Divider(color: AdminTheme.border, height: 1),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildReceiptView(AdminTransaction tx) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(19, 14, 19, 110),
      child: Column(
        children: [
          AdminSubPageAppBar(
            title: 'Transaction',
            onBack: () => setState(() => _selectedTxId = null),
          ),
          AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AdminService.formatCurrency(tx.amount),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'ClashDisplay',
                    color: AdminTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                _detailRow('Member', tx.memberName),
                const Divider(color: AdminTheme.border, height: 18),
                _detailRow('Description', tx.description),
                const Divider(color: AdminTheme.border, height: 18),
                _detailRow('Date & Time', tx.displayTimestamp),
                const Divider(color: AdminTheme.border, height: 18),
                _detailRow('Status', tx.status),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailRow('Invoice', tx.invoiceNumber),
                const Divider(color: AdminTheme.border, height: 18),
                _detailRow('Source', tx.source),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Invoice ${tx.invoiceNumber} ready to print/share.'),
                            backgroundColor: AdminTheme.primaryPurple,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      child: const Text(
                        'Print invoice',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AdminTheme.linkPurple,
                        ),
                      ),
                    ),
                    if (tx.status != 'Refunded')
                      InkWell(
                        onTap: () async {
                          await AdminService.refundTransaction(tx.id);
                        },
                        child: const Text(
                          'Record refund',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFDC2626),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13.5, color: AdminTheme.textSecondary)),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFamily: 'ClashDisplay',
            color: AdminTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}
