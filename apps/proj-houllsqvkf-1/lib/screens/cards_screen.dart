import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';
import '../utils.dart';

class CardsScreen extends StatelessWidget {
  const CardsScreen({super.key});

  void _showAddCardDialog(BuildContext context, BankState state) {
    final labelController = TextEditingController(text: 'بطاقة جديدة');
    final limitController = TextEditingController(text: '5000');
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إضافة بطاقة افتراضية'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: labelController,
              decoration: const InputDecoration(
                labelText: 'اسم البطاقة',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: limitController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'الحد الأقصى (ر.س)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              final limit = double.tryParse(limitController.text.trim()) ?? 0;
              if (limit <= 0) return;
              state.addCard(label: labelController.text.trim(), limit: limit);
              Navigator.of(dialogContext).pop();
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = BankScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('البطاقات الافتراضية')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddCardDialog(context, state),
        icon: const Icon(Icons.add),
        label: const Text('بطاقة جديدة'),
      ),
      body: state.cards.isEmpty
          ? const Center(child: Text('لا توجد بطاقات بعد'))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: state.cards.length,
              itemBuilder: (context, index) => _CardItem(
                card: state.cards[index],
                colorIndex: index,
              ),
            ),
    );
  }
}

class _CardItem extends StatelessWidget {
  const _CardItem({required this.card, required this.colorIndex});

  final BankCard card;
  final int colorIndex;

  static const List<List<Color>> _gradients = [
    [Color(0xFF00695C), Color(0xFF014737)],
    [Color(0xFF3949AB), Color(0xFF1A237E)],
    [Color(0xFF6D4C41), Color(0xFF3E2723)],
    [Color(0xFF455A64), Color(0xFF263238)],
  ];

  void _confirmDelete(BuildContext context, BankState state) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف البطاقة'),
        content: Text('هل تريد حذف بطاقة ${card.label}؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              state.removeCard(card.id);
              Navigator.of(dialogContext).pop();
            },
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = BankScope.of(context);
    final colors = _gradients[colorIndex % _gradients.length];
    final usage = card.limit <= 0
        ? 0.0
        : (card.spent / card.limit).clamp(0.0, 1.0).toDouble();

    return Container(
      height: 230,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  card.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Icon(
                card.frozen ? Icons.ac_unit : Icons.credit_card,
                color: Colors.white,
              ),
              PopupMenuButton<String>(
                iconColor: Colors.white,
                onSelected: (value) {
                  if (value == 'delete') _confirmDelete(context, state);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Text('حذف البطاقة'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            '••••  ••••  ••••  ${card.last4}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                card.holder,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              Text(
                'تنتهي في ${card.expiry}',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: usage,
              backgroundColor: Colors.white24,
              color: Colors.white,
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'المستخدم ${money(card.spent)} من ${money(card.limit)}',
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
          const Spacer(),
          Row(
            children: [
              const Icon(Icons.ac_unit, size: 16, color: Colors.white70),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'تجميد البطاقة',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
              Switch(
                value: card.frozen,
                onChanged: (_) => state.toggleCardFrozen(card.id),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
