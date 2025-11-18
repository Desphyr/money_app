import 'package:flutter/material.dart';
import 'package:money_app/data/db/transaction_dao.dart';
import 'package:money_app/data/model/transaction.dart';

class EditPage extends StatefulWidget {
  final Transaction ts;
  const EditPage({super.key, required this.ts});

  @override
  State<EditPage> createState() => _EditPageState();
}

class _EditPageState extends State<EditPage> {
  List<String> categories = [
    'Gaji',
    'Makanan',
    'Transportasi',
    'Hiburan',
    'Tagihan',
    'Belanja',
    'Lainnya',
  ];

  final _formKey = GlobalKey<FormState>();
  String _desc = '';
  String _amount = '';

  String _type = 'income';
  String? _selectedCategory;
  DateTime _selectedDate = DateTime.now();
  final _dao = TransactionDao();

  @override
  void initState() {
    super.initState();
    _type = widget.ts.type;
    _selectedCategory = widget.ts.category;
    _amount = widget.ts.amount.toString();
    _desc = widget.ts.description;
    _selectedDate = widget.ts.date;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final amount = double.tryParse(_amount) ?? 0.0;

    final tx = Transaction(
      id: widget.ts.id,
      type: _type,
      category: _selectedCategory!.trim(),
      description: _desc.trim(),
      amount: amount,
      date: _selectedDate,
    );

    await _dao.updateTransaction(tx);
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Transaksi')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<String>(
                initialValue: _type,
                items: const [
                  DropdownMenuItem(value: 'income', child: Row(
                    children: [
                      Icon(Icons.trending_up, color: Colors.green),
                      SizedBox(width: 8),
                      Text('Income'),
                    ],
                  )),
                  DropdownMenuItem(value: 'expense', child: Row(
                    children: [
                      Icon(Icons.trending_down, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Expense'),
                    ],
                  )),
                ],
                onChanged: (v) => setState(() => _type = v ?? 'income'),
                decoration: const InputDecoration(
                  labelText: 'Tipe',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: categories
                    .map(
                      (cat) => DropdownMenuItem(value: cat, child: Text(cat)),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _selectedCategory = v),
                validator: (v) =>
                    (v == null || v.trim().isEmpty ? 'Pilih kategori' : null),
              ),

              const SizedBox(height: 16),

              TextFormField(
                initialValue: _desc,
                onChanged: (value) => _desc = value,
                decoration: const InputDecoration(
                  labelText: "Deskripsi",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Masukkan deskripsi'
                    : null,
              ),

              const SizedBox(height: 16),

              TextFormField(
                initialValue: _amount,
                onChanged: (value) => _amount = value,
                decoration: const InputDecoration(
                  labelText: 'Nominal (Rp)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Masukkan nominal';
                  }
                  final n = double.tryParse(v);
                  if (n == null) {
                    return 'Masukkan angka yang valid';
                  }
                  if (n <= 0) {
                    return 'Nominal harus lebih besar dari 0';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, color: Colors.blue),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Tanggal: ${_selectedDate.toLocal().toString().split(' ')[0]}',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                      TextButton(
                        onPressed: _pickDate,
                        child: const Text('Pilih tanggal'),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save),
                  label: const Text('Simpan'),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
