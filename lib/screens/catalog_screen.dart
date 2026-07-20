import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'create_rental_screen.dart';
import 'my_rentals_screen.dart';
import 'admin_dashboard_screen.dart';
import 'login_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late Future<List<dynamic>> _equipmentFuture;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _equipmentFuture = ApiService.instance.getEquipment();
  }

  void _reload({String? search}) {
    setState(() {
      _equipmentFuture = ApiService.instance.getEquipment(search: search);
    });
  }

  Future<void> _logout() async {
    await ApiService.instance.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ApiService.instance.isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo de equipos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: _logout,
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.indigo),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    ApiService.instance.currentUser?['name'] ?? '',
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  Text(
                    isAdmin ? 'Administrador' : 'Cliente',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.storefront),
              title: const Text('Catálogo'),
              onTap: () => Navigator.pop(context),
            ),
            if (!isAdmin)
              ListTile(
                leading: const Icon(Icons.receipt_long),
                title: const Text('Mis alquileres'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MyRentalsScreen()),
                  );
                },
              ),
            if (isAdmin)
              ListTile(
                leading: const Icon(Icons.dashboard),
                title: const Text('Panel de administración'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
                  );
                },
              ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar equipo...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onSubmitted: (v) => _reload(search: v),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: _equipmentFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                final equipment = snapshot.data ?? [];
                if (equipment.isEmpty) {
                  return const Center(child: Text('No hay equipos disponibles.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: equipment.length,
                  itemBuilder: (context, index) {
                    final item = equipment[index];
                    final available = item['status'] == 'available';
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: available ? Colors.green[100] : Colors.grey[300],
                          child: Icon(
                            Icons.handyman,
                            color: available ? Colors.green[800] : Colors.grey[600],
                          ),
                        ),
                        title: Text(item['name'] ?? ''),
                        subtitle: Text(
                          '${item['category']?['name'] ?? ''} · \$${item['daily_price']} / día\n'
                          'Estado: ${item['status']}',
                        ),
                        isThreeLine: true,
                        trailing: available && !isAdmin
                            ? IconButton(
                                icon: const Icon(Icons.add_shopping_cart, color: Colors.indigo),
                                tooltip: 'Alquilar',
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => CreateRentalScreen(equipment: item),
                                    ),
                                  );
                                },
                              )
                            : null,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
