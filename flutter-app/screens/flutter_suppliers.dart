import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/api_service.dart';
import '../models/models.dart';

class SuppliersScreen extends StatefulWidget {
  const SuppliersScreen({super.key});

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  List<Supplier> _suppliers = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.getSuppliers();
      setState(() => _suppliers = data.map((e) => Supplier.fromJson(e)).toList());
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

  void _openForm({Supplier? sup}) {
    final nameCtrl    = TextEditingController(text: sup?.name ?? '');
    final contactCtrl = TextEditingController(text: sup?.contact ?? '');
    final phoneCtrl   = TextEditingController(text: sup?.phone ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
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
            Text(sup != null ? 'Edit Supplier' : 'Tambah Supplier',
                style: AppTextStyles.h2),
            const SizedBox(height: 20),
            _buildField('Nama Supplier', nameCtrl),
            _buildField('Kontak Person', contactCtrl),
            _buildField('Nomor Telepon', phoneCtrl, isPhone: true),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                Navigator.pop(context);
                final data = {
                  'name':    nameCtrl.text.trim(),
                  'contact': contactCtrl.text.trim(),
                  'phone':   phoneCtrl.text.trim(),
                };
                try {
                  if (sup != null) {
                    await ApiService.updateSupplier(sup.id, data);
                    _snack('Supplier berhasil diperbarui');
                  } else {
                    await ApiService.createSupplier(data);
                    _snack('Supplier berhasil ditambahkan');
                  }
                  _load();
                } catch (e) {
                  _snack(e.toString(), isError: true);
                }
              },
              child: Text(sup != null ? 'Simpan Perubahan' : 'Tambah Supplier'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController ctrl,
      {bool isPhone = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: isPhone ? TextInputType.phone : TextInputType.text,
          decoration: InputDecoration(hintText: label),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Future<void> _delete(Supplier sup) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Supplier'),
        content: Text('Hapus "${sup.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ApiService.deleteSupplier(sup.id);
      _snack('Supplier berhasil dihapus');
      _load();
    } catch (e) {
      _snack(e.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Kelola Supplier')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah', style: TextStyle(fontFamily: 'Poppins')),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _suppliers.isEmpty
              ? const Center(
                  child: Text('Belum ada supplier.', style: AppTextStyles.bodySmall))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                    itemCount: _suppliers.length,
                    itemBuilder: (_, i) {
                      final sup = _suppliers[i];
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
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.local_shipping_rounded,
                                  color: AppColors.primary, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(sup.name, style: AppTextStyles.label),
                                  if (sup.contact != null && sup.contact!.isNotEmpty)
                                    Text(sup.contact!,
                                        style: AppTextStyles.bodySmall),
                                  if (sup.phone != null && sup.phone!.isNotEmpty)
                                    Text(sup.phone!,
                                        style: AppTextStyles.bodySmall.copyWith(
                                            color: AppColors.primary)),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined,
                                  color: AppColors.primary, size: 20),
                              onPressed: () => _openForm(sup: sup),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded,
                                  color: AppColors.error, size: 20),
                              onPressed: () => _delete(sup),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
