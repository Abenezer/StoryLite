import 'package:drift/drift.dart';
import '../../../core/database/database.dart';

/// One customer's derived credit balance.
class CustomerBalance {
  final String customerId;
  final String customerName;
  final int balance;

  CustomerBalance({
    required this.customerId,
    required this.customerName,
    required this.balance,
  });
}

/// One chronological entry in a customer's credit statement.
class CustomerStatementEntry {
  /// One of `credit_sale`, `credit_sale_void`, `payment`, `refund`.
  final String kind;
  final String refNo;
  final DateTime date;

  /// The entry's effect on the balance (positive raises what the customer
  /// owes, negative lowers it).
  final int signedAmount;
  final int runningBalance;

  /// Id of the originating sale for `credit_sale` / `credit_sale_void`
  /// entries; null otherwise. Used to open the sale detail / line items.
  final String? saleId;

  /// Id of the cash ledger row for `payment` / `refund` entries; null
  /// otherwise. Used to open the cash-transaction detail.
  final String? cashTransactionId;

  CustomerStatementEntry({
    required this.kind,
    required this.refNo,
    required this.date,
    required this.signedAmount,
    required this.runningBalance,
    this.saleId,
    this.cashTransactionId,
  });
}

/// Derives a customer's credit balance and statement (ADR-0011). The balance
/// is never stored — it is computed from:
///
///     Σ active credit sales − Σ customer payments + Σ manual refunds
///
/// Voided credit sales drop out automatically (they contribute +total then
/// −total and net to zero); a sale-void refund reversal never counts because
/// the origin sale was cash and no credit was ever extended.
class CustomerBalanceService {
  final AppDatabase _db;

  CustomerBalanceService(this._db);

  Future<int> getBalance(String customerId) async {
    final activeSales =
        await (_db.selectOnly(_db.sale)
              ..addColumns([_db.sale.totalAmount.sum()])
              ..where(
                _db.sale.customerId.equals(customerId) &
                    _db.sale.paymentMethod.equals('credit') &
                    _db.sale.saleStatus.equals('active'),
              ))
            .getSingle();
    final payments = await _sumCash(
      customerId: customerId,
      direction: 'in',
      type: 'customer_payment',
    );
    final refunds = await _sumCash(
      customerId: customerId,
      direction: 'out',
      type: 'refund',
      manualOnly: true,
    );
    return (activeSales.read(_db.sale.totalAmount.sum()) ?? 0) -
        payments +
        refunds;
  }

  /// Every customer with their derived balance, including customers at zero.
  Future<List<CustomerBalance>> getBalances() async {
    final customers = await _db.select(_db.customer).get();
    final balances = <String, int>{};
    for (final customer in customers) {
      balances[customer.id] = 0;
    }

    final creditSum = _db.sale.totalAmount.sum();
    final sales =
        await (_db.selectOnly(_db.sale)
              ..addColumns([_db.sale.customerId, creditSum])
              ..where(
                _db.sale.paymentMethod.equals('credit') &
                    _db.sale.saleStatus.equals('active'),
              )
              ..groupBy([_db.sale.customerId]))
            .get();
    for (final row in sales) {
      final id = row.read(_db.sale.customerId)!;
      balances[id] = (balances[id] ?? 0) + (row.read(creditSum) ?? 0);
    }

    final paymentSum = _db.cashTransaction.amount.sum();
    final payments =
        await (_db.selectOnly(_db.cashTransaction)
              ..addColumns([_db.cashTransaction.customerId, paymentSum])
              ..where(
                _db.cashTransaction.direction.equals('in') &
                    _db.cashTransaction.type.equals('customer_payment') &
                    _db.cashTransaction.customerId.isNotNull(),
              )
              ..groupBy([_db.cashTransaction.customerId]))
            .get();
    for (final row in payments) {
      final id = row.read(_db.cashTransaction.customerId)!;
      balances[id] = (balances[id] ?? 0) - (row.read(paymentSum) ?? 0);
    }

    final refundSum = _db.cashTransaction.amount.sum();
    final refunds =
        await (_db.selectOnly(_db.cashTransaction)
              ..addColumns([_db.cashTransaction.customerId, refundSum])
              ..where(
                _db.cashTransaction.direction.equals('out') &
                    _db.cashTransaction.type.equals('refund') &
                    _db.cashTransaction.saleId.isNull() &
                    _db.cashTransaction.customerId.isNotNull(),
              )
              ..groupBy([_db.cashTransaction.customerId]))
            .get();
    for (final row in refunds) {
      final id = row.read(_db.cashTransaction.customerId)!;
      balances[id] = (balances[id] ?? 0) + (row.read(refundSum) ?? 0);
    }

    return [
      for (final customer in customers)
        CustomerBalance(
          customerId: customer.id,
          customerName: customer.name,
          balance: balances[customer.id] ?? 0,
        ),
    ];
  }

  /// Chronological credit statement with a running outstanding balance.
  Future<List<CustomerStatementEntry>> getStatement(String customerId) async {
    final creditSales =
        await (_db.select(_db.sale)..where(
              (s) =>
                  s.customerId.equals(customerId) &
                  s.paymentMethod.equals('credit'),
            ))
            .get();

    final cashRows =
        await (_db.select(_db.cashTransaction)..where(
              (t) =>
                  t.customerId.equals(customerId) &
                  ((t.type.equals('customer_payment')) |
                      (t.type.equals('refund') & t.saleId.isNull())),
            ))
            .get();

    final entries = <_StatementRaw>[
      for (final sale in creditSales)
        if (sale.saleStatus == 'active')
          _StatementRaw(
            kind: 'credit_sale',
            refNo: sale.refNo,
            date: sale.createdAt,
            amount: sale.totalAmount,
            saleId: sale.id,
          )
        else ...[
          // A voided credit sale keeps both halves of its lifecycle so the
          // running balance still lands on the derived balance.
          _StatementRaw(
            kind: 'credit_sale',
            refNo: sale.refNo,
            date: sale.createdAt,
            amount: sale.totalAmount,
            saleId: sale.id,
          ),
          _StatementRaw(
            kind: 'credit_sale_void',
            refNo: sale.refNo,
            date: sale.voidedAt ?? sale.createdAt,
            amount: -sale.totalAmount,
            saleId: sale.id,
          ),
        ],
      for (final row in cashRows)
        if (row.type == 'customer_payment')
          _StatementRaw(
            kind: 'payment',
            refNo: row.refNo,
            date: row.createdAt,
            amount: -row.amount,
            cashTransactionId: row.id,
          )
        else
          _StatementRaw(
            kind: 'refund',
            refNo: row.refNo,
            date: row.createdAt,
            amount: row.amount,
            cashTransactionId: row.id,
          ),
    ];

    int kindRank(String kind) => switch (kind) {
      'credit_sale' => 0,
      'payment' || 'refund' => 1,
      _ => 2, // credit_sale_void sorts after its sale at the same date
    };
    entries.sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      if (byDate != 0) return byDate;
      final byKind = kindRank(a.kind).compareTo(kindRank(b.kind));
      if (byKind != 0) return byKind;
      return a.refNo.compareTo(b.refNo);
    });

    var running = 0;
    return [
      for (final e in entries)
        () {
          running += e.amount;
          return CustomerStatementEntry(
            kind: e.kind,
            refNo: e.refNo,
            date: e.date,
            signedAmount: e.amount,
            runningBalance: running,
            saleId: e.saleId,
            cashTransactionId: e.cashTransactionId,
          );
        }(),
    ];
  }

  Future<int> _sumCash({
    required String customerId,
    required String direction,
    required String type,
    bool manualOnly = false,
  }) async {
    final amountExpr = _db.cashTransaction.amount.sum();
    var query = _db.selectOnly(_db.cashTransaction)
      ..addColumns([amountExpr])
      ..where(
        _db.cashTransaction.customerId.equals(customerId) &
            _db.cashTransaction.direction.equals(direction) &
            _db.cashTransaction.type.equals(type),
      );
    if (manualOnly) {
      query = query..where(_db.cashTransaction.saleId.isNull());
    }
    final row = await query.getSingle();
    return row.read(amountExpr) ?? 0;
  }
}

class _StatementRaw {
  final String kind;
  final String refNo;
  final DateTime date;
  final int amount;
  final String? saleId;
  final String? cashTransactionId;

  _StatementRaw({
    required this.kind,
    required this.refNo,
    required this.date,
    required this.amount,
    this.saleId,
    this.cashTransactionId,
  });
}
