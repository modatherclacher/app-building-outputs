import 'package:flutter/material.dart';

@immutable
class Account {
  const Account({
    required this.id,
    required this.name,
    required this.iban,
    required this.balance,
    required this.color,
    required this.icon,
  });

  final String id;
  final String name;
  final String iban;
  final double balance;
  final Color color;
  final IconData icon;

  Account copyWith({double? balance}) => Account(
        id: id,
        name: name,
        iban: iban,
        balance: balance ?? this.balance,
        color: color,
        icon: icon,
      );
}

@immutable
class Transaction {
  const Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.accountId,
    required this.date,
  });

  final String id;
  final String title;
  final double amount;
  final String category;
  final String accountId;
  final DateTime date;
}

@immutable
class BankCard {
  const BankCard({
    required this.id,
    required this.label,
    required this.last4,
    required this.holder,
    required this.expiry,
    required this.frozen,
    required this.limit,
    required this.spent,
  });

  final String id;
  final String label;
  final String last4;
  final String holder;
  final String expiry;
  final bool frozen;
  final double limit;
  final double spent;

  double get available => limit - spent;

  BankCard copyWith({bool? frozen, double? spent}) => BankCard(
        id: id,
        label: label,
        last4: last4,
        holder: holder,
        expiry: expiry,
        frozen: frozen ?? this.frozen,
        limit: limit,
        spent: spent ?? this.spent,
      );
}

@immutable
class Bill {
  const Bill({
    required this.id,
    required this.name,
    required this.category,
    required this.amount,
    required this.dueDate,
    required this.paid,
  });

  final String id;
  final String name;
  final String category;
  final double amount;
  final DateTime dueDate;
  final bool paid;

  Bill copyWith({bool? paid}) => Bill(
        id: id,
        name: name,
        category: category,
        amount: amount,
        dueDate: dueDate,
        paid: paid ?? this.paid,
      );
}

@immutable
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.read,
  });

  final String id;
  final String title;
  final String body;
  final DateTime time;
  final bool read;

  AppNotification copyWith({bool? read}) => AppNotification(
        id: id,
        title: title,
        body: body,
        time: time,
        read: read ?? this.read,
      );
}
