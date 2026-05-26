import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/constants.dart';
import '../core/api_service.dart';
import '../models/models.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  List<Transaction> _txns  = [];
  List<Item>        _items = [];
  String _filter = '';
  bool   _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final params = _filter.isEmpty ? <String,String>{} : {'type': _filter};
      final results = await Future.wait([
        ApiService.getTransactions(params: params),
        ApiService.getItems(),
      ]);
      setState(() {
        _txns  = (results[0] as List).map((e) => Transaction.fromJson(e)).toList();
        _items = (results[1] as List).map((e) => Item.fromJson(e)).toList();
      });
    } catch (e) {
      _snack(e.toString(), isError: true);
    } finally {
      setState(() => _loading = false);
    }
  }

  void _snack(String msg, {bool isError = false}) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.error : AppColors.success,
      ));

  void _openForm() {
    String? selectedItemId;
    String  selectedType = 'sale';
    final   qtyCtrl      = TextEditingController();
    final   noteCtrl     = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              )),
              const SizedBox(height: 16),
              const Text('Log Transaksi', style: AppTextStyles.h2),
              const SizedBox(height: 20),

              // Item
              const Text('Barang', style: AppTextStyles.label),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: selectedItemId,
                decoration: const InputDecoration(hintText: 'Pilih barang...'),
                items: _items.map((i) => DropdownMenuItem(
                  value: '${i.id}',
                  child: Text('${i.name} (stok: ${i.stock})'),
                )).toList(),
                onChanged: (v) => setModalState(() => selectedItemId = v),
              ),
              const SizedBox(height: 12),

              // Type toggle
              const Text('Jenis Transaksi', style: AppTextStyles.label),
              const SizedBox(height: 6),
              Row(children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setModalState(() => selectedType = 'sale'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: selectedType == 'sale'
                            ? AppColors.errorLight : AppColors.surfaceVar,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selectedType == 'sale'
                              ? AppColors.error : AppColors.border,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.arrow_upward_rounded,
                            color: selectedType == 'sale'
                                ? AppColors.error : AppColors.textHint,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text('Penjualan', style: TextStyle(
                            fontFamily: 'Poppins', fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: selectedType == 'sale'
                                ? AppColors.error : AppColors.textHint,
                          )),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setModalState(() => selectedType = 'restock'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: selectedType == 'restock'
                            ? AppColors.successLight : AppColors.surfaceVar,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selectedType == 'restock'
                              ? AppColors.success : AppColors.border,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.arrow_downward_rounded,
                            color: selectedType == 'restock'
                                ? AppColors.success : AppColors.textHint,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text('Restock', style: TextStyle(
                            fontFamily: 'Poppins', fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: selectedType == 'restock'
                                ? AppColors.success : AppColors.textHint,
                          )),
                        ],
                      ),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 12),

              // Quantity
              const Text('Jumlah', style: AppTextStyles.label),
              const SizedBox(height: 6),
              TextField(
                controller: qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Masukkan jumlah...'),
              ),
              const SizedBox(height: 12),

              // Note
              const Text('Catatan (opsional)', style: AppTextStyles.label),
              const SizedBox(height: 6),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(hintText: 'Tambahkan catatan...'),
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: () async {
                  if (selectedItemId == null || qtyCtrl.text.isEmpty) return;
                  Navigator.pop(context);
                  try {
                    await ApiService.createTransaction({
                      'item_id':  int.parse(selectedItemId!),
                      'type':     selectedType,
                      'quantity': int.parse(qtyCtrl.text),
                      'note':     noteCtrl.text.trim(),
                    });
                    _snack('Transaksi berhasil dicatat');
                    _load();
                  } catch (e) {
                    _snack(e.toString(), isError: true);
                  }
                },
                child: const Text('Simpan Transaksi'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Transaksi')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Log Transaksi', style: TextStyle(fontFamily: 'Poppins')),
      ),
      body: Column(
        children: [
          // Filter chips
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(children: [
              _Chip(label: 'Semua',    value: '',         current: _filter,
                  onTap: () { setState(() => _filter = ''); _load(); }),
              const SizedBox(width: 8),
              _Chip(label: 'Penjualan', value: 'sale',   current: _filter,
                  onTap: () { setState(() => _filter = 'sale'); _load(); }),
              const SizedBox(width: 8),
              _Chip(label: 'Restock',  value: 'restock', current: _filter,
                  onTap: () { setState(() => _filter = 'restock'); _load(); }),
            ]),
          ),

          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _txns.isEmpty
                    ? const Center(
                        child: Text('Belum ada transaksi.',
                            style: AppTextStyles.bodySmall))
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                          itemCount: _txns.length,
                          itemBuilder: (_, i) => _TxnCard(txn: _txns[i]),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label, value, current;
  final VoidCallback onTap;
  const _Chip({required this.label, required this.value,
      required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final active = current == value;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.surfaceVar,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(label, style: TextStyle(
          fontFamily: 'Poppins', fontSize: 12,
          fontWeight: FontWeight.w600,
          color: active ? Colors.white : AppColors.textSecondary,
        )),
      ),
    );
  }
}

class _TxnCard extends StatelessWidget {
  final Transaction txn;
  const _TxnCard({required this.txn});

  @override
  Widget build(BuildContext context) {
    final isSale = txn.type == 'sale';
    String dateStr = '-';
    if (txn.createdAt != null) {
      try {
        dateStr = DateFormat('d MMM yyyy, HH:mm', 'id_ID')
            .format(DateTime.parse(txn.createdAt!));
      } catch (_) {}
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: isSale ? AppColors.errorLight : AppColors.successLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isSale ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
              color: isSale ? AppColors.error : AppColors.success,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(txn.itemName ?? '-', style: AppTextStyles.label),
                Text(dateStr, style: AppTextStyles.bodySmall),
                if (txn.note != null && txn.note!.isNotEmpty)
                  Text(txn.note!, style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textHint)),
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
              const SizedBox(height: 4),
              Text('${txn.quantity} pcs',
                  style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}
