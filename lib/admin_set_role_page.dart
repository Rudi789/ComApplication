import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminSetRolePage extends StatefulWidget {
  const AdminSetRolePage({super.key});

  @override
  State<AdminSetRolePage> createState() => _AdminSetRolePageState();
}

class _AdminSetRolePageState extends State<AdminSetRolePage> {
  final _emailController = TextEditingController();
  bool _isLoading = false;

  Future<void> _promoteByEmail() async {
    final email = _emailController.text.trim().toLowerCase();
    if (email.isEmpty || !email.contains('@')) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Enter a valid email')));
      }
      return;
    }

    setState(() => _isLoading = true);
    try {
      final usersRef = FirebaseFirestore.instance.collection('users');
      final query = await usersRef.where('email', isEqualTo: email).get();
      if (query.docs.isEmpty) {
        // No user doc exists with this email
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No user found with that email in Firestore'),
            ),
          );
        }
      } else {
        for (final doc in query.docs) {
          await usersRef.doc(doc.id).set({
            'role': 'admin',
          }, SetOptions(merge: true));
        }
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Promoted to admin')));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Promote User to Admin'),
        backgroundColor: const Color.fromARGB(196, 255, 255, 255),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Enter the user email to promote to admin. The user must have a document in `users/{uid}` in Firestore.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'User Email',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _promoteByEmail,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D1B2A),
                    ),
                    child: const Text('Promote to Admin'),
                  ),
          ],
        ),
      ),
    );
  }
}
