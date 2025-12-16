import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CitizenHomePage extends StatefulWidget {
  const CitizenHomePage({super.key});

  @override
  State<CitizenHomePage> createState() => _CitizenHomePageState();
}

class _CitizenHomePageState extends State<CitizenHomePage> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  int myReports = 0;
  int pendingReports = 0;
  int inProgressReports = 0;

  String userName = "";
  String userEmail = "";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  StreamSubscription<QuerySnapshot>? _reportsSub;
  StreamSubscription<QuerySnapshot>? _globalPendingSub;

  Future<void> _loadUserData() async {
    final user = _auth.currentUser;
    if (user != null) {
      setState(() {
        userEmail = user.email ?? "";
        userName = user.displayName ?? user.email!.split('@')[0];
      });
      _subscribeToReportCounts(user.uid);
    }
    // Always subscribe to the global pending reports count
    _subscribeToGlobalPending();
  }

  void _subscribeToReportCounts(String userId) {
    // Cancel any existing subscription
    _reportsSub?.cancel();
    _reportsSub = _firestore
        .collection('reports')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .listen((snap) {
          final docs = snap.docs;
          final inProgress = docs.where((d) {
            final data = d.data();
            final s = data['status'];
            return s == 'In Progress';
          }).length;

          if (mounted) {
            setState(() {
              myReports = snap.size;
              inProgressReports = inProgress;
            });
          }
        });
  }

  void _subscribeToGlobalPending() {
    _globalPendingSub?.cancel();
    _globalPendingSub = _firestore
        .collection('reports')
        .where('status', isEqualTo: 'Pending')
        .snapshots()
        .listen((snap) {
          if (mounted) {
            setState(() {
              pendingReports = snap.size;
            });
          }
        });
  }

  @override
  void dispose() {
    _reportsSub?.cancel();
    _globalPendingSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F6FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1B2A),
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Community Infrastructure",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              "Citizen Dashboard",
              style: TextStyle(fontSize: 13, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _loadUserData,
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.settings)),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // === TOP STAT CARDS ===
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatCard(
                  "My Reports",
                  myReports.toString(),
                  Colors.white,
                ),
                _buildStatCard(
                  "Pending",
                  pendingReports.toString(),
                  const Color(0xFFFFF6CC),
                ),
                _buildStatCard(
                  "In Progress",
                  inProgressReports.toString(),
                  const Color(0xFFDDEBFF),
                ),
              ],
            ),
            const SizedBox(height: 25),
            const SizedBox(height: 30),
            // You can reuse your quick actions, category grid, and updates sections here
          ],
        ),
      ),
    );
  }

  // ===== Helper Widgets =====

  Widget _buildStatCard(String title, String count, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
            const SizedBox(height: 8),
            Text(
              count,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

// new additions
