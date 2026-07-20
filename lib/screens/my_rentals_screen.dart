import 'package:flutter/material.dart';
import '../services/api_service.dart';

class MyRentalsScreen extends StatefulWidget {
  const MyRentalsScreen({super.key});

  @override
  State<MyRentalsScreen> createState() => _MyRentalsScreenState();
}

class _MyRentalsScreenState extends State<MyRentalsScreen> {
  late Future<List<dynamic>> _rentalsFuture;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    setState(() {
      _rentalsFuture = ApiService.instance.getMyRentals();
    });
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'active':
        return Colors.blue;
      case 'returned':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> _cancel(int id) async {
    try {
      await ApiService.instance.cancelRental(id);
      _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alquiler cancelado.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis alquileres')),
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
              return const Center(child: Text('Todavía no tienes alquileres.'));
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

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                names.isEmpty ? 'Alquiler #${rental['id']}' : names,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            Chip(
                              label: Text(
                                rental['status_label'] ?? rental['status'],
                                style: const TextStyle(color: Colors.white, fontSize: 12),
                              ),
                              backgroundColor: _statusColor(rental['status']),
                              padding: EdgeInsets.zero,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('${rental['start_date']} → ${rental['end_date']}'),
                        Text('Total: \$${rental['total_price']}'),
                        if (rental['can_be_cancelled'] == true)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => _cancel(rental['id']),
                              child: const Text('Cancelar'),
                            ),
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
