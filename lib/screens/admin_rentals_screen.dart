import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AdminRentalsScreen extends StatefulWidget {
  const AdminRentalsScreen({super.key});

  @override
  State<AdminRentalsScreen> createState() => _AdminRentalsScreenState();
}

class _AdminRentalsScreenState extends State<AdminRentalsScreen> {
  late Future<List<dynamic>> _rentalsFuture;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    setState(() {
      _rentalsFuture = ApiService.instance.getAdminRentals();
    });
  }

  Future<void> _act(Future<void> Function() action, String successMsg) async {
    try {
      await action();
      _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(successMsg)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alquileres')),
      body: RefreshIndicator(
        onRefresh: () async => _reload(),
        child: FutureBuilder<List<dynamic>>(
          future: _rentalsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            final rentals = snapshot.data ?? [];
            if (rentals.isEmpty) {
              return const Center(child: Text('No hay alquileres.'));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: rentals.length,
              itemBuilder: (context, index) {
                final rental = rentals[index];
                final items = (rental['items'] as List?) ?? [];
                final names = items
                    .map((i) => i['equipment']?['name'] ?? '')
                    .where((n) => n.toString().isNotEmpty)
                    .join(', ');
                final status = rental['status'];

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rental['client']?['name'] ?? 'Cliente',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(names.isEmpty ? 'Alquiler #${rental['id']}' : names),
                        Text('${rental['start_date']} → ${rental['end_date']}'),
                        Text('Estado: ${rental['status_label'] ?? status}'),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (status == 'pending')
                              ElevatedButton(
                                onPressed: () => _act(
                                  () => ApiService.instance.approveRental(rental['id']),
                                  'Alquiler aprobado.',
                                ),
                                child: const Text('Aprobar'),
                              ),
                            if (status == 'active') ...[
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () => _act(
                                  () => ApiService.instance.returnRental(rental['id']),
                                  'Devolución registrada.',
                                ),
                                child: const Text('Registrar devolución'),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
