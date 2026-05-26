import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/constants.dart';
import '../core/api_service.dart';
import '../models/models.dart';

class ItemsScreen extends StatefulWidget {
  const ItemsScreen({super.key});

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen> {
  List<Item>     _items      = [];
  List<Category> _categories = [];
  List<Supplier> _suppliers  = [];
  bool   _loading = true;
  String _search  = '';
  String _catFilter = '';
  String _expFilter = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final params = <String, String>{};
      if (_search.isNotEmpty)    params['search']        = _search;
      if (_catFilter.isNotEmpty) params['category_id']   = _catFilter;
      if (_expFilter.isNotEmpty) params['expiry_status']  = _expFilter;

      final results = await Future.wait([
        ApiService.getItems(params: params),
        ApiService.getCategories(),
        ApiService.getSuppliers(),
      ]);
      setState(() {
        _items      = (results[0] as List).map((e) => Item.fromJson(e)).toList();
        _categories = (results[1] as List).map((e) => Category.fromJson(e)).toList();
        _suppliers  = (results[2] as List).map((e) => Supplier.fromJson(e)).toList();
      });
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    } finally {
      setState(() => _loading = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? AppColors.error : AppColors.success,
    ));
  }

  void _openForm({Item? item}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ItemForm(
        item: item,
        categories: _categories,
        suppliers: _suppliers,
        onSaved: (data) async {
          try {
            if (item != null) {
              await ApiService.updateItem(item.id, data);
              _showSnack('Barang berhasil diperbarui');
            } else {
              await ApiService.createItem(data);
              _showSnack('Barang berhasil ditambahkan');
            }
            _load();
          } catch (e) {
            _showSnack(e.toString(), isError: true);
          }
        },
      ),
    );
  }

  Future<void> _delete(Item item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Barang'),
        content: Text('Hapus "${item.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await ApiService.deleteItem(item.id);
      _showSnack('Barang berhasil dihapus');
      _load();
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Kelola Barang'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded), onPressed: _load),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah', style: TextStyle(fontFamily: 'Poppins')),
      ),
      body: Column(
        children: [
          // ── Search & Filter ─────────────────────
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Cari nama barang...',
                    prefixIcon: Icon(Icons.search_rounded, size: 20),
                    isDense: true,
                  ),
                  onChanged: (v) {
                    _search = v;
                    _load();
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _catFilter.isEmpty ? null : _catFilter,
                        decoration: const InputDecoration(
                          hintText: 'Semua Kategori',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                        ),
                        items: [
                          const DropdownMenuItem(value: '', child: Text('Semua')),
                          ..._categories.map((c) => DropdownMenuItem(
                              value: '${c.id}', child: Text(c.name))),
                        ],
                        onChanged: (v) {
                          _catFilter = v ?? '';
                          _load();
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _expFilter.isEmpty ? null : _expFilter,
                        decoration: const InputDecoration(
                          hintText: 'Semua Expired',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                        ),
                        items: const [
                          DropdownMenuItem(value: '', child: Text('Semua')),
                          DropdownMenuItem(value: 'ok', child: Text('Aman')),
                          DropdownMenuItem(value: 'expiring_soon', child: Text('Segera Exp.')),
                          DropdownMenuItem(value: 'expired', child: Text('Kadaluarsa')),
                        ],
                        onChanged: (v) {
                          _expFilter = v ?? '';
                          _load();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Item List ───────────────────────────
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _items.isEmpty
                    ? const Center(
                        child: Text('Tidak ada barang ditemukan.',
                            style: AppTextStyles.bodySmall))
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                          itemCount: _items.length,
                          itemBuilder: (_, i) => _ItemCard(
                            item: _items[i],
                            onEdit:   () => _openForm(item: _items[i]),
                            onDelete: () => _delete(_items[i]),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

// ── Item Card ─────────────────────────────────────────
class _ItemCard extends StatelessWidget {
  final Item item;
  final VoidCallback onEdit, onDelete;
  const _ItemCard({required this.item, required this.onEdit, required this.onDelete});

  Color get _expiryColor {
    switch (item.expiryStatus) {
      case 'expired': return AppColors.error;
      case 'expiring_soon': return AppColors.orange;
      default: return AppColors.success;
    }
  }

  String get _expiryLabel {
    switch (item.expiryStatus) {
      case 'expired': return 'Kadaluarsa';
      case 'expiring_soon': return 'Segera Exp.';
      default: return 'Aman';
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(
        locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: item.isLowStock
              ? AppColors.error.withOpacity(0.3)
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name + badges
          Row(
            children: [
              Expanded(child: Text(item.name, style: AppTextStyles.h3)),
              _Badge(label: _expiryLabel, color: _expiryColor),
            ],
          ),
          const SizedBox(height: 4),
          Text(item.sku ?? '-',
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textHint)),
          const SizedBox(height: 10),
          // Info row
          Row(
            children: [
              _InfoChip(
                icon: Icons.inventory_rounded,
                label: '${item.stock} ${item.unit ?? 'pcs'}',
                color: item.isLowStock ? AppColors.error : AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              _InfoChip(
                icon: Icons.attach_money_rounded,
                label: currency.format(item.price),
                color: AppColors.primary,
              ),
            ],
          ),
          if (item.categoryName != null || item.supplierName != null) ...[
            const SizedBox(height: 6),
            Row(children: [
              if (item.categoryName != null)
                _InfoChip(
                  icon: Icons.category_outlined,
                  label: item.categoryName!,
                  color: AppColors.textSecondary,
                ),
              if (item.supplierName != null) ...[
                const SizedBox(width: 8),
                _InfoChip(
                  icon: Icons.local_shipping_outlined,
                  label: item.supplierName!,
                  color: AppColors.textSecondary,
                ),
              ],
            ]),
          ],
          const Divider(height: 16, color: AppColors.border),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Edit'),
                style: TextButton.styleFrom(foregroundColor: AppColors.primary),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded, size: 16),
                label: const Text('Hapus'),
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(label, style: TextStyle(
        fontFamily: 'Poppins', fontSize: 11,
        fontWeight: FontWeight.w600, color: color,
      )),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _InfoChip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 14, color: color),
      const SizedBox(width: 4),
      Text(label, style: TextStyle(
        fontFamily: 'Poppins', fontSize: 12, color: color,
      )),
    ]);
  }
}

// ── Item Form (Bottom Sheet) ──────────────────────────
class _ItemForm extends StatefulWidget {
  final Item? item;
  final List<Category> categories;
  final List<Supplier> suppliers;
  final Function(Map<String, dynamic>) onSaved;
  const _ItemForm({this.item, required this.categories,
      required this.suppliers, required this.onSaved});

  @override
  State<_ItemForm> createState() => _ItemFormState();
}

class _ItemFormState extends State<_ItemForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _name, _sku, _stock, _minStock, _price, _unit, _expiry;
  String? _catId, _supId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final i = widget.item;
    _name     = TextEditingController(text: i?.name ?? '');
    _sku      = TextEditingController(text: i?.sku ?? '');
    _stock    = TextEditingController(text: i != null ? '${i.stock}' : '');
    _minStock = TextEditingController(text: i != null ? '${i.minStock}' : '5');
    _price    = TextEditingController(text: i != null ? '${i.price.toInt()}' : '');
    _unit     = TextEditingController(text: i?.unit ?? '');
    _expiry   = TextEditingController(text: i?.expiryDate ?? '');
    _catId    = i?.categoryId != null ? '${i!.categoryId}' : null;
    _supId    = i?.supplierId != null ? '${i!.supplierId}' : null;
  }

  @override
  void dispose() {
    for (final c in [_name,_sku,_stock,_minStock,_price,_unit,_expiry]) c.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await widget.onSaved({
      'name':        _name.text.trim(),
      'sku':         _sku.text.trim(),
      'stock':       int.tryParse(_stock.text) ?? 0,
      'min_stock':   int.tryParse(_minStock.text) ?? 5,
      'price':       double.tryParse(_price.text) ?? 0,
      'unit':        _unit.text.trim(),
      'expiry_date': _expiry.text.trim(),
      'category_id': _catId != null ? int.tryParse(_catId!) : null,
      'supplier_id': _supId != null ? int.tryParse(_supId!) : null,
    });
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Center(child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              )),
              const SizedBox(height: 16),
              Text(widget.item != null ? 'Edit Barang' : 'Tambah Barang',
                  style: AppTextStyles.h2),
              const SizedBox(height: 20),

              _field('Nama Barang', _name, required: true),
              _field('SKU', _sku),
              Row(children: [
                Expanded(child: _field('Stok', _stock, isNum: true, required: true)),
                const SizedBox(width: 12),
                Expanded(child: _field('Min Stok', _minStock, isNum: true)),
              ]),
              Row(children: [
                Expanded(child: _field('Harga (Rp)', _price, isNum: true, required: true)),
                const SizedBox(width: 12),
                Expanded(child: _field('Satuan', _unit, hint: 'pcs, kg, ltr')),
              ]),
              _field('Tanggal Kadaluarsa', _expiry, hint: 'YYYY-MM-DD'),

              // Category dropdown
              const Text('Kategori', style: AppTextStyles.label),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: _catId,
                decoration: const InputDecoration(hintText: 'Pilih kategori...'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Tidak ada')),
                  ...widget.categories.map((c) => DropdownMenuItem(
                      value: '${c.id}', child: Text(c.name))),
                ],
                onChanged: (v) => setState(() => _catId = v),
              ),
              const SizedBox(height: 12),

              // Supplier dropdown
              const Text('Supplier', style: AppTextStyles.label),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: _supId,
                decoration: const InputDecoration(hintText: 'Pilih supplier...'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Tidak ada')),
                  ...widget.suppliers.map((s) => DropdownMenuItem(
                      value: '${s.id}', child: Text(s.name))),
                ],
                onChanged: (v) => setState(() => _supId = v),
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _saving ? null : _submit,
                child: _saving
                    ? const SizedBox(width: 22, height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                    : Text(widget.item != null ? 'Simpan Perubahan' : 'Tambah Barang'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl,
      {bool required = false, bool isNum = false, String? hint}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          keyboardType: isNum ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(hintText: hint ?? label),
          validator: required
              ? (v) => (v == null || v.isEmpty) ? '$label wajib diisi' : null
              : null,
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
