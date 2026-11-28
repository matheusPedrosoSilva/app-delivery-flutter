import 'package:mysql_client/mysql_client.dart';

import 'models.dart';

class MySqlDataSource {
  static const _host = String.fromEnvironment(
    'MYSQL_HOST',
    defaultValue: '10.0.2.2',
  );
  static const _port = int.fromEnvironment('MYSQL_PORT', defaultValue: 3306);
  static const _userName = String.fromEnvironment('MYSQL_USER');
  static const _password = String.fromEnvironment('MYSQL_PASSWORD');
  static const _databaseName = String.fromEnvironment(
    'MYSQL_DATABASE',
    defaultValue: 'db_delivery',
  );

  static Future<List<Product>> getProducts() async {
    final connection = await _connect();

    try {
      final result = await connection.execute(
        'SELECT id, name, description, price '
        'FROM products WHERE is_available = 1 ORDER BY name',
      );

      return result.rows.map((row) {
        return Product(
          id: _requiredInt(row.colByName('id'), 'products.id'),
          name: _requiredValue(row.colByName('name'), 'products.name'),
          description: _requiredValue(
            row.colByName('description'),
            'products.description',
          ),
          price: _requiredDouble(row.colByName('price'), 'products.price'),
        );
      }).toList();
    } finally {
      await connection.close();
    }
  }

  static Future<List<CustomerOrder>> getOrders() async {
    final connection = await _connect();

    try {
      final result = await connection.execute(
        'SELECT o.id AS order_id, o.status, o.restaurant_name, o.total, '
        'o.estimated_at, oi.quantity, p.name AS product_name '
        'FROM orders o '
        'LEFT JOIN order_items oi ON oi.order_id = o.id '
        'LEFT JOIN products p ON p.id = oi.product_id '
        'ORDER BY o.created_at DESC, o.id DESC, oi.id',
      );
      final orders = <int, _OrderBuilder>{};

      for (final row in result.rows) {
        final id = _requiredInt(row.colByName('order_id'), 'orders.id');
        final order = orders.putIfAbsent(
          id,
          () => _OrderBuilder(
            id: id,
            status: _requiredValue(row.colByName('status'), 'orders.status'),
            restaurantName: _requiredValue(
              row.colByName('restaurant_name'),
              'orders.restaurant_name',
            ),
            total: _requiredDouble(row.colByName('total'), 'orders.total'),
            estimatedAt: _parseDateTime(row.colByName('estimated_at')),
          ),
        );
        final productName = row.colByName('product_name');

        if (productName != null) {
          order.items.add(
            OrderLine(
              productName: productName,
              quantity: _requiredInt(
                row.colByName('quantity'),
                'order_items.quantity',
              ),
            ),
          );
        }
      }

      return orders.values.map((order) => order.build()).toList();
    } finally {
      await connection.close();
    }
  }

  static Future<MySQLConnection> _connect() async {
    if (_userName.isEmpty || _password.isEmpty) {
      throw StateError(
        'Configure MYSQL_USER and MYSQL_PASSWORD with --dart-define before '
        'running the app.',
      );
    }

    final connection = await MySQLConnection.createConnection(
      host: _host,
      port: _port,
      userName: _userName,
      password: _password,
      databaseName: _databaseName,
    );
    try {
      await connection.connect();
      return connection;
    } catch (_) {
      await connection.close();
      rethrow;
    }
  }

  static String _requiredValue(String? value, String column) {
    if (value == null) {
      throw FormatException('Unexpected NULL in $column.');
    }
    return value;
  }

  static int _requiredInt(String? value, String column) {
    final parsed = int.tryParse(_requiredValue(value, column));
    if (parsed == null) {
      throw FormatException('Invalid integer in $column: $value');
    }
    return parsed;
  }

  static double _requiredDouble(String? value, String column) {
    final parsed = double.tryParse(_requiredValue(value, column));
    if (parsed == null) {
      throw FormatException('Invalid decimal in $column: $value');
    }
    return parsed;
  }

  static DateTime? _parseDateTime(String? value) {
    if (value == null) {
      return null;
    }
    final parsed = DateTime.tryParse(value);
    if (parsed == null) {
      throw FormatException('Invalid datetime in orders.estimated_at: $value');
    }
    return parsed;
  }
}

class _OrderBuilder {
  _OrderBuilder({
    required this.id,
    required this.status,
    required this.restaurantName,
    required this.total,
    required this.estimatedAt,
  });

  final int id;
  final String status;
  final String restaurantName;
  final double total;
  final DateTime? estimatedAt;
  final List<OrderLine> items = [];

  CustomerOrder build() => CustomerOrder(
    id: id,
    status: status,
    restaurantName: restaurantName,
    total: total,
    estimatedAt: estimatedAt,
    items: List.unmodifiable(items),
  );
}
