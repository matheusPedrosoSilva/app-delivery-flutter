class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
  });

  final int id;
  final String name;
  final String description;
  final double price;
}

class OrderLine {
  const OrderLine({required this.productName, required this.quantity});

  final String productName;
  final int quantity;
}

class CustomerOrder {
  const CustomerOrder({
    required this.id,
    required this.status,
    required this.restaurantName,
    required this.total,
    required this.estimatedAt,
    required this.items,
  });

  final int id;
  final String status;
  final String restaurantName;
  final double total;
  final DateTime? estimatedAt;
  final List<OrderLine> items;

  bool get isInProgress =>
      const {'pending', 'preparing', 'ready', 'in_delivery'}.contains(status);

  String get statusLabel => switch (status) {
    'pending' => 'Aguardando',
    'preparing' => 'Em preparo',
    'ready' => 'Pronto',
    'in_delivery' => 'Em entrega',
    'delivered' => 'Entregue',
    'cancelled' => 'Cancelado',
    _ => status,
  };
}
