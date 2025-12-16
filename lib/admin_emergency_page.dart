import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminEmergencyPage extends StatefulWidget {
  const AdminEmergencyPage({super.key});

  @override
  State<AdminEmergencyPage> createState() => _AdminEmergencyPageState();
}

class _AdminEmergencyPageState extends State<AdminEmergencyPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1B2A),
        title: const Text('Manage Emergency Numbers'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditDialog(),
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('emergency_numbers')
            .orderBy('category')
            .orderBy('order')
            .snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Text(
                  'No emergency numbers yet. Add one with the + button.',
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final doc = docs[i];
              final data = doc.data();
              final title = data['title'] as String? ?? 'Contact';
              final phone = data['phone'] as String? ?? '';
              final note = data['note'] as String? ?? '';
              final category = data['category'] as String? ?? 'General';
              final order = data['order'] ?? 0;
              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  title: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$phone • $category • order: $order'),
                      if (note.isNotEmpty) Text(note),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.orange),
                        onPressed: () =>
                            _openEditDialog(docId: doc.id, existing: data),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await FirebaseFirestore.instance
                              .collection('emergency_numbers')
                              .doc(doc.id)
                              .delete();
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openEditDialog({
    String? docId,
    Map<String, dynamic>? existing,
  }) async {
    final titleC = TextEditingController(
      text: existing?['title'] as String? ?? '',
    );
    final phoneC = TextEditingController(
      text: existing?['phone'] as String? ?? '',
    );
    final noteC = TextEditingController(
      text: existing?['note'] as String? ?? '',
    );
    final categoryC = TextEditingController(
      text: existing?['category'] as String? ?? '',
    );
    final orderC = TextEditingController(
      text: existing?['order'] != null ? existing!['order'].toString() : '0',
    );

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(docId == null ? 'Add Contact' : 'Edit Contact'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleC,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: phoneC,
                decoration: const InputDecoration(labelText: 'Phone'),
                keyboardType: TextInputType.phone,
              ),
              TextField(
                controller: noteC,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
              ),
              TextField(
                controller: categoryC,
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              TextField(
                controller: orderC,
                decoration: const InputDecoration(labelText: 'Order (number)'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final data = {
                'title': titleC.text.trim(),
                'phone': phoneC.text.trim(),
                'note': noteC.text.trim(),
                'category': categoryC.text.trim().isEmpty
                    ? 'General'
                    : categoryC.text.trim(),
                'order': int.tryParse(orderC.text.trim()) ?? 0,
                'updatedAt': FieldValue.serverTimestamp(),
              };
              final ref = FirebaseFirestore.instance.collection(
                'emergency_numbers',
              );
              if (docId == null) {
                await ref.add({
                  ...data,
                  'createdAt': FieldValue.serverTimestamp(),
                });
              } else {
                await ref.doc(docId).set(data, SetOptions(merge: true));
              }
              if (!mounted) return;
              Navigator.of(ctx).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
