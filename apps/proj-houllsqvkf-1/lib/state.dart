import 'dart:math';

import 'package:flutter/material.dart';

import 'models.dart';
import 'utils.dart';

class BankScope extends InheritedNotifier<BankState> {
  const BankScope({super.key, required BankState state, required super.child})
      : super(notifier: state);

  static BankState of(BuildContext context) {
    final BankScope? scope =
        context.dependOnInheritedWidgetOfExactType<BankScope>();
    assert(scope != null, 'BankScope not found in widget tree');
    return scope!.notifier!;
  }
}

class BankState extends ChangeNotifier {
  BankState() {
    _seed();
  }

  final List<Account> accounts = [];
  final List<Transaction> transactions = [];
  final List<BankCard> cards = [];
  final List<Bill> bills = [];
  final List<AppNotification> notifications = [];

  bool notificationsEnabled = true;
  bool biometricsEnabled = false;
  bool hideBalances = false;

  final Random _random = Random();

  double get totalBalance =>
      accounts.fold<double>(0, (sum, account) => sum + account.balance);

  int get unreadCount => notifications.where((n) => !n.read).length;

  String? transfer({
    required String fromId,
    required String toId,
    required double amount,
  }) {
    if (fromId == toId) return 'لا يمكن التحويل إلى نفس الحساب';
    if (amount <= 0) return 'المبلغ يجب أن يكون أكبر من صفر';
    final fromIndex = accounts.indexWhere((a) => a.id == fromId);
    final toIndex = accounts.indexWhere((a) => a.id == toId);
    if (fromIndex == -1 || toIndex == -1) return 'الحساب غير موجود';
    final from = accounts[fromIndex];
    final to = accounts[toIndex];
    if (from.balance < amount) return 'الرصيد غير كافٍ في ${from.name}';

    accounts[fromIndex] = from.copyWith(balance: from.balance - amount);
    accounts[toIndex] = to.copyWith(balance: to.balance + amount);

    final now = DateTime.now();
    transactions.insert(
      0,
      Transaction(
        id: 't${now.millisecondsSinceEpoch}o',
        title: 'تحويل إلى ${to.name}',
        amount: -amount,
        category: 'تحويلات',
        accountId: fromId,
        date: now,
      ),
    );
    transactions.insert(
      0,
      Transaction(
        id: 't${now.millisecondsSinceEpoch}i',
        title: 'تحويل من ${from.name}',
        amount: amount,
        category: 'تحويلات',
        accountId: toId,
        date: now,
      ),
    );
    notifications.insert(
      0,
      AppNotification(
        id: 'n${now.millisecondsSinceEpoch}t',
        title: 'تم التحويل بنجاح',
        body: 'حوّلت ${money(amount)} إلى ${to.name}.',
        time: now,
        read: false,
      ),
    );
    notifyListeners();
    return null;
  }

  String? payBill({required String billId, required String accountId}) {
    final billIndex = bills.indexWhere((b) => b.id == billId);
    if (billIndex == -1) return 'الفاتورة غير موجودة';
    final bill = bills[billIndex];
    if (bill.paid) return 'الفاتورة مسددة مسبقاً';
    final accountIndex = accounts.indexWhere((a) => a.id == accountId);
    if (accountIndex == -1) return 'الحساب غير موجود';
    final account = accounts[accountIndex];
    if (account.balance < bill.amount) return 'الرصيد غير كافٍ في ${account.name}';

    accounts[accountIndex] =
        account.copyWith(balance: account.balance - bill.amount);
    bills[billIndex] = bill.copyWith(paid: true);

    final now = DateTime.now();
    transactions.insert(
      0,
      Transaction(
        id: 't${now.millisecondsSinceEpoch}p',
        title: 'سداد ${bill.name}',
        amount: -bill.amount,
        category: 'فواتير',
        accountId: accountId,
        date: now,
      ),
    );
    notifications.insert(
      0,
      AppNotification(
        id: 'n${now.millisecondsSinceEpoch}p',
        title: 'تم سداد الفاتورة',
        body: 'تم سداد ${bill.name} بمبلغ ${money(bill.amount)}.',
        time: now,
        read: false,
      ),
    );
    notifyListeners();
    return null;
  }

  void toggleCardFrozen(String id) {
    final index = cards.indexWhere((c) => c.id == id);
    if (index == -1) return;
    final card = cards[index];
    cards[index] = card.copyWith(frozen: !card.frozen);
    notifyListeners();
  }

  void addCard({required String label, required double limit}) {
    final now = DateTime.now();
    cards.add(
      BankCard(
        id: 'c${now.millisecondsSinceEpoch}',
        label: label,
        last4: (1000 + _random.nextInt(9000)).toString(),
        holder: 'محمد العتيبي',
        expiry: '12/30',
        frozen: false,
        limit: limit,
        spent: 0,
      ),
    );
    notifyListeners();
  }

  void removeCard(String id) {
    cards.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (var i = 0; i < notifications.length; i++) {
      final notification = notifications[i];
      if (!notification.read) {
        notifications[i] = notification.copyWith(read: true);
      }
    }
    notifyListeners();
  }

  void setNotificationsEnabled(bool value) {
    notificationsEnabled = value;
    notifyListeners();
  }

  void setBiometricsEnabled(bool value) {
    biometricsEnabled = value;
    notifyListeners();
  }

  void setHideBalances(bool value) {
    hideBalances = value;
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();
    DateTime daysAgo(int days) => now.subtract(Duration(days: days));

    accounts.addAll(const [
      Account(
        id: 'a1',
        name: 'الحساب الجاري',
        iban: 'SA03 8000 0000 6080 1016 7519',
        balance: 12480.75,
        color: Color(0xFF00695C),
        icon: Icons.account_balance,
      ),
      Account(
        id: 'a2',
        name: 'حساب التوفير',
        iban: 'SA03 8000 0000 6080 2200 3310',
        balance: 45300.00,
        color: Color(0xFF3949AB),
        icon: Icons.savings,
      ),
      Account(
        id: 'a3',
        name: 'المحفظة',
        iban: 'SA03 8000 0000 6080 3344 9902',
        balance: 1250.50,
        color: Color(0xFFB45309),
        icon: Icons.account_balance_wallet,
      ),
    ]);

    transactions.addAll([
      Transaction(
        id: 't1',
        title: 'إيداع الراتب الشهري',
        amount: 14500,
        category: 'رواتب',
        accountId: 'a1',
        date: daysAgo(2).add(const Duration(hours: 9)),
      ),
      Transaction(
        id: 't2',
        title: 'تحويل وارد من أحمد',
        amount: 2500,
        category: 'تحويلات',
        accountId: 'a1',
        date: daysAgo(3).add(const Duration(hours: 14)),
      ),
      Transaction(
        id: 't3',
        title: 'متجر الإلكترونيات',
        amount: -1250,
        category: 'مشتريات',
        accountId: 'a1',
        date: daysAgo(4).add(const Duration(hours: 20)),
      ),
      Transaction(
        id: 't4',
        title: 'سحب نقدي من الصراف',
        amount: -500,
        category: 'سحب نقدي',
        accountId: 'a1',
        date: daysAgo(5).add(const Duration(hours: 11)),
      ),
      Transaction(
        id: 't5',
        title: 'مطعم الذواقة',
        amount: -184.50,
        category: 'مطاعم',
        accountId: 'a3',
        date: daysAgo(6).add(const Duration(hours: 21)),
      ),
      Transaction(
        id: 't6',
        title: 'تحويل صادر إلى سارة',
        amount: -900,
        category: 'تحويلات',
        accountId: 'a1',
        date: daysAgo(8).add(const Duration(hours: 13)),
      ),
      Transaction(
        id: 't7',
        title: 'محطة الوقود',
        amount: -150,
        category: 'مواصلات',
        accountId: 'a3',
        date: daysAgo(9).add(const Duration(hours: 8)),
      ),
      Transaction(
        id: 't8',
        title: 'سوق الخضار',
        amount: -96.30,
        category: 'مشتريات',
        accountId: 'a3',
        date: daysAgo(11).add(const Duration(hours: 17)),
      ),
      Transaction(
        id: 't9',
        title: 'استرداد مبلغ من متجر',
        amount: 89.99,
        category: 'مشتريات',
        accountId: 'a1',
        date: daysAgo(13).add(const Duration(hours: 15)),
      ),
      Transaction(
        id: 't10',
        title: 'تحويل إلى حساب التوفير',
        amount: -3000,
        category: 'تحويلات',
        accountId: 'a1',
        date: daysAgo(15).add(const Duration(hours: 10)),
      ),
      Transaction(
        id: 't11',
        title: 'أرباح استثمار',
        amount: 640,
        category: 'رواتب',
        accountId: 'a2',
        date: daysAgo(18).add(const Duration(hours: 12)),
      ),
      Transaction(
        id: 't12',
        title: 'مقهى الصباح',
        amount: -24,
        category: 'مطاعم',
        accountId: 'a3',
        date: daysAgo(1).add(const Duration(hours: 7, minutes: 40)),
      ),
      Transaction(
        id: 't13',
        title: 'اشتراك القهوة المختصة',
        amount: -110,
        category: 'مشتريات',
        accountId: 'a2',
        date: daysAgo(20).add(const Duration(hours: 16)),
      ),
      Transaction(
        id: 't14',
        title: 'تحويل وارد من العمل الحر',
        amount: 3200,
        category: 'تحويلات',
        accountId: 'a2',
        date: daysAgo(22).add(const Duration(hours: 18)),
      ),
    ]);
    transactions.sort((a, b) => b.date.compareTo(a.date));

    cards.addAll(const [
      BankCard(
        id: 'c1',
        label: 'فيزا بلاتينيوم',
        last4: '4218',
        holder: 'محمد العتيبي',
        expiry: '09/28',
        frozen: false,
        limit: 20000,
        spent: 6450.25,
      ),
      BankCard(
        id: 'c2',
        label: 'ماستركارد توقيع',
        last4: '8845',
        holder: 'محمد العتيبي',
        expiry: '03/27',
        frozen: false,
        limit: 8000,
        spent: 1240,
      ),
      BankCard(
        id: 'c3',
        label: 'مدى افتراضية',
        last4: '1097',
        holder: 'محمد العتيبي',
        expiry: '12/26',
        frozen: true,
        limit: 2500,
        spent: 310,
      ),
    ]);

    bills.addAll([
      Bill(
        id: 'b1',
        name: 'فاتورة الكهرباء',
        category: 'كهرباء',
        amount: 342.80,
        dueDate: daysAgo(-3),
        paid: false,
      ),
      Bill(
        id: 'b2',
        name: 'فاتورة الماء',
        category: 'ماء',
        amount: 118.40,
        dueDate: daysAgo(-8),
        paid: false,
      ),
      Bill(
        id: 'b3',
        name: 'الإنترنت المنزلي',
        category: 'إنترنت',
        amount: 299,
        dueDate: daysAgo(-12),
        paid: false,
      ),
      Bill(
        id: 'b4',
        name: 'فاتورة الجوال',
        category: 'جوال',
        amount: 95,
        dueDate: daysAgo(-20),
        paid: false,
      ),
      Bill(
        id: 'b5',
        name: 'البلدية والإسكان',
        category: 'بلدية',
        amount: 260,
        dueDate: daysAgo(2),
        paid: true,
      ),
    ]);

    notifications.addAll([
      AppNotification(
        id: 'n1',
        title: 'تم إيداع الراتب',
        body: 'تم إيداع راتب الشهر في الحساب الجاري بمبلغ 14500.00 ر.س.',
        time: daysAgo(2),
        read: false,
      ),
      AppNotification(
        id: 'n2',
        title: 'بطاقة مجمدة',
        body: 'قمت بتجميد البطاقة مدى افتراضية مؤقتاً.',
        time: daysAgo(4),
        read: false,
      ),
      AppNotification(
        id: 'n3',
        title: 'فاتورة مستحقة',
        body: 'فاتورة الكهرباء مستحقة السداد خلال 3 أيام.',
        time: daysAgo(1),
        read: false,
      ),
      AppNotification(
        id: 'n4',
        title: 'تم إتمام عملية شراء',
        body: 'شراء عبر الإنترنت بمبلغ 1250.00 ر.س من متجر الإلكترونيات.',
        time: daysAgo(4),
        read: true,
      ),
      AppNotification(
        id: 'n5',
        title: 'عرض خاص',
        body: 'استمتع باسترداد نقدي بنسبة 5% على مشترياتك هذا الأسبوع.',
        time: daysAgo(6),
        read: true,
      ),
    ]);
  }
}
