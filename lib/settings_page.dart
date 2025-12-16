import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF0D1B2A),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            const Text(
              'Quick Access',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Access important information and services',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),

            // Settings Cards Grid
            _buildSettingsCard(
              icon: Icons.contacts,
              title: 'Contacts',
              subtitle: 'Municipality contact information',
              color: Colors.blueAccent,
              onTap: () => _showContacts(context),
            ),
            const SizedBox(height: 16),
            _buildSettingsCard(
              icon: Icons.public,
              title: 'Website',
              subtitle: 'Visit our official website',
              color: Colors.purpleAccent,
              onTap: () => _showWebsite(context),
            ),
            const SizedBox(height: 16),
            _buildSettingsCard(
              icon: Icons.warning,
              title: 'Emergency',
              subtitle: 'Emergency contact numbers',
              color: Colors.redAccent,
              onTap: () => _showEmergency(context),
            ),
            const SizedBox(height: 16),
            _buildSettingsCard(
              icon: Icons.people,
              title: 'Councillors',
              subtitle: 'Your local representatives',
              color: Colors.greenAccent,
              onTap: () => _showCouncillors(context),
            ),
            const SizedBox(height: 16),
            _buildSettingsCard(
              icon: Icons.info,
              title: 'Who Are We',
              subtitle: 'Learn about our mission',
              color: Colors.orangeAccent,
              onTap: () => _showAbout(context),
            ),
            const SizedBox(height: 16),
            _buildSettingsCard(
              icon: Icons.settings,
              title: 'Options',
              subtitle: 'App preferences and settings',
              color: Colors.tealAccent,
              onTap: () => _showOptions(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: color.withValues(alpha: 0.2), width: 1.5),
        ),
        child: Row(
          children: [
            // Icon container
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            // Text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            // Arrow icon
            Icon(Icons.chevron_right, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  void _showContacts(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => _buildBeautifulDialog(
        context: ctx,
        title: 'Contact Information',
        icon: Icons.contacts,
        color: Colors.blueAccent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildContactItem(
              Icons.business,
              'Municipality',
              '012 358 9999',
              Colors.blueAccent,
              onTap: () => _makePhoneCall('0123589999'),
            ),
            const SizedBox(height: 12),
            _buildContactItem(
              Icons.water_drop,
              'Water Department',
              '012 358 1111',
              Colors.cyanAccent,
              onTap: () => _makePhoneCall('0123581111'),
            ),
            const SizedBox(height: 12),
            _buildContactItem(
              Icons.bolt,
              'Electricity',
              '012 358 2222',
              Colors.amberAccent,
              onTap: () => _makePhoneCall('0123582222'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactItem(
    IconData icon,
    String label,
    String number,
    Color color, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    number,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.phone, color: color),
          ],
        ),
      ),
    );
  }

  void _makePhoneCall(String number) async {
    final uri = Uri.parse('tel:$number');
    try {
      await launchUrl(uri);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error calling: $e')));
      }
    }
  }

  void _showWebsite(BuildContext context) {
    final uri = Uri.parse('https://www.cdm.org.za/author/cdm/');
    _showWebsiteDialog(context, uri);
  }

  void _showWebsiteDialog(BuildContext context, Uri uri) {
    showDialog(
      context: context,
      builder: (ctx) => _buildBeautifulDialog(
        context: ctx,
        title: 'Visit Our Website',
        icon: Icons.public,
        color: Colors.purpleAccent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.purpleAccent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.language,
                size: 48,
                color: Colors.purpleAccent,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              uri.toString(),
              style: const TextStyle(
                fontSize: 14,
                color: Colors.blue,
                decoration: TextDecoration.underline,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  Navigator.pop(ctx);
                  final messenger = ScaffoldMessenger.of(context);
                  try {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  } catch (e) {
                    messenger.showSnackBar(
                      SnackBar(content: Text('Error opening website: $e')),
                    );
                  }
                },
                icon: const Icon(Icons.open_in_new),
                label: const Text('Open Website'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purpleAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEmergency(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => _buildBeautifulDialog(
        context: ctx,
        title: 'Emergency Contacts',
        icon: Icons.warning,
        color: Colors.redAccent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.redAccent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.emergency,
                size: 48,
                color: Colors.redAccent,
              ),
            ),
            const SizedBox(height: 20),
            _buildEmergencyItem(
              Icons.local_police,
              'Police / Emergency',
              '10111',
              Colors.blueAccent,
              onTap: () => _makePhoneCall('10111'),
            ),
            const SizedBox(height: 12),
            _buildEmergencyItem(
              Icons.fire_truck,
              'Fire Department',
              '10177',
              Colors.redAccent,
              onTap: () => _makePhoneCall('10177'),
            ),
            const SizedBox(height: 12),
            _buildEmergencyItem(
              Icons.medical_services,
              'Ambulance',
              '10123',
              Colors.greenAccent,
              onTap: () => _makePhoneCall('10123'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyItem(
    IconData icon,
    String label,
    String number,
    Color color, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 2),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    number,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.phone, color: color, size: 24),
            ),
          ],
        ),
      ),
    );
  }

  void _showCouncillors(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => _buildBeautifulDialog(
        context: ctx,
        title: 'Local Councillors',
        icon: Icons.people,
        color: Colors.greenAccent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildCouncillorItem('Councillor A', 'Ward 1', Icons.person),
            const SizedBox(height: 12),
            _buildCouncillorItem('Councillor B', 'Ward 2', Icons.person),
            const SizedBox(height: 12),
            _buildCouncillorItem('Councillor C', 'Ward 3', Icons.person),
          ],
        ),
      ),
    );
  }

  Widget _buildCouncillorItem(String name, String ward, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.greenAccent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.greenAccent.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.greenAccent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.greenAccent, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ward,
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => _buildBeautifulDialog(
        context: ctx,
        title: 'Who Are We',
        icon: Icons.info,
        color: Colors.orangeAccent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.orangeAccent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.groups,
                size: 48,
                color: Colors.orangeAccent,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'We are the municipal community infrastructure team dedicated to serving our community and improving public services.',
              style: TextStyle(fontSize: 15, height: 1.5),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showOptions(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => _buildBeautifulDialog(
        context: ctx,
        title: 'App Options',
        icon: Icons.settings,
        color: Colors.tealAccent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.tealAccent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.tealAccent.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: SwitchListTile(
                value: _notificationsEnabled,
                onChanged: (value) {
                  setState(() {
                    _notificationsEnabled = value;
                  });
                },
                title: const Text(
                  'Enable Notifications',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Receive updates about your reports'),
                activeTrackColor: Colors.tealAccent,
                activeThumbColor: Colors.white,
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.tealAccent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.tealAccent.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: SwitchListTile(
                value: _darkModeEnabled,
                onChanged: (value) {
                  setState(() {
                    _darkModeEnabled = value;
                  });
                },
                title: const Text(
                  'Dark Mode',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Use dark theme'),
                activeTrackColor: Colors.tealAccent,
                activeThumbColor: Colors.white,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBeautifulDialog({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    required Widget child,
  }) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Content
            child,
          ],
        ),
      ),
    );
  }
}
