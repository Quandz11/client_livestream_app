// Payment Request Models
class TopupRequest {
  final double amount;
  final String? description;
  final String? returnUrl;
  final String? cancelUrl;

  TopupRequest({
    required this.amount,
    this.description,
    this.returnUrl,
    this.cancelUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'description': description,
      'returnUrl': returnUrl,
      'cancelUrl': cancelUrl,
    };
  }
}

class WithdrawRequest {
  final double amount;
  final String bankAccount;
  final String bankName;
  final String accountHolder;
  final String? bankCode;
  final String? description;

  WithdrawRequest({
    required this.amount,
    required this.bankAccount,
    required this.bankName,
    required this.accountHolder,
    this.bankCode,
    this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'bankAccount': bankAccount,
      'bankName': bankName,
      'accountHolder': accountHolder,
      'bankCode': bankCode,
      'description': description,
    };
  }
}

class VerifyTransactionRequest {
  final String transactionId;
  final String otpCode;

  VerifyTransactionRequest({
    required this.transactionId,
    required this.otpCode,
  });

  Map<String, dynamic> toJson() {
    return {
      'transactionId': transactionId,
      'otpCode': otpCode,
    };
  }
}

class TransactionFilterRequest {
  final String? type;
  final String? status;
  final String? startDate;
  final String? endDate;
  final String? paymentMethod;

  TransactionFilterRequest({
    this.type,
    this.status,
    this.startDate,
    this.endDate,
    this.paymentMethod,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    if (type != null) data['type'] = type;
    if (status != null) data['status'] = status;
    if (startDate != null) data['startDate'] = startDate;
    if (endDate != null) data['endDate'] = endDate;
    if (paymentMethod != null) data['paymentMethod'] = paymentMethod;
    return data;
  }
}

// Payment Response Models
class BalanceResponse {
  final double currentBalance;
  final double totalIncome;
  final double totalExpense;
  final double pendingAmount;
  final int totalTransactions;
  final String currency;

  BalanceResponse({
    required this.currentBalance,
    required this.totalIncome,
    required this.totalExpense,
    required this.pendingAmount,
    required this.totalTransactions,
    this.currency = 'VND',
  });

  factory BalanceResponse.fromJson(Map<String, dynamic> json) {
    return BalanceResponse(
      currentBalance: (json['currentBalance'] ?? 0).toDouble(),
      totalIncome: (json['totalIncome'] ?? 0).toDouble(),
      totalExpense: (json['totalExpense'] ?? 0).toDouble(),
      pendingAmount: (json['pendingAmount'] ?? 0).toDouble(),
      totalTransactions: (json['totalTransactions'] ?? 0).toInt(),
      currency: json['currency'] ?? 'VND',
    );
  }
}

class PaymentUrlResponse {
  final String paymentUrl;
  final String transactionId;
  final String message;

  PaymentUrlResponse({
    required this.paymentUrl,
    required this.transactionId,
    required this.message,
  });

  factory PaymentUrlResponse.fromJson(Map<String, dynamic> json) {
    return PaymentUrlResponse(
      paymentUrl: json['paymentUrl'] ?? '',
      transactionId: json['transactionId'] ?? '',
      message: json['message'] ?? '',
    );
  }
}

class TransactionResponse {
  final int id;
  final String transactionId;
  final String type;
  final String typeDisplayName;
  final double amount;
  final String status;
  final String statusDisplayName;
  final String paymentMethod;
  final String? vnpayTransactionId;
  final Map<String, dynamic>? metadata;
  final String? description;
  final String? referenceId;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isCredit;
  final bool isDebit;

  TransactionResponse({
    required this.id,
    required this.transactionId,
    required this.type,
    required this.typeDisplayName,
    required this.amount,
    required this.status,
    required this.statusDisplayName,
    required this.paymentMethod,
    this.vnpayTransactionId,
    this.metadata,
    this.description,
    this.referenceId,
    required this.createdAt,
    this.updatedAt,
    required this.isCredit,
    required this.isDebit,
  });

  factory TransactionResponse.fromJson(Map<String, dynamic> json) {
    return TransactionResponse(
      id: json['id'] ?? 0,
      transactionId: json['transactionId'] ?? '',
      type: json['type'] ?? '',
      typeDisplayName: json['typeDisplayName'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      status: json['status'] ?? '',
      statusDisplayName: json['statusDisplayName'] ?? '',
      paymentMethod: json['paymentMethod'] ?? '',
      vnpayTransactionId: json['vnpayTransactionId'],
      metadata: json['metadata'] != null ? Map<String, dynamic>.from(json['metadata']) : null,
      description: json['description'],
      referenceId: json['referenceId'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      isCredit: json['isCredit'] ?? false,
      isDebit: json['isDebit'] ?? false,
    );
  }
}

class PaymentMethodResponse {
  final List<PaymentMethod> methods;

  PaymentMethodResponse({required this.methods});

  factory PaymentMethodResponse.fromJson(Map<String, dynamic> json) {
    return PaymentMethodResponse(
      methods: (json['methods'] as List<dynamic>?)
          ?.map((item) => PaymentMethod.fromJson(item))
          .toList() ?? [],
    );
  }
}

class PaymentMethod {
  final String code;
  final String name;
  final String type;
  final bool isEnabled;
  final double? minAmount;
  final double? maxAmount;
  final double? fee;

  PaymentMethod({
    required this.code,
    required this.name,
    required this.type,
    required this.isEnabled,
    this.minAmount,
    this.maxAmount,
    this.fee,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      isEnabled: json['isEnabled'] ?? false,
      minAmount: json['minAmount']?.toDouble(),
      maxAmount: json['maxAmount']?.toDouble(),
      fee: json['fee']?.toDouble(),
    );
  }
}

class PaymentStatisticsResponse {
  final double totalIncome;
  final double totalExpense;
  final double netIncome;
  final int totalTransactions;
  final int totalTopups;
  final int totalWithdrawals;
  final double averageTransactionAmount;
  final List<DailyStatistic> dailyStatistics;
  final List<MonthlyStatistic> monthlyStatistics;
  final Map<String, double> incomeByType;
  final Map<String, double> expenseByType;

  PaymentStatisticsResponse({
    required this.totalIncome,
    required this.totalExpense,
    required this.netIncome,
    required this.totalTransactions,
    required this.totalTopups,
    required this.totalWithdrawals,
    required this.averageTransactionAmount,
    required this.dailyStatistics,
    required this.monthlyStatistics,
    required this.incomeByType,
    required this.expenseByType,
  });

  factory PaymentStatisticsResponse.fromJson(Map<String, dynamic> json) {
    return PaymentStatisticsResponse(
      totalIncome: (json['totalIncome'] ?? 0).toDouble(),
      totalExpense: (json['totalExpense'] ?? 0).toDouble(),
      netIncome: (json['netIncome'] ?? 0).toDouble(),
      totalTransactions: json['totalTransactions'] ?? 0,
      totalTopups: json['totalTopups'] ?? 0,
      totalWithdrawals: json['totalWithdrawals'] ?? 0,
      averageTransactionAmount: (json['averageTransactionAmount'] ?? 0).toDouble(),
      dailyStatistics: (json['dailyStatistics'] as List<dynamic>?)
          ?.map((item) => DailyStatistic.fromJson(item))
          .toList() ?? [],
      monthlyStatistics: (json['monthlyStatistics'] as List<dynamic>?)
          ?.map((item) => MonthlyStatistic.fromJson(item))
          .toList() ?? [],
      incomeByType: Map<String, double>.from(json['incomeByType'] ?? {}),
      expenseByType: Map<String, double>.from(json['expenseByType'] ?? {}),
    );
  }
}

class DailyStatistic {
  final DateTime date;
  final double income;
  final double expense;
  final int transactionCount;

  DailyStatistic({
    required this.date,
    required this.income,
    required this.expense,
    required this.transactionCount,
  });

  factory DailyStatistic.fromJson(Map<String, dynamic> json) {
    return DailyStatistic(
      date: DateTime.parse(json['date']),
      income: (json['income'] ?? 0).toDouble(),
      expense: (json['expense'] ?? 0).toDouble(),
      transactionCount: json['transactionCount'] ?? 0,
    );
  }
}

class MonthlyStatistic {
  final int year;
  final int month;
  final double income;
  final double expense;
  final int transactionCount;

  MonthlyStatistic({
    required this.year,
    required this.month,
    required this.income,
    required this.expense,
    required this.transactionCount,
  });

  factory MonthlyStatistic.fromJson(Map<String, dynamic> json) {
    return MonthlyStatistic(
      year: json['year'] ?? 0,
      month: json['month'] ?? 0,
      income: (json['income'] ?? 0).toDouble(),
      expense: (json['expense'] ?? 0).toDouble(),
      transactionCount: json['transactionCount'] ?? 0,
    );
  }
}

// Transaction Types and Status Enums
enum TransactionType {
  topup,
  withdrawal,
  gift,
  commission,
}

enum TransactionStatus {
  pending,
  completed,
  failed,
  cancelled,
}

extension TransactionTypeExtension on TransactionType {
  String get value {
    switch (this) {
      case TransactionType.topup:
        return 'TOPUP';
      case TransactionType.withdrawal:
        return 'WITHDRAWAL';
      case TransactionType.gift:
        return 'GIFT';
      case TransactionType.commission:
        return 'COMMISSION';
    }
  }

  String get displayName {
    switch (this) {
      case TransactionType.topup:
        return 'Nạp tiền';
      case TransactionType.withdrawal:
        return 'Rút tiền';
      case TransactionType.gift:
        return 'Tặng gift';
      case TransactionType.commission:
        return 'Hoa hồng';
    }
  }
}

extension TransactionStatusExtension on TransactionStatus {
  String get value {
    switch (this) {
      case TransactionStatus.pending:
        return 'PENDING';
      case TransactionStatus.completed:
        return 'COMPLETED';
      case TransactionStatus.failed:
        return 'FAILED';
      case TransactionStatus.cancelled:
        return 'CANCELLED';
    }
  }

  String get displayName {
    switch (this) {
      case TransactionStatus.pending:
        return 'Đang xử lý';
      case TransactionStatus.completed:
        return 'Hoàn thành';
      case TransactionStatus.failed:
        return 'Thất bại';
      case TransactionStatus.cancelled:
        return 'Đã hủy';
    }
  }
}
