import 'package:flutter/material.dart';

import 'data/models.dart';
import 'data/mysql_data_source.dart';

class PedidosScreen extends StatefulWidget {
  const PedidosScreen({super.key});

  @override
  State<PedidosScreen> createState() => _PedidosScreenState();
}

class _PedidosScreenState extends State<PedidosScreen> {
  bool _emAndamento = true;
  late Future<List<CustomerOrder>> _ordersFuture;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  void _loadOrders() {
    _ordersFuture = MySqlDataSource.getOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF4F4),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "ACOMPANHAMENTO",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: Color(0xFF4A86C5),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Meus pedidos",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF202938),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: Color(0xFFE8DCDC)),
                    bottom: BorderSide(color: Color(0xFFE8DCDC)),
                  ),
                ),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F1F3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _tabButton(
                          title: "Em andamento",
                          selected: _emAndamento,
                          onTap: () => setState(() => _emAndamento = true),
                        ),
                      ),
                      Expanded(
                        child: _tabButton(
                          title: "Anteriores",
                          selected: !_emAndamento,
                          onTap: () => setState(() => _emAndamento = false),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                child: FutureBuilder<List<CustomerOrder>>(
                  future: _ordersFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    if (snapshot.hasError) {
                      return Column(
                        children: [
                          Text(
                            "Não foi possível carregar os pedidos.\n"
                            "${snapshot.error}",
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: () => setState(_loadOrders),
                            child: const Text("Tentar novamente"),
                          ),
                        ],
                      );
                    }

                    final orders = snapshot.data!
                        .where((order) => order.isInProgress == _emAndamento)
                        .toList();
                    if (orders.isEmpty) {
                      return Center(
                        child: Text(
                          _emAndamento
                              ? "Nenhum pedido em andamento."
                              : "Nenhum pedido anterior.",
                        ),
                      );
                    }

                    return Column(
                      children: [
                        for (var index = 0; index < orders.length; index++) ...[
                          if (index > 0) const SizedBox(height: 14),
                          _pedidoCard(orders[index]),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 2,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFF6DADA),
        height: 68,
        onDestinationSelected: (index) {
          if (index == 0) {
            Navigator.pushReplacementNamed(context, "home");
          } else if (index == 1) {
            Navigator.pushReplacementNamed(context, "buscar");
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: "Home",
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: "Buscar",
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: "Pedidos",
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: "Perfil",
          ),
        ],
      ),
    );
  }

  Widget _tabButton({
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: selected ? Border.all(color: const Color(0xFFE2E2E6)) : null,
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? const Color(0xFFC62828) : const Color(0xFF8B8E95),
          ),
        ),
      ),
    );
  }

  Widget _pedidoCard(CustomerOrder order) {
    final mostrarDetalhes = order.isInProgress;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E2E2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  "Pedido #${order.id.toString().padLeft(4, '0')}",
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF4A86C5),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE7E7),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFF3CACA)),
                ),
                child: Text(
                  order.statusLabel,
                  style: const TextStyle(fontSize: 9, color: Color(0xFFB83232)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            order.restaurantName,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF202938),
            ),
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < order.items.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == order.items.length - 1 ? 0 : 8,
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E5EA),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: const Color(0xFF8E94A0),
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: const Center(
                      child: Text(
                        "Imagem",
                        style: TextStyle(fontSize: 6, color: Colors.grey),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "${order.items[i].quantity}x ${order.items[i].productName}",
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF4B4F58),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFE4E4E4)),
          const SizedBox(height: 12),
          Row(
            children: [
              if (mostrarDetalhes) ...[
                const Text(
                  "Previsão: ",
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
                if (order.estimatedAt != null)
                  Text(
                    "${order.estimatedAt!.hour.toString().padLeft(2, '0')}:"
                    "${order.estimatedAt!.minute.toString().padLeft(2, '0')}",
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
              ],
              const Spacer(),
              Text(
                "R\$ ${order.total.toStringAsFixed(2).replaceAll('.', ',')}",
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF202938),
                ),
              ),
            ],
          ),
          if (mostrarDetalhes) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 38,
              child: OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF202938),
                  side: const BorderSide(color: Color(0xFF202938)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  "Acompanhar pedido",
                  style: TextStyle(fontSize: 11),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
