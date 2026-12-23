/// A completed demo order stores a snapshot, independent of future product edits.
class OrderLine {
  const OrderLine(this.productId, this.name, this.unitPrice, this.quantity);
  final int productId, unitPrice, quantity;
  final String name;
  int get total => unitPrice * quantity;
  Map<String, dynamic> toJson() => {
    'id': productId,
    'name': name,
    'price': unitPrice,
    'currency': 'TRY',
    'quantity': quantity,
  };
  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
    json['id'] as int,
    json['name'] as String,
    json['price'] as int,
    json['quantity'] as int,
  );
}

class DemoOrder {
  DemoOrder(this.id, this.createdAt, List<OrderLine> lines)
    : lines = List.unmodifiable(lines);
  final int id;
  final DateTime createdAt;
  final List<OrderLine> lines;
  int get count => lines.fold(0, (sum, line) => sum + line.quantity);
  int get total => lines.fold(0, (sum, line) => sum + line.total);
  Map<String, dynamic> toJson() => {
    'id': id,
    'date': createdAt.toIso8601String(),
    'lines': lines.map((line) => line.toJson()).toList(),
  };
  factory DemoOrder.fromJson(Map<String, dynamic> json) => DemoOrder(
    json['id'] as int,
    DateTime.parse(json['date'] as String),
    (json['lines'] as List)
        .map(
          (line) => OrderLine.fromJson(Map<String, dynamic>.from(line as Map)),
        )
        .toList(),
  );
}
