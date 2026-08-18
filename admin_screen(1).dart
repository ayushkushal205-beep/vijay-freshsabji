import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'services/admin_service.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final service = AdminService();
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vijay Fresh Sabji • Admin',
            style: TextStyle(fontWeight: FontWeight.w900)),
        actions: [
          IconButton(
            tooltip: 'Add Product',
            onPressed: () => _productDialog(),
            icon: const Icon(Icons.add_box_outlined),
          ),
        ],
      ),
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: tab,
            onDestinationSelected: (i) => setState(() => tab = i),
            labelType: NavigationRailLabelType.all,
            destinations: const [
              NavigationRailDestination(icon: Icon(Icons.dashboard_outlined), label: Text('Dashboard')),
              NavigationRailDestination(icon: Icon(Icons.inventory_2_outlined), label: Text('Products')),
              NavigationRailDestination(icon: Icon(Icons.shopping_bag_outlined), label: Text('Orders')),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(child: tab == 0 ? _dashboard() : tab == 1 ? _products() : _orders()),
        ],
      ),
    );
  }

  Widget _dashboard() => Padding(
    padding: const EdgeInsets.all(20),
    child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: service.products(),
      builder: (_, p) {
        final productCount = p.data?.docs.length ?? 0;
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: service.orders(),
          builder: (_, o) {
            final docs = o.data?.docs ?? [];
            final pending = docs.where((d) => (d.data()['status'] ?? 'Pending') == 'Pending').length;
            final revenue = docs.fold<double>(0, (s, d) => s + ((d.data()['total'] as num?)?.toDouble() ?? 0));
            return ListView(
              children: [
                const Text('Dashboard', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
                const SizedBox(height: 20),
                Wrap(spacing: 14, runSpacing: 14, children: [
                  _stat('Products', '$productCount', Icons.inventory_2),
                  _stat('Total Orders', '${docs.length}', Icons.shopping_bag),
                  _stat('Pending Orders', '$pending', Icons.pending_actions),
                  _stat('Revenue', '₹${revenue.toStringAsFixed(0)}', Icons.currency_rupee),
                ]),
                const SizedBox(height: 25),
                const Text('Quick Actions', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: () => _productDialog(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add New Product'),
                ),
              ],
            );
          },
        );
      },
    ),
  );

  Widget _stat(String title, String value, IconData icon) => SizedBox(
    width: 210,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(children: [
          CircleAvatar(child: Icon(icon)),
          const SizedBox(width: 14),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: Colors.grey)),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          ]),
        ]),
      ),
    ),
  );

  Widget _products() => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: service.products(),
    builder: (_, snap) {
      if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
      if (!snap.hasData) return const Center(child: CircularProgressIndicator());
      final docs = snap.data!.docs;
      return Padding(
        padding: const EdgeInsets.all(18),
        child: Column(children: [
          Row(children: [
            const Expanded(child: Text('Products & Stock', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900))),
            FilledButton.icon(onPressed: () => _productDialog(), icon: const Icon(Icons.add), label: const Text('Add Product')),
          ]),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: docs.length,
              itemBuilder: (_, i) {
                final d = docs[i].data();
                final stock = (d['stock'] as num?)?.toInt() ?? 0;
                return Card(
                  child: ListTile(
                    leading: _thumb(d['imageUrl']),
                    title: Text(d['name'] ?? ''),
                    subtitle: Text('${d['category'] ?? ''} • ₹${d['price'] ?? 0} ${d['unit'] ?? '/kg'}'),
                    trailing: SizedBox(
                      width: 210,
                      child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                        Text('Stock: $stock', style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: stock <= 10 ? Colors.red : Colors.green)),
                        IconButton(onPressed: () => _productDialog(id: d['id'] ?? '', data: d),
                          icon: const Icon(Icons.edit_outlined)),
                        IconButton(onPressed: () => _delete(d['id'] ?? ''),
                          icon: const Icon(Icons.delete_outline, color: Colors.red)),
                      ]),
                    ),
                  ),
                );
              },
            ),
          ),
        ]),
      );
    },
  );

  Widget _thumb(dynamic url) {
    final s = (url ?? '').toString();
    if (s.isEmpty) return const CircleAvatar(child: Text('🥬'));
    return CircleAvatar(backgroundImage: NetworkImage(s));
  }

  Widget _orders() => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: service.orders(),
    builder: (_, snap) {
      if (!snap.hasData) return const Center(child: CircularProgressIndicator());
      final docs = snap.data!.docs;
      return Padding(
        padding: const EdgeInsets.all(18),
        child: Column(children: [
          const Align(alignment: Alignment.centerLeft,
            child: Text('Orders', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900))),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: docs.length,
              itemBuilder: (_, i) {
                final d = docs[i].data();
                final status = d['status'] ?? 'Pending';
                final total = d['total'] ?? 0;
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text('${i + 1}')),
                    title: Text('Order #${docs[i].id.substring(0, 6).toUpperCase()}'),
                    subtitle: Text('${d['customerName'] ?? 'Customer'} • ₹$total'),
                    trailing: DropdownButton<String>(
                      value: const ['Pending','Confirmed','Out for Delivery','Delivered','Cancelled'].contains(status)
                          ? status : 'Pending',
                      items: const ['Pending','Confirmed','Out for Delivery','Delivered','Cancelled']
                          .map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (s) { if (s != null) service.updateOrderStatus(docs[i].id, s); },
                    ),
                  ),
                );
              },
            ),
          ),
        ]),
      );
    },
  );

  Future<void> _delete(String id) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Product?'),
        content: const Text('यह Product Firebase से delete हो जाएगा।'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (yes == true) await service.deleteProduct(id);
  }

  Future<void> _productDialog({String id = '', Map<String, dynamic>? data}) async {
    final name = TextEditingController(text: data?['name'] ?? '');
    final price = TextEditingController(text: '${data?['price'] ?? ''}');
    final stock = TextEditingController(text: '${data?['stock'] ?? ''}');
    final unit = TextEditingController(text: data?['unit'] ?? '/kg');
    final category = TextEditingController(text: data?['category'] ?? 'सब्ज़ियाँ');
    final image = TextEditingController(text: data?['imageUrl'] ?? '');

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(id.isEmpty ? 'Add New Product' : 'Edit Product'),
        content: SizedBox(
          width: 450,
          child: SingleChildScrollView(child: Column(children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'Product Name')),
            TextField(controller: price, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price (₹)')),
            TextField(controller: stock, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stock')),
            TextField(controller: unit, decoration: const InputDecoration(labelText: 'Unit (/kg, /piece)')),
            TextField(controller: category, decoration: const InputDecoration(labelText: 'Category')),
            TextField(controller: image, decoration: const InputDecoration(labelText: 'Image URL (optional)')),
          ])),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              final n = name.text.trim();
              final p = int.tryParse(price.text.trim()) ?? 0;
              final s = int.tryParse(stock.text.trim()) ?? 0;
              if (n.isEmpty || p <= 0) return;
              if (id.isEmpty) {
                await service.addProduct(name: n, price: p, stock: s, unit: unit.text.trim(),
                    category: category.text.trim(), imageUrl: image.text.trim());
              } else {
                await service.updateProduct(id, {
                  'name': n, 'price': p, 'stock': s, 'unit': unit.text.trim(),
                  'category': category.text.trim(), 'imageUrl': image.text.trim(),
                });
              }
              if (context.mounted) Navigator.pop(context);
            },
            child: Text(id.isEmpty ? 'Add Product' : 'Save Changes'),
          ),
        ],
      ),
    );
  }
}
