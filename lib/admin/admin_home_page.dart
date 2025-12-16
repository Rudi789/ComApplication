import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../admin_set_role_page.dart';
import '../citizen_dashboard_app_bar.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  int selectedIndex = 0;

  final List<String> pages = [
    'Dashboard',
    'Complaints',
    'Mayors',
    'Councillors',
    'Notifications',
    'Users',
    'Configurations',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: CitizenDashboardAppBar(
          pageTitle: 'Admin Dashboard',
          minimal: true,
        ),
      ),
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) =>
                setState(() => selectedIndex = index),
            extended: true,
            backgroundColor: const Color(0xFF1E1E1E),
            unselectedIconTheme: const IconThemeData(color: Colors.white70),
            unselectedLabelTextStyle: const TextStyle(color: Colors.white70),
            selectedIconTheme: const IconThemeData(color: Colors.white),
            selectedLabelTextStyle: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.dashboard),
                label: Text('Dashboard'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.report),
                label: Text('Complaints'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.account_circle),
                label: Text('Mayors'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.groups),
                label: Text('Councillors'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.notifications),
                label: Text('Notifications'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.people),
                label: Text('Users'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.settings),
                label: Text('Configurations'),
              ),
            ],
          ),

          // Main content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: _buildMainContent(),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const AdminSetRolePage())),
        icon: const Icon(Icons.person_add),
        label: const Text('Promote user'),
      ),
    );
  }

  Widget _buildMainContent() {
    if (selectedIndex == 5) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Users',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
              // fetch all users once then filter client-side to include citizens
              future: FirebaseFirestore.instance.collection('users').get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No users found'));
                }
                final allDocs = snapshot.data!.docs;
                // consider a document a citizen if role is missing/empty or equals 'citizen' (case-insensitive)
                final citizenDocs = allDocs.where((d) {
                  final r = (d.data()['role'] as String?)?.toLowerCase();
                  return r == null || r.isEmpty || r == 'citizen';
                }).toList();
                final docs = citizenDocs;
                final total = docs.length;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Text(
                        'Citizen Users ($total)',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        itemCount: docs.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, i) {
                          final doc = docs[i];
                          final data = doc.data();
                          final name =
                              (data['fullName'] ?? data['name']) as String? ??
                              'No name';
                          final email = (data['email'] as String?) ?? '';
                          final role = (data['role'] as String?) ?? '';
                          final photo = (data['profileImage'] as String?) ?? '';

                          return ListTile(
                            leading: CircleAvatar(
                              backgroundImage: photo.isNotEmpty
                                  ? NetworkImage(photo)
                                  : null,
                              child: photo.isEmpty
                                  ? Text(
                                      name.isNotEmpty
                                          ? name[0].toUpperCase()
                                          : '?',
                                    )
                                  : null,
                            ),
                            title: Text(name),
                            subtitle: Text(email),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) async {
                                final usersRef = FirebaseFirestore.instance
                                    .collection('users');
                                final scaffold = ScaffoldMessenger.of(context);
                                if (value == 'view') {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: Text(name),
                                      content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text('Email: $email'),
                                          const SizedBox(height: 8),
                                          Text('Role: $role'),
                                          const SizedBox(height: 8),
                                          Text('UID: ${doc.id}'),
                                        ],
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.of(context).pop(),
                                          child: const Text('Close'),
                                        ),
                                      ],
                                    ),
                                  );
                                } else if (value == 'edit') {
                                  final nameController = TextEditingController(
                                    text: name,
                                  );
                                  final emailController = TextEditingController(
                                    text: email,
                                  );
                                  String selectedRole = role.isNotEmpty
                                      ? role
                                      : 'citizen';
                                  await showDialog<void>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text('Edit user'),
                                      content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          TextField(
                                            controller: nameController,
                                            decoration: const InputDecoration(
                                              labelText: 'Full name',
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          TextField(
                                            controller: emailController,
                                            decoration: const InputDecoration(
                                              labelText: 'Email',
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          DropdownButtonFormField<String>(
                                            initialValue: selectedRole,
                                            items: const [
                                              DropdownMenuItem(
                                                value: 'citizen',
                                                child: Text('Citizen'),
                                              ),
                                              DropdownMenuItem(
                                                value: 'admin',
                                                child: Text('Admin'),
                                              ),
                                              DropdownMenuItem(
                                                value: 'councillor',
                                                child: Text('Councillor'),
                                              ),
                                            ],
                                            onChanged: (v) => selectedRole =
                                                v ?? selectedRole,
                                            decoration: const InputDecoration(
                                              labelText: 'Role',
                                            ),
                                          ),
                                        ],
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.of(context).pop(),
                                          child: const Text('Cancel'),
                                        ),
                                        ElevatedButton(
                                          onPressed: () async {
                                            Navigator.of(context).pop();
                                            try {
                                              await usersRef.doc(doc.id).set({
                                                'fullName': nameController.text
                                                    .trim(),
                                                'email': emailController.text
                                                    .trim(),
                                                'role': selectedRole,
                                              }, SetOptions(merge: true));
                                              if (!mounted) return;
                                              scaffold.showSnackBar(
                                                const SnackBar(
                                                  content: Text('User updated'),
                                                ),
                                              );
                                            } catch (e) {
                                              if (!mounted) return;
                                              scaffold.showSnackBar(
                                                SnackBar(
                                                  content: Text('Error: $e'),
                                                ),
                                              );
                                            }
                                          },
                                          child: const Text('Save'),
                                        ),
                                      ],
                                    ),
                                  );
                                } else if (value == 'delete') {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text('Delete user'),
                                      content: Text(
                                        'Delete user "$name"? This cannot be undone.',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.of(context).pop(false),
                                          child: const Text('Cancel'),
                                        ),
                                        ElevatedButton(
                                          onPressed: () =>
                                              Navigator.of(context).pop(true),
                                          child: const Text('Delete'),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) {
                                    try {
                                      await usersRef.doc(doc.id).delete();
                                      if (!mounted) return;
                                      scaffold.showSnackBar(
                                        const SnackBar(
                                          content: Text('User deleted'),
                                        ),
                                      );
                                    } catch (e) {
                                      if (!mounted) return;
                                      scaffold.showSnackBar(
                                        SnackBar(
                                          content: Text('Delete failed: $e'),
                                        ),
                                      );
                                    }
                                  }
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'view',
                                  child: Text('View'),
                                ),
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      );
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.admin_panel_settings, size: 72, color: Colors.blueAccent),
          const SizedBox(height: 12),
          Text('You selected: ${pages[selectedIndex]}'),
        ],
      ),
    );
  }
}
