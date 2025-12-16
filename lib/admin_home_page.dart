import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';

import 'admin_set_role_page.dart';

import 'citizen_dashboard_app_bar.dart';

import 'models/report.dart';
import 'admin_emergency_page.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  int selectedIndex = 0;

  // Complaint filters
  String complaintSearch = "";
  String selectedStatus = "All";
  String selectedCategory = "All";
  String sortingMode = "Latest";

  // User search
  String userSearch = "";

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
      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: CitizenDashboardAppBar(
          pageTitle: 'Admin Dashboard',
          minimal: true,
        ),
      ),
      body: Row(
        children: [
          _buildNavigationRail(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _buildMainContent(),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.person_add),
        label: const Text("Promote User"),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminSetRolePage()),
          );
        },
      ),
    );
  }

  // ------------------------------------------------------------------
  // Navigation Rail
  // ------------------------------------------------------------------
  NavigationRail _buildNavigationRail() {
    return NavigationRail(
      selectedIndex: selectedIndex,
      extended: true,
      backgroundColor: const Color(0xFF1E1E1E),
      onDestinationSelected: (i) => setState(() => selectedIndex = i),
      selectedLabelTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
      unselectedLabelTextStyle: const TextStyle(color: Colors.white70),
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.dashboard),
          label: Text("Dashboard"),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.report),
          label: Text("Complaints"),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.account_circle),
          label: Text("Mayors"),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.groups),
          label: Text("Councillors"),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.notifications),
          label: Text("Notifications"),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.people),
          label: Text("Users"),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.settings),
          label: Text("Configurations"),
        ),
      ],
    );
  }

  // ------------------------------------------------------------------
  // MAIN CONTENT
  // ------------------------------------------------------------------
  Widget _buildMainContent() {
    if (selectedIndex == 0) return _buildAnalyticsDashboard();

    if (selectedIndex == 1) return _buildComplaintsPage();

    if (selectedIndex == 5) return _buildUsersPage();

    if (selectedIndex == 6) return const AdminEmergencyPage();

    return Center(
      child: Text(
        "You selected: ${pages[selectedIndex]}",
        style: const TextStyle(fontSize: 22),
      ),
    );
  }

  // ******************************************************************
  //                       ANALYTICS DASHBOARD
  // ******************************************************************
  Widget _buildAnalyticsDashboard() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('reports').snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final reports = snap.data!.docs
            .map((d) => Report.fromDocument(d))
            .toList();

        int pending = reports.where((r) => r.status == "Pending").length;
        int progress = reports.where((r) => r.status == "In Progress").length;
        int resolved = reports.where((r) => r.status == "Resolved").length;

        // Category counts
        Map<String, int> catCount = {};
        for (var r in reports) {
          catCount[r.category] = (catCount[r.category] ?? 0) + 1;
        }

        // Monthly counts
        Map<String, int> monthly = {};
        for (var r in reports) {
          if (r.createdAt != null) {
            final date = r.createdAt!;
            final key = "${date.year}-${date.month.toString().padLeft(2, '0')}";
            monthly[key] = (monthly[key] ?? 0) + 1;
          }
        }

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Analytics Dashboard",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 600) {
                    // Stack vertically on small screens
                    return Column(
                      children: [
                        _statCard(
                          "Pending",
                          pending,
                          Colors.orange,
                          isInRow: false,
                        ),
                        const SizedBox(height: 12),
                        _statCard(
                          "In Progress",
                          progress,
                          Colors.blue,
                          isInRow: false,
                        ),
                        const SizedBox(height: 12),
                        _statCard(
                          "Resolved",
                          resolved,
                          Colors.green,
                          isInRow: false,
                        ),
                      ],
                    );
                  } else {
                    // Row layout on larger screens
                    return Row(
                      children: [
                        _statCard(
                          "Pending",
                          pending,
                          Colors.orange,
                          isInRow: true,
                        ),
                        _statCard(
                          "In Progress",
                          progress,
                          Colors.blue,
                          isInRow: true,
                        ),
                        _statCard(
                          "Resolved",
                          resolved,
                          Colors.green,
                          isInRow: true,
                        ),
                      ],
                    );
                  }
                },
              ),
              const SizedBox(height: 30),
              const Text(
                "Category Distribution",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _buildCategoryBarChart(catCount),
              const SizedBox(height: 30),
              const Text(
                "Complaints Per Month",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _buildMonthlyFilledChart(monthly),
              const SizedBox(height: 30),
              const Text(
                "Status Breakdown",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _buildStatusDonutChart(
                pending: pending,
                progress: progress,
                resolved: resolved,
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------------- STAT CARD ----------------
  Widget _statCard(
    String label,
    int value,
    Color color, {
    bool isInRow = true,
  }) {
    Widget card = Container(
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1.4),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );

    return isInRow ? Expanded(child: card) : card;
  }

  // ---------------- 1C: 3D BAR CHART ----------------
  Widget _buildCategoryBarChart(Map<String, int> data) {
    if (data.isEmpty) {
      return const SizedBox(
        height: 250,
        child: Center(child: Text("No category data available")),
      );
    }

    final entries = data.entries.toList();
    return SizedBox(
      height: 250,
      child: BarChart(
        BarChartData(
          barGroups: entries.asMap().entries.map((e) {
            return BarChartGroupData(
              x: e.key,
              barRods: [
                BarChartRodData(
                  toY: e.value.value.toDouble(),
                  width: 22,
                  borderRadius: BorderRadius.circular(8),
                  gradient: LinearGradient(
                    colors: [Colors.blueAccent, Colors.lightBlueAccent],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ],
            );
          }).toList(),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, m) {
                  int index = v.toInt();
                  if (index < 0 || index >= entries.length) return Container();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      entries[index].key,
                      style: const TextStyle(fontSize: 10),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
        ),
      ),
    );
  }

  // ---------------- 2C: FILLED AREA LINE CHART ----------------
  Widget _buildMonthlyFilledChart(Map<String, int> data) {
    if (data.isEmpty) {
      return const SizedBox(
        height: 250,
        child: Center(child: Text("No monthly data available")),
      );
    }

    final sorted = data.keys.toList()..sort();
    List<FlSpot> spots = [];
    for (int i = 0; i < sorted.length; i++) {
      spots.add(FlSpot(i.toDouble(), data[sorted[i]]!.toDouble()));
    }

    return SizedBox(
      height: 250,
      child: LineChart(
        LineChartData(
          minY: 0,
          lineBarsData: [
            LineChartBarData(
              isCurved: true,
              spots: spots,
              barWidth: 3,
              color: Colors.deepOrange,
              belowBarData: BarAreaData(
                show: true,
                color: Colors.deepOrange.withValues(alpha: 0.3),
              ),
            ),
          ],
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, meta) {
                  int index = v.toInt();
                  if (index < 0 || index >= sorted.length) return Container();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      sorted[index],
                      style: const TextStyle(fontSize: 10),
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
        ),
      ),
    );
  }

  // ---------------- 3C: DONUT CHART + CENTER LABEL ----------------
  Widget _buildStatusDonutChart({
    required int pending,
    required int progress,
    required int resolved,
  }) {
    final total = pending + progress + resolved;

    if (total == 0) {
      return const SizedBox(
        height: 260,
        child: Center(child: Text("No data available")),
      );
    }

    return SizedBox(
      height: 260,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 3,
              centerSpaceRadius: 70,
              sections: [
                PieChartSectionData(
                  color: Colors.orange,
                  value: pending.toDouble(),
                  title: "P",
                ),
                PieChartSectionData(
                  color: Colors.blue,
                  value: progress.toDouble(),
                  title: "IP",
                ),
                PieChartSectionData(
                  color: Colors.green,
                  value: resolved.toDouble(),
                  title: "R",
                ),
              ],
            ),
          ),
          Text(
            "Total\n$total",
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // ******************************************************************
  //                      COMPLAINTS PAGE (your list)
  // ******************************************************************
  Widget _buildComplaintsPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Complaints",
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        // Search bar
        TextField(
          onChanged: (v) => setState(() => complaintSearch = v.toLowerCase()),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: "Search complaints...",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        const SizedBox(height: 15),
        Expanded(child: _buildComplaintsList()),
      ],
    );
  }

  Widget _buildComplaintsList() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('reports')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final reports = snap.data!.docs
            .map((d) => Report.fromDocument(d))
            .toList();

        // Apply search
        final filtered = reports.where((r) {
          return r.title.toLowerCase().contains(complaintSearch) ||
              r.userEmail.toLowerCase().contains(complaintSearch);
        }).toList();

        if (filtered.isEmpty) {
          return const Center(
            child: Text("No complaints found", style: TextStyle(fontSize: 16)),
          );
        }

        return ListView.builder(
          itemCount: filtered.length,
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemBuilder: (context, i) {
            final r = filtered[i];
            return _buildComplaintCard(r);
          },
        );
      },
    );
  }

  // ******************************************************************
  //                       USERS PAGE
  // ******************************************************************
  Widget _buildUsersPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Users",
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        TextField(
          onChanged: (v) => setState(() => userSearch = v.toLowerCase()),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: "Search users...",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        const SizedBox(height: 15),
        Expanded(child: _buildUsersList()),
      ],
    );
  }

  Widget _buildUsersList() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('users').snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snap.data!.docs;

        final filtered = docs.where((d) {
          final data = d.data();
          final name = ((data['fullName'] ?? data['name']) as String? ?? '')
              .toString()
              .toLowerCase();
          final email = (data['email'] ?? '').toString().toLowerCase();
          return name.contains(userSearch) || email.contains(userSearch);
        }).toList();

        if (filtered.isEmpty) {
          return const Center(
            child: Text("No users found", style: TextStyle(fontSize: 16)),
          );
        }

        return ListView.builder(
          itemCount: filtered.length,
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemBuilder: (context, i) {
            final doc = filtered[i];
            final data = doc.data();
            final name =
                (data['fullName'] ?? data['name']) as String? ?? 'No name';
            final email = (data['email'] as String?) ?? '';
            final role = (data['role'] as String?) ?? '';
            final photo = (data['profileImage'] as String?) ?? '';

            // Color based on role
            Color roleColor;
            switch (role.toLowerCase()) {
              case 'admin':
                roleColor = Colors.redAccent;
                break;
              case 'councillor':
                roleColor = Colors.blueAccent;
                break;
              case 'mayor':
                roleColor = Colors.purpleAccent;
                break;
              default:
                roleColor = Colors.greenAccent;
            }

            return Container(
              margin: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.white, roleColor.withValues(alpha: 0.03)],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: roleColor.withValues(alpha: 0.2),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: roleColor.withValues(alpha: 0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () =>
                      _showUserDetails(context, name, email, role, doc.id),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        // Enhanced Avatar with border
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: roleColor, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: roleColor.withValues(alpha: 0.3),
                                blurRadius: 8,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 32,
                            backgroundColor: roleColor.withValues(alpha: 0.15),
                            backgroundImage: photo.isNotEmpty
                                ? NetworkImage(photo)
                                : null,
                            child: photo.isEmpty
                                ? Text(
                                    name.isNotEmpty
                                        ? name[0].toUpperCase()
                                        : '?',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: roleColor,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        // User Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      name,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          roleColor,
                                          roleColor.withValues(alpha: 0.7),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color: roleColor.withValues(
                                            alpha: 0.4,
                                          ),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      role.isEmpty
                                          ? 'CITIZEN'
                                          : role.toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(
                                    Icons.email_outlined,
                                    size: 16,
                                    color: Colors.grey[600],
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      email,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[700],
                                        fontWeight: FontWeight.w500,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Action Buttons
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _colorfulIconButton(
                              icon: Icons.visibility,
                              color: Colors.blueAccent,
                              tooltip: "View user",
                              onTap: () => _showUserDetails(
                                context,
                                name,
                                email,
                                role,
                                doc.id,
                              ),
                            ),
                            _colorfulIconButton(
                              icon: Icons.edit,
                              color: Colors.orangeAccent,
                              tooltip: "Edit user",
                              onTap: () =>
                                  _editUser(context, doc, name, email, role),
                            ),
                            _colorfulIconButton(
                              icon: Icons.delete,
                              color: Colors.redAccent,
                              tooltip: "Delete user",
                              onTap: () =>
                                  _confirmDeleteUser(context, doc.id, name),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Colorful icon button helper
  Widget _colorfulIconButton({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
        ),
      ),
    );
  }

  // Show user details dialog
  void _showUserDetails(
    BuildContext context,
    String name,
    String email,
    String role,
    String userId,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.person, color: Colors.blueAccent),
            const SizedBox(width: 8),
            Expanded(child: Text(name)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detailRow(Icons.email, 'Email', email),
            const SizedBox(height: 12),
            _detailRow(Icons.badge, 'Role', role.isEmpty ? 'Citizen' : role),
            const SizedBox(height: 12),
            _detailRow(Icons.fingerprint, 'User ID', userId),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Edit user dialog
  void _editUser(
    BuildContext context,
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
    String currentName,
    String currentEmail,
    String currentRole,
  ) async {
    final nameController = TextEditingController(text: currentName);
    final emailController = TextEditingController(text: currentEmail);
    String selectedRole = currentRole.isNotEmpty ? currentRole : 'citizen';
    final scaffold = ScaffoldMessenger.of(context);

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.edit, color: Colors.orangeAccent),
              SizedBox(width: 8),
              Text('Edit User'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Full name',
                    prefixIcon: const Icon(Icons.person),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    prefixIcon: const Icon(Icons.email),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  // ignore: deprecated_member_use
                  value: selectedRole,
                  decoration: InputDecoration(
                    labelText: 'Role',
                    prefixIcon: const Icon(Icons.badge),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'citizen', child: Text('Citizen')),
                    DropdownMenuItem(value: 'admin', child: Text('Admin')),
                    DropdownMenuItem(
                      value: 'councillor',
                      child: Text('Councillor'),
                    ),
                    DropdownMenuItem(value: 'mayor', child: Text('Mayor')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => selectedRole = v);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                try {
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(doc.id)
                      .set({
                        'fullName': nameController.text.trim(),
                        'name': nameController.text.trim(),
                        'email': emailController.text.trim(),
                        'role': selectedRole,
                      }, SetOptions(merge: true));
                  if (!context.mounted) return;
                  scaffold.showSnackBar(
                    SnackBar(
                      content: const Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.white),
                          SizedBox(width: 8),
                          Text('User updated successfully'),
                        ],
                      ),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                } catch (e) {
                  if (!context.mounted) return;
                  scaffold.showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          const Icon(Icons.error, color: Colors.white),
                          const SizedBox(width: 8),
                          Expanded(child: Text('Error: $e')),
                        ],
                      ),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orangeAccent,
                foregroundColor: Colors.white,
              ),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  // Confirm delete dialog
  void _confirmDeleteUser(
    BuildContext context,
    String userId,
    String userName,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.redAccent),
            SizedBox(width: 8),
            Text('Delete User'),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "$userName"?\n\nThis action cannot be undone.',
          style: const TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(userId)
                    .delete();

                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.white),
                        SizedBox(width: 8),
                        Text('User deleted successfully'),
                      ],
                    ),
                    backgroundColor: Colors.green,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              } catch (e) {
                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        const Icon(Icons.error, color: Colors.white),
                        const SizedBox(width: 8),
                        Expanded(child: Text('Delete failed: $e')),
                      ],
                    ),
                    backgroundColor: Colors.red,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // Build colorful complaint card
  Widget _buildComplaintCard(Report report) {
    Color statusColor;
    IconData statusIcon;
    switch (report.status.toLowerCase()) {
      case 'pending':
        statusColor = Colors.orangeAccent;
        statusIcon = Icons.pending;
        break;
      case 'in progress':
        statusColor = Colors.blueAccent;
        statusIcon = Icons.hourglass_empty;
        break;
      case 'resolved':
        statusColor = Colors.greenAccent;
        statusIcon = Icons.check_circle;
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.help;
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, statusColor.withValues(alpha: 0.05)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withValues(alpha: 0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: statusColor.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showComplaintDetails(context, report),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                // Enhanced Status indicator with icon
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [statusColor, statusColor.withValues(alpha: 0.7)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: statusColor.withValues(alpha: 0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(statusIcon, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              report.title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.3,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: statusColor,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(statusIcon, size: 16, color: statusColor),
                                const SizedBox(width: 6),
                                Text(
                                  report.status.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: statusColor,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Category and Location
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blueAccent.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.category,
                                  size: 14,
                                  color: Colors.blueAccent,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  report.category,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.blueAccent[700],
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.purpleAccent.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: 14,
                                  color: Colors.purpleAccent,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    report.location,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.purpleAccent[700],
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Reporter and Time
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline,
                            size: 14,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              report.userEmail,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[700],
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (report.createdAt != null) ...[
                            const SizedBox(width: 12),
                            Icon(
                              Icons.access_time,
                              size: 14,
                              color: Colors.grey[500],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatDate(report.createdAt!),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.chevron_right,
                    color: statusColor,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  // Show complaint details dialog
  void _showComplaintDetails(BuildContext context, Report report) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 700, maxHeight: 800),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _getStatusColor(report.status).withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _getStatusColor(
                          report.status,
                        ).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.report_problem,
                        color: _getStatusColor(report.status),
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            report.title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Incident #${report.id ?? 'N/A'}',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(
                            report.status,
                          ).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getStatusIcon(report.status),
                              color: _getStatusColor(report.status),
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              report.status.toUpperCase(),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: _getStatusColor(report.status),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Details
                      _buildComplaintDetailRow(
                        Icons.person,
                        'Reporter',
                        report.userEmail,
                      ),
                      const SizedBox(height: 16),
                      _buildComplaintDetailRow(
                        Icons.category,
                        'Category',
                        report.category,
                      ),
                      const SizedBox(height: 16),
                      _buildComplaintDetailRow(
                        Icons.location_on,
                        'Location',
                        report.location,
                      ),
                      const SizedBox(height: 16),
                      if (report.createdAt != null)
                        _buildComplaintDetailRow(
                          Icons.access_time,
                          'Date Created',
                          _formatFullDate(report.createdAt!),
                        ),
                      const SizedBox(height: 16),
                      _buildComplaintDetailRow(
                        Icons.description,
                        'Description',
                        report.description,
                        isMultiline: true,
                      ),
                      const SizedBox(height: 16),
                      // Image if available
                      if (report.imageUrl.isNotEmpty) ...[
                        const Text(
                          'Photo',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            report.imageUrl,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 200,
                                color: Colors.grey[200],
                                child: const Center(
                                  child: Icon(Icons.broken_image, size: 48),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ],
                  ),
                ),
              ),
              // Status buttons
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Update Status',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatusButton(
                            context,
                            'Pending',
                            Colors.orangeAccent,
                            Icons.pending,
                            report,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatusButton(
                            context,
                            'In Progress',
                            Colors.blueAccent,
                            Icons.hourglass_empty,
                            report,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatusButton(
                            context,
                            'Resolved',
                            Colors.greenAccent,
                            Icons.check_circle,
                            report,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComplaintDetailRow(
    IconData icon,
    String label,
    String value, {
    bool isMultiline = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: isMultiline ? null : 2,
                overflow: isMultiline ? null : TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusButton(
    BuildContext context,
    String status,
    Color color,
    IconData icon,
    Report report,
  ) {
    final isSelected = report.status.toLowerCase() == status.toLowerCase();
    return ElevatedButton(
      onPressed: isSelected
          ? null
          : () => _updateComplaintStatus(context, report, status),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected
            ? color.withValues(alpha: 0.3)
            : color.withValues(alpha: 0.15),
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected ? color : color.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        elevation: isSelected ? 4 : 0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(
            status,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orangeAccent;
      case 'in progress':
        return Colors.blueAccent;
      case 'resolved':
        return Colors.greenAccent;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.pending;
      case 'in progress':
        return Icons.hourglass_empty;
      case 'resolved':
        return Icons.check_circle;
      default:
        return Icons.help;
    }
  }

  String _formatFullDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = date.hour > 12 ? date.hour - 12 : date.hour;
    final amPm = date.hour >= 12 ? 'PM' : 'AM';
    final minute = date.minute.toString().padLeft(2, '0');
    return '${months[date.month - 1]} ${date.day}, ${date.year}, $hour:$minute $amPm';
  }

  // Update complaint status and send notification
  Future<void> _updateComplaintStatus(
    BuildContext context,
    Report report,
    String newStatus,
  ) async {
    try {
      // Verify admin role first
      final currentUserId = FirebaseAuth.instance.currentUser?.uid;
      if (currentUserId == null) {
        throw Exception('User not authenticated');
      }

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUserId)
          .get();
      if (!userDoc.exists) {
        throw Exception(
          'User document not found. Please ensure you are logged in.',
        );
      }

      final userRole = userDoc.data()?['role'] as String?;
      if (userRole?.toLowerCase() != 'admin') {
        throw Exception('Permission denied. Admin role required.');
      }

      // Update status in Firestore
      await FirebaseFirestore.instance
          .collection('reports')
          .doc(report.id)
          .update({'status': newStatus});

      // Create notification for the user
      try {
        await FirebaseFirestore.instance.collection('notifications').add({
          'userId': report.userId,
          'userEmail': report.userEmail,
          'title': 'Complaint Status Updated',
          'message':
              'Your complaint "${report.title}" status has been updated to "$newStatus"',
          'type': 'status_update',
          'reportId': report.id,
          'reportTitle': report.title,
          'status': newStatus,
          'read': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (notifError) {
        // Log notification error but don't fail the status update
        debugPrint('Notification creation failed: $notifError');
      }

      if (!context.mounted) return;
      Navigator.pop(context); // Close dialog

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Status updated to $newStatus. Notification sent to user.',
                ),
              ),
            ],
          ),
          backgroundColor: _getStatusColor(newStatus),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      String errorMessage = 'Error updating status: $e';
      if (e.toString().contains('permission-denied')) {
        errorMessage =
            'Permission denied. Please ensure:\n'
            '1. Your user document has role="admin"\n'
            '2. Firestore rules are deployed\n'
            '3. If using emulators, restart them';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(errorMessage, style: const TextStyle(fontSize: 13)),
              ),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }
}
