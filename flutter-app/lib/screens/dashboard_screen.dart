import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/constants.dart';
import '../core/api_service.dart';
import '../core/storage_service.dart';
import '../models/models.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Item> _items       = [];
  List<Item> _lowStock    = [];
  List<Transaction> _txns = [];
  String _userName        = 'Admin';
  bool _loading           = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final name = await StorageService.getUserName();
      final results = await Future.wait([
        ApiService.getItems(),
        ApiService.getLowStock(),
        ApiService.getTransactions(),
      ]);
      setState(() {
        _userName = name ?? 'Admin';
        _items    = (results[0] as List).map((e) => Item.fromJson(e)).toList();
        _lowStock = (results[1] as List).map((e) => Item.fromJson(e)).toList();
        _txns     = (results[2] as List).map((e) => Transaction.fromJson(e)).toList();
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  int get _expiredCount => _items.where((i) => i.expiryStatus == 'expired').length;
  int get _expiringSoonCount => _items.where((i) => i.expiryStatus == 'expiring_soon').length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.primary,
        child: CustomScrollView(
          slivers: [
            // ── App Bar ─────────────────────────────
            SliverAppBar(
              expandedHeight: 140,
              floating: false,
              pinned: true,
              backgroundColor: AppColors.primary,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primaryDark, AppColors.primary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Selamat Datang,',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13,
                                      color: Colors.white.withOpacity(0.8),
                                    ),
                                  ),
                                  Text(
                                    _userName,
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.storefront_rounded,
                                    color: Colors.white, size: 28),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            DateFormat('EEEE, d MMMM yyyy', 'id_ID')
                                .format(DateTime.now()),
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            if (_loading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 48, color: AppColors.error),
                      const SizedBox(height: 12),
                      Text(_error!, style: AppTextStyles.bodySmall),
                      const SizedBox(height: 16),
                      TextButton(onPressed: _load, child: const Text('Coba Lagi')),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([

                    // ── Stat Cards ──────────────────
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.6,
                      children: [
                        _StatCard(
                          label: 'Total Barang',
                          value: '${_items.length}',
                          icon: Icons.inventory_2_rounded,
                          color: AppColors.primary,
                          bgColor: AppColors.primaryLight,
                        ),
                        _StatCard(
                          label: 'Stok Rendah',
                          value: '${_lowStock.length}',
                          icon: Icons.warning_amber_rounded,
                          color: AppColors.warning,
                          bgColor: AppColors.warningLight,
                        ),
                        _StatCard(
                          label: 'Kadaluarsa',
                          value: '$_expiredCount',
                          icon: Icons.dangerous_rounded,
                          color: AppColors.error,
                          bgColor: AppColors.errorLight,
                        ),
                        _StatCard(
                          label: 'Segera Exp.',
                          value: '$_expiringSoonCount',
                          icon: Icons.schedule_rounded,
                          color: AppColors.orange,
                          bgColor: AppColors.orangeLight,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ── Low Stock Alert ─────────────
                    if (_lowStock.isNotEmpty) ...[
                      _SectionHeader(
                        title: 'Peringatan Stok Rendah',
                        icon: Icons.warning_amber_rounded,
                        color: AppColors.error,
                      ),
                      const SizedBox(height: 10),
                      ..._lowStock.take(5).map((item) => _AlertItem(item: item)),
                      const SizedBox(height: 20),
                    ],

                    // ── Recent Transactions ─────────
                    _SectionHeader(
                      title: 'Transaksi Terbaru',
                      icon: Icons.receipt_long_rounded,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 10),
                    if (_txns.isEmpty)
                      _EmptyState(message: 'Belum ada transaksi')
                    else
                      ..._txns.take(5).map((t) => _TxnItem(txn: t)),

                    const SizedBox(height: 80),
                  ]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Widgets ───────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color, bgColor;
  const _StatCard({
    required this.label, required this.value,
    required this.icon,  required this.color, required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 26),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: TextStyle(
                fontFamily: 'Poppins', fontSize: 22,
                fontWeight: FontWeight.w700, color: color,
              )),
              Text(label, style: TextStyle(
                fontFamily: 'Poppins', fontSize: 11,
                color: color.withOpacity(0.8),
              )),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  const _SectionHeader({required this.title, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, size: 18, color: color),
      const SizedBox(width: 8),
      Text(title, style: AppTextStyles.h3),
    ]);
  }
}

class _AlertItem extends StatelessWidget {
  final Item item;
  const _AlertItem({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.error.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(item.name, style: AppTextStyles.body),
          Text('${item.stock} ${item.unit ?? 'pcs'}',
              style: const TextStyle(
                fontFamily: 'Poppins', fontSize: 13,
                fontWeight: FontWeight.w600, color: AppColors.error,
              )),
        ],
      ),
    );
  }
}

class _TxnItem extends StatelessWidget {
  final Transaction txn;
  const _TxnItem({required this.txn});

  @override
  Widget build(BuildContext context) {
    final isSale = txn.type == 'sale';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isSale ? AppColors.errorLight : AppColors.successLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isSale ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
              color: isSale ? AppColors.error : AppColors.success,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(txn.itemName ?? '-', style: AppTextStyles.label),
                Text(
                  txn.createdAt != null
                    ? DateFormat('d MMM yyyy', 'id_ID')
                        .format(DateTime.parse(txn.createdAt!))
                    : '-',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isSale ? AppColors.errorLight : AppColors.successLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isSale ? 'Jual' : 'Restock',
                  style: TextStyle(
                    fontFamily: 'Poppins', fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isSale ? AppColors.error : AppColors.success,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text('${txn.quantity} pcs', style: AppTextStyles.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      alignment: Alignment.center,
      child: Text(message, style: AppTextStyles.bodySmall),
    );
  }
}
