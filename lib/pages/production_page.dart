import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ProductionPage extends StatefulWidget {
  const ProductionPage({super.key});
  @override
  State<ProductionPage> createState() => _ProductionPageState();
}

class _ProductionPageState extends State<ProductionPage> {
  List<Product> _products = [];
  List<BinQuantity> _quantities = [];
  int? _selectedId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final p = await ApiService.getProducts();
      if (mounted)
        setState(() {
          _products = p;
          _loading = false;
        });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _select(int id) async {
    setState(() {
      _selectedId = id;
      _loading = true;
    });
    try {
      final q = await ApiService.getProductQuantities(id);
      if (mounted)
        setState(() {
          _quantities = q;
          _loading = false;
        });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Production')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: DropdownButtonFormField<int>(
              initialValue: _selectedId,
              decoration: const InputDecoration(
                labelText: 'Select Product',
                border: OutlineInputBorder(),
              ),
              dropdownColor: const Color(0xFF161B22),
              items: _products
                  .map(
                    (p) => DropdownMenuItem(value: p.id, child: Text(p.name)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) _select(v);
              },
            ),
          ),
          if (_loading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_quantities.isEmpty)
            const Expanded(
              child: Center(
                child: Text(
                  'Select a product',
                  style: TextStyle(color: Color(0xFF6B7280)),
                ),
              ),
            )
          else
            Expanded(child: _table()),
        ],
      ),
    );
  }

  Widget _table() {
    double total = 0;
    return ListView(
      children: [
        DataTable(
          headingRowColor: WidgetStateProperty.all(const Color(0xFF1A2236)),
          columns: const [
            DataColumn(
              label: Text('Bin', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            DataColumn(
              label: Text(
                'Item',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'Qty (kg)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
          rows: _quantities.map((q) {
            total += q.quantity;
            return DataRow(
              cells: [
                DataCell(Text('Bin ${q.binNo}')),
                DataCell(Text(q.item)),
                DataCell(Text(q.quantity.toStringAsFixed(2))),
              ],
            );
          }).toList(),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _stat('Total Bins', '${_quantities.length}'),
              _stat('Total Qty', '${total.toStringAsFixed(2)} kg'),
              _stat(
                'Active',
                '${_quantities.where((q) => q.quantity > 0).length}',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF3B82F6),
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
        ),
      ],
    );
  }
}
