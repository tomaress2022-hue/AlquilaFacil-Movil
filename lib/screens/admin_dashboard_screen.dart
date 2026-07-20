import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'admin_rentals_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late Future<Map<String, dynamic>> _dashboardFuture;

  @override
  void initState() {
    super.initState();
    _dashboardFuture = ApiService.instance.getAdminDashboard();
  }

  Widget _statCard(String label, dynamic value, Color color) {
    return Expanded(
      child: Card(
        color: color.withOpacity(0.1),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(
                '$value',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
              ),
              const SizedBox(height: 4),
              Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Panel de administración')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _dashboardFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final stats = snapshot.data?['stats'] ?? {};

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  _statCard('Disponibles', stats['equipment_available'] ?? 0, Colors.green),
                  const SizedBox(width: 8),
                  _statCard('Alquilados', stats['equipment_rented'] ?? 0, Colors.blue),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _statCard('Pendientes', stats['rentals_pending'] ?? 0, Colors.orange),
                  const SizedBox(width: 8),
                  _statCard('Activos', stats['rentals_active'] ?? 0, Colors.indigo),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.pending_actions),
                label: const Text('Gestionar solicitudes de alquiler'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AdminRentalsScreen()),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
