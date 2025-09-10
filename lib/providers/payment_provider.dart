import 'dart:developer';
import 'package:flutter/material.dart';
import '../models/payment_models.dart';
import '../models/pageable_response.dart';
import '../services/payment_service.dart';

class PaymentProvider with ChangeNotifier {
  late PaymentService _paymentService;
  bool _initialized = false;

  PaymentProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    log('PaymentProvider: Initializing...');
    _paymentService = await PaymentService.getInstance();
    _initialized = true;
    log('PaymentProvider: Initialization complete');
  }

  // State management
  bool _isLoading = false;
  String? _errorMessage;

  // Balance data
  BalanceResponse? _balance;

  // Transaction data
  List<TransactionResponse> _transactions = [];
  PageableResponse<TransactionResponse>? _transactionPage;
  bool _isLoadingTransactions = false;

  // Statistics data
  PaymentStatisticsResponse? _statistics;

  // Payment methods
  List<PaymentMethod> _paymentMethods = [];

  // Current transaction being processed
  TransactionResponse? _currentTransaction;

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  BalanceResponse? get balance => _balance;
  List<TransactionResponse> get transactions => _transactions;
  PageableResponse<TransactionResponse>? get transactionPage => _transactionPage;
  bool get isLoadingTransactions => _isLoadingTransactions;
  PaymentStatisticsResponse? get statistics => _statistics;
  List<PaymentMethod> get paymentMethods => _paymentMethods;
  TransactionResponse? get currentTransaction => _currentTransaction;

  bool get canLoadMoreTransactions => 
      _transactionPage != null && !_transactionPage!.last;
      
  PaymentService get paymentService => _paymentService;

  // Private methods for state management
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setLoadingTransactions(bool value) {
    _isLoadingTransactions = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  // Get wallet balance
  Future<bool> getBalance() async {
    log('PaymentProvider: Getting balance...');
    if (!_initialized) {
      log('PaymentProvider: Not initialized, initializing first...');
      await _initialize();
    }
    
    _setLoading(true);
    _clearError();

    try {
      log('PaymentProvider: Calling payment service getBalance...');
      final response = await _paymentService.getBalance();
      log('PaymentProvider: Balance response - success: ${response.success}, message: ${response.message}');

      if (response.success && response.data != null) {
        _balance = response.data;
                log('PaymentProvider: Balance updated: ${_balance?.currentBalance}');
        _setLoading(false);
        return true;
      } else {
        log('PaymentProvider: Balance request failed: ${response.message}');
        _setError(response.message);
        _setLoading(false);
        return false;
      }
    } catch (e, stackTrace) {
      log('PaymentProvider: Exception in getBalance: $e', stackTrace: stackTrace);
      _setError('Failed to get balance: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  // Create topup payment
  Future<PaymentUrlResponse?> createTopupPayment({
    required double amount,
    String? description,
    String? returnUrl,
    String? cancelUrl,
  }) async {
    log('PaymentProvider: Creating topup payment - amount: $amount, description: $description');
    if (!_initialized) {
      log('PaymentProvider: Not initialized, initializing first...');
      await _initialize();
    }
    
    _setLoading(true);
    _clearError();

    try {
      final request = TopupRequest(
        amount: amount,
        description: description,
        returnUrl: returnUrl,
        cancelUrl: cancelUrl,
      );
      
      log('PaymentProvider: Topup request created: ${request.toJson()}');

      final response = await _paymentService.createTopupPayment(request);
      log('PaymentProvider: Topup response - success: ${response.success}, message: ${response.message}');

      if (response.success && response.data != null) {
        _setLoading(false);
        log('PaymentProvider: Topup successful, refreshing balance...');
        // Refresh balance after successful topup
        getBalance();
        return response.data;
      } else {
        log('PaymentProvider: Topup failed: ${response.message}');
        _setError(response.message);
        _setLoading(false);
        return null;
      }
    } catch (e) {
      _setError('Failed to create topup payment: ${e.toString()}');
      _setLoading(false);
      return null;
    }
  }

  // Request withdrawal
  Future<TransactionResponse?> requestWithdrawal({
    required double amount,
    required String bankAccount,
    required String bankName,
    required String accountHolder,
    String? bankCode,
    String? description,
  }) async {
    if (!_initialized) {
      await _initialize();
    }
    
    _setLoading(true);
    _clearError();

    try {
      final request = WithdrawRequest(
        amount: amount,
        bankAccount: bankAccount,
        bankName: bankName,
        accountHolder: accountHolder,
        bankCode: bankCode,
        description: description,
      );

      final response = await _paymentService.requestWithdrawal(request);

      if (response.success && response.data != null) {
        _currentTransaction = response.data;
        _setLoading(false);
        // Refresh balance and transactions
        getBalance();
        getTransactionHistory(refresh: true);
        return response.data;
      } else {
        _setError(response.message);
        _setLoading(false);
        return null;
      }
    } catch (e) {
      _setError('Failed to request withdrawal: ${e.toString()}');
      _setLoading(false);
      return null;
    }
  }

  // Verify transaction with OTP
  Future<TransactionResponse?> verifyTransaction({
    required String transactionId,
    required String otpCode,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final request = VerifyTransactionRequest(
        transactionId: transactionId,
        otpCode: otpCode,
      );

      final response = await _paymentService.verifyTransaction(request);

      if (response.success && response.data != null) {
        _currentTransaction = response.data;
        _setLoading(false);
        // Refresh balance and transactions
        getBalance();
        getTransactionHistory(refresh: true);
        return response.data;
      } else {
        _setError(response.message);
        _setLoading(false);
        return null;
      }
    } catch (e) {
      _setError('Failed to verify transaction: ${e.toString()}');
      _setLoading(false);
      return null;
    }
  }

  // Get transaction history
  Future<bool> getTransactionHistory({
    int page = 0,
    int size = 20,
    String? type,
    String? status,
    DateTime? startDate,
    DateTime? endDate,
    bool refresh = false,
  }) async {
    log('PaymentProvider: Getting transaction history - page: $page, size: $size, type: $type, status: $status, refresh: $refresh');
    if (!_initialized) {
      log('PaymentProvider: Not initialized, initializing first...');
      await _initialize();
    }
    
    if (refresh) {
      log('PaymentProvider: Refreshing - clearing existing transactions');
      _transactions.clear();
      _transactionPage = null;
    }

    _setLoadingTransactions(true);
    _clearError();

    try {
      log('PaymentProvider: Calling payment service getTransactionHistory...');
      final response = await _paymentService.getTransactionHistory(
        page: page,
        size: size,
        type: type,
        status: status,
        startDate: startDate,
        endDate: endDate,
      );

      log('PaymentProvider: Transaction history response - success: ${response.success}, message: ${response.message}');
      log('PaymentProvider: Transaction history data: ${response.data}');

      if (response.success && response.data != null) {
        _transactionPage = response.data;
        log('PaymentProvider: Transaction page info - page: ${_transactionPage?.page}, size: ${_transactionPage?.size}, totalElements: ${_transactionPage?.totalElements}');
        
        if (page == 0) {
          _transactions = response.data!.content;
          log('PaymentProvider: Set initial transactions: ${_transactions.length} items');
        } else {
          _transactions.addAll(response.data!.content);
          log('PaymentProvider: Added more transactions: ${response.data!.content.length} items, total: ${_transactions.length}');
        }
        
        _setLoadingTransactions(false);
        log('PaymentProvider: Transaction history loaded successfully');
        return true;
      } else {
        log('PaymentProvider: Transaction history request failed: ${response.message}');
        _setError(response.message);
        _setLoadingTransactions(false);
        return false;
      }
    } catch (e, stackTrace) {
      log('PaymentProvider: Exception in getTransactionHistory: $e', stackTrace: stackTrace);
      _setError('Failed to get transaction history: ${e.toString()}');
      _setLoadingTransactions(false);
      return false;
    }
  }

  // Load more transactions
  Future<bool> loadMoreTransactions({
    TransactionFilterRequest? filter,
  }) async {
    if (_transactionPage == null || _transactionPage!.last) {
      return false;
    }

    return await getTransactionHistory(
      page: _transactionPage!.page + 1,
    );
  }

  // Get payment statistics
  Future<bool> getPaymentStatistics({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _paymentService.getPaymentStatistics(
        startDate: startDate,
        endDate: endDate,
      );

      if (response.success && response.data != null) {
        _statistics = response.data;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Failed to get payment statistics: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  // Get payment methods
  Future<bool> getPaymentMethods() async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _paymentService.getPaymentMethods();

      if (response.success && response.data != null) {
        _paymentMethods = response.data!.methods;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Failed to get payment methods: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  // Clear current transaction
  void clearCurrentTransaction() {
    _currentTransaction = null;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _clearError();
  }

  // Refresh all data
  Future<void> refreshAll() async {
    await Future.wait([
      getBalance(),
      getTransactionHistory(refresh: true),
      getPaymentMethods(),
    ]);
  }

  // Format currency
  String formatCurrency(double amount) {
    if (!_initialized) {
      return '${amount.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
      )} VND';
    }
    return _paymentService.formatCurrency(amount);
  }

  // Validate amount
  bool isValidAmount(double amount, {double? minAmount, double? maxAmount}) {
    if (!_initialized) {
      if (amount <= 0) return false;
      if (minAmount != null && amount < minAmount) return false;
      if (maxAmount != null && amount > maxAmount) return false;
      return true;
    }
    return _paymentService.isValidAmount(
      amount: amount,
      minAmount: minAmount ?? 0,
      maxAmount: maxAmount ?? double.infinity,
    );
  }

  // Get display names
  String getTransactionTypeDisplayName(String type) {
    if (!_initialized) {
      switch (type.toUpperCase()) {
        case 'TOPUP':
          return 'Nạp tiền';
        case 'WITHDRAWAL':
          return 'Rút tiền';
        case 'GIFT':
          return 'Tặng gift';
        case 'COMMISSION':
          return 'Hoa hồng';
        default:
          return type;
      }
    }
    return _paymentService.getTransactionTypeDisplayName(type);
  }

  String getTransactionStatusDisplayName(String status) {
    if (!_initialized) {
      switch (status.toUpperCase()) {
        case 'PENDING':
          return 'Đang xử lý';
        case 'COMPLETED':
          return 'Hoàn thành';
        case 'FAILED':
          return 'Thất bại';
        case 'CANCELLED':
          return 'Đã hủy';
        default:
          return status;
      }
    }
    return _paymentService.getTransactionStatusDisplayName(status);
  }

  // // Check if can load more transactions
  // bool get canLoadMoreTransactions {
  //   return _transactionPage != null && !_transactionPage!.last;
  // }

  // Get transaction by ID
  TransactionResponse? getTransactionById(String transactionId) {
    try {
      return _transactions.firstWhere(
        (transaction) => transaction.transactionId == transactionId,
      );
    } catch (e) {
      return null;
    }
  }

  // Filter transactions by type
  List<TransactionResponse> getTransactionsByType(TransactionType type) {
    return _transactions.where(
      (transaction) => transaction.type.toUpperCase() == type.value,
    ).toList();
  }

  // Filter transactions by status
  List<TransactionResponse> getTransactionsByStatus(TransactionStatus status) {
    return _transactions.where(
      (transaction) => transaction.status.toUpperCase() == status.value,
    ).toList();
  }

  // Get pending transactions
  List<TransactionResponse> get pendingTransactions {
    return getTransactionsByStatus(TransactionStatus.pending);
  }

  // Get completed transactions
  List<TransactionResponse> get completedTransactions {
    return getTransactionsByStatus(TransactionStatus.completed);
  }
}
