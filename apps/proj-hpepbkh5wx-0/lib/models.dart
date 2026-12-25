import 'dart:math' as math;

import 'package:flutter/material.dart';

enum ProductCategory {
  gameTopUp,
  giftCards,
  subscriptions;

  String get label {
    switch (this) {
      case ProductCategory.gameTopUp:
        return 'شحن ألعاب';
      case ProductCategory.giftCards:
        return 'بطاقات رقمية';
      case ProductCategory.subscriptions:
        return 'تطبيقات واشتراكات';
    }
  }

  IconData get icon {
    switch (this) {
      case ProductCategory.gameTopUp:
        return Icons.sports_esports_outlined;
      case ProductCategory.giftCards:
        return Icons.card_giftcard_outlined;
      case ProductCategory.subscriptions:
        return Icons.subscriptions_outlined;
    }
  }
}

class ProductOption {
  const ProductOption({
    required this.id,
    required this.label,
    required this.price,
  });

  final String id;
  final String label;
  final double price;

  ProductOption copyWith({double? price}) {
    return ProductOption(
      id: id,
      label: label,
      price: price ?? this.price,
    );
  }
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.tagline,
    required this.description,
    required this.emoji,
    required this.color,
    required this.inputLabel,
    required this.inputHint,
    required this.inputHelper,
    required this.options,
    this.isActive = true,
    this.isFeatured = false,
    this.deliveryMinutes = 5,
    this.sold = 0,
  });

  final String id;
  final String name;
  final ProductCategory category;
  final String tagline;
  final String description;
  final String emoji;
  final Color color;
  final String inputLabel;
  final String inputHint;
  final String inputHelper;
  final List<ProductOption> options;
  final bool isActive;
  final bool isFeatured;
  final int deliveryMinutes;
  final int sold;

  double get minPrice =>
      options.map((option) => option.price).reduce(math.min);

  double get maxPrice =>
      options.map((option) => option.price).reduce(math.max);

  bool get needsPlayerId => category == ProductCategory.gameTopUp;

  Product copyWith({
    List<ProductOption>? options,
    bool? isActive,
    int? sold,
  }) {
    return Product(
      id: id,
      name: name,
      category: category,
      tagline: tagline,
      description: description,
      emoji: emoji,
      color: color,
      inputLabel: inputLabel,
      inputHint: inputHint,
      inputHelper: inputHelper,
      options: options ?? this.options,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured,
      deliveryMinutes: deliveryMinutes,
      sold: sold ?? this.sold,
    );
  }
}

class CartItem {
  const CartItem({
    required this.product,
    required this.option,
    required this.quantity,
    required this.customerInput,
  });

  final Product product;
  final ProductOption option;
  final int quantity;
  final String customerInput;

  String get key => '${product.id}:${option.id}:$customerInput';

  double get total => option.price * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      product: product,
      option: option,
      quantity: quantity ?? this.quantity,
      customerInput: customerInput,
    );
  }
}

enum OrderStatus {
  pending,
  processing,
  completed,
  cancelled;

  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'قيد المراجعة';
      case OrderStatus.processing:
        return 'قيد التنفيذ';
      case OrderStatus.completed:
        return 'مكتمل';
      case OrderStatus.cancelled:
        return 'ملغي';
    }
  }

  IconData get icon {
    switch (this) {
      case OrderStatus.pending:
        return Icons.hourglass_top_rounded;
      case OrderStatus.processing:
        return Icons.autorenew_rounded;
      case OrderStatus.completed:
        return Icons.check_circle_rounded;
      case OrderStatus.cancelled:
        return Icons.cancel_rounded;
    }
  }
}

class OrderEvent {
  const OrderEvent({
    required this.status,
    required this.at,
    required this.note,
  });

  final OrderStatus status;
  final DateTime at;
  final String note;
}

class Order {
  const Order({
    required this.id,
    required this.items,
    required this.customerName,
    required this.contact,
    required this.paymentMethod,
    required this.total,
    required this.createdAt,
    required this.status,
    required this.events,
    this.note = '',
  });

  final String id;
  final List<CartItem> items;
  final String customerName;
  final String contact;
  final String paymentMethod;
  final double total;
  final DateTime createdAt;
  final OrderStatus status;
  final List<OrderEvent> events;
  final String note;

  int get units => items.fold(0, (sum, item) => sum + item.quantity);

  String get itemsSummary => items
      .map((item) => '${item.product.name} (${item.option.label}) ×${item.quantity}')
      .join('، ');

  Order copyWith({
    OrderStatus? status,
    List<OrderEvent>? events,
  }) {
    return Order(
      id: id,
      items: items,
      customerName: customerName,
      contact: contact,
      paymentMethod: paymentMethod,
      total: total,
      createdAt: createdAt,
      status: status ?? this.status,
      events: events ?? this.events,
      note: note,
    );
  }
}

enum BotKind { orders, admin }

enum BotDirection { incoming, outgoing, system }

class BotMessage {
  const BotMessage({
    required this.id,
    required this.bot,
    required this.direction,
    required this.text,
    required this.at,
  });

  final int id;
  final BotKind bot;
  final BotDirection direction;
  final String text;
  final DateTime at;
}
