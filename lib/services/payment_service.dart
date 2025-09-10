import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../core/storage/storage_service.dart';
import '../core/constants/storage_keys.dart';
import '../models/api_response.dart';
import '../models/pageable_response.dart';
import '../models/payment_models.dart';

class PaymentService {
  late StorageService _storageService;

  PaymentService._internal();
  static PaymentService? _instance;

  static Future<PaymentService> getInstance() async {
    if (_instance == null) {
      _instance = PaymentService._internal();
      await _instance!._initialize();
    }
    return _instance!;
  }

  Future<void> _initialize() async {
    _storageService = await StorageService.getInstance();
  }

  Map<String, String> get _headers {
    final token = _storageService.getString(StorageKeys.accessToken);
    log('PaymentService: Getting headers with token: ${token != null ? "EXISTS" : "NULL"}');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Get balance
  Future<ApiResponse<BalanceResponse>> getBalance() async {
    try {
      log('PaymentService: Getting balance...');
      log('PaymentService: URL: ${ApiConstants.baseUrl}/payments/balance');
      log('PaymentService: Headers: ${_headers}');
      
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/payments/balance'),
        headers: _headers,
      );

      log('PaymentService: Balance response status: ${response.statusCode}');
      log('PaymentService: Balance response body: ${response.body}');

      if (response.body.isEmpty) {
        log('PaymentService: Empty response body');
        return ApiResponse.error('Empty response from server');
      }

      final Map<String, dynamic> responseData = json.decode(response.body);
      log('PaymentService: Parsed response data: $responseData');

      if (response.statusCode == 200) {
        final balanceData = responseData['data'];
        final balance = BalanceResponse.fromJson(balanceData);
        return ApiResponse.success('Balance retrieved successfully', balance);
      } else {
        return ApiResponse.error(responseData['message'] ?? 'Failed to get balance');
      }
    } catch (e, stackTrace) {
      log('PaymentService: Error getting balance: $e', stackTrace: stackTrace);
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Create topup payment
  Future<ApiResponse<PaymentUrlResponse>> createTopupPayment(TopupRequest request) async {
    try {
      log('PaymentService: Creating topup payment...');
      log('PaymentService: Request data: ${request.toJson()}');
      log('PaymentService: URL: ${ApiConstants.baseUrl}/payments/topup');
      log('PaymentService: Headers: ${_headers}');
      
      final requestBody = json.encode(request.toJson());
      log('PaymentService: Request body: $requestBody');
      
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/payments/topup'),
        headers: _headers,
        body: requestBody,
      );

      log('PaymentService: Topup response status: ${response.statusCode}');
      log('PaymentService: Topup response body: ${response.body}');

      if (response.body.isEmpty) {
        log('PaymentService: Empty topup response body');
        return ApiResponse.error('Empty response from server');
      }

      final Map<String, dynamic> responseData = json.decode(response.body);
      log('PaymentService: Parsed topup response data: $responseData');

      if (response.statusCode == 200) {
        final paymentData = responseData['data'];
        final paymentUrl = PaymentUrlResponse.fromJson(paymentData);
        return ApiResponse.success('Topup payment created successfully', paymentUrl);
      } else {
        return ApiResponse.error(responseData['message'] ?? 'Failed to create topup payment');
      }
    } catch (e, stackTrace) {
      log('PaymentService: Error creating topup payment: $e', stackTrace: stackTrace);
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Request withdrawal
  Future<ApiResponse<TransactionResponse>> requestWithdrawal(WithdrawRequest request) async {
    try {
      log('PaymentService: Requesting withdrawal...');
      log('PaymentService: Withdrawal request data: ${request.toJson()}');
      log('PaymentService: URL: ${ApiConstants.baseUrl}/payments/withdraw');
      log('PaymentService: Headers: ${_headers}');
      
      final requestBody = json.encode(request.toJson());
      log('PaymentService: Withdrawal request body: $requestBody');
      
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/payments/withdraw'),
        headers: _headers,
        body: requestBody,
      );

      log('PaymentService: Withdrawal response status: ${response.statusCode}');
      log('PaymentService: Withdrawal response body: ${response.body}');

      if (response.body.isEmpty) {
        log('PaymentService: Empty withdrawal response body');
        return ApiResponse.error('Empty response from server');
      }

      final Map<String, dynamic> responseData = json.decode(response.body);
      log('PaymentService: Parsed withdrawal response data: $responseData');

      if (response.statusCode == 200) {
        final transactionData = responseData['data'];
        final transaction = TransactionResponse.fromJson(transactionData);
        return ApiResponse.success('Withdrawal requested successfully', transaction);
      } else {
        return ApiResponse.error(responseData['message'] ?? 'Failed to request withdrawal');
      }
    } catch (e, stackTrace) {
      log('PaymentService: Error requesting withdrawal: $e', stackTrace: stackTrace);
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Verify transaction
  Future<ApiResponse<TransactionResponse>> verifyTransaction(VerifyTransactionRequest request) async {
    try {
      log('PaymentService: Verifying transaction...');
      
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/payments/verify'),
        headers: _headers,
        body: json.encode(request.toJson()),
      );

      log('PaymentService: Verify response status: ${response.statusCode}');
      log('PaymentService: Verify response body: ${response.body}');

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        final transactionData = responseData['data'];
        final transaction = TransactionResponse.fromJson(transactionData);
        return ApiResponse.success('Transaction verified successfully', transaction);
      } else {
        return ApiResponse.error(responseData['message'] ?? 'Failed to verify transaction');
      }
    } catch (e, stackTrace) {
      log('PaymentService: Error verifying transaction: $e', stackTrace: stackTrace);
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Get transaction history with pagination
  Future<ApiResponse<PageableResponse<TransactionResponse>>> getTransactionHistory({
    int page = 0,
    int size = 20,
    String? type,
    String? status,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      log('PaymentService: Getting transaction history...');
      log('PaymentService: Parameters - page: $page, size: $size, type: $type, status: $status, startDate: $startDate, endDate: $endDate');
      
      final queryParams = <String, String>{
        'page': page.toString(),
        'size': size.toString(),
      };
      
      if (type != null) queryParams['type'] = type;
      if (status != null) queryParams['status'] = status;
      if (startDate != null) {
        queryParams['startDate'] = startDate.toIso8601String().split('T')[0];
      }
      if (endDate != null) {
        queryParams['endDate'] = endDate.toIso8601String().split('T')[0];
      }

      log('PaymentService: Query params: $queryParams');
      
      final uri = Uri.parse('${ApiConstants.baseUrl}/payments/transactions')
          .replace(queryParameters: queryParams);
      
      log('PaymentService: Full URL: $uri');
      log('PaymentService: Headers: ${_headers}');

      final response = await http.get(uri, headers: _headers);

      log('PaymentService: Transaction history response status: ${response.statusCode}');
      log('PaymentService: Transaction history response body: ${response.body}');

      if (response.body.isEmpty) {
        log('PaymentService: Empty transaction history response body');
        return ApiResponse.error('Empty response from server');
      }

      final Map<String, dynamic> responseData = json.decode(response.body);
      log('PaymentService: Parsed transaction history response data: $responseData');

      if (response.statusCode == 200) {
        // Check if response has success wrapper or direct data
        Map<String, dynamic> historyData;
        
        if (responseData.containsKey('data')) {
          // Wrapped response format
          historyData = responseData['data'] as Map<String, dynamic>;
          log('PaymentService: Using wrapped response format');
        } else if (responseData.containsKey('content')) {
          // Direct response format (current API)
          historyData = responseData;
          log('PaymentService: Using direct response format');
        } else {
          log('PaymentService: Invalid response format - no data or content field');
          return ApiResponse.error('Invalid response format');
        }
        
        log('PaymentService: History data from response: $historyData');
        log('PaymentService: History data type: ${historyData.runtimeType}');
        
        // Check if historyData is null
        if (historyData == null) {
          log('PaymentService: Response data is null');
          return ApiResponse.error('No transaction data found');
        }
        
        // Debug: log the exact structure
        if (historyData is Map<String, dynamic>) {
          log('PaymentService: History data keys: ${historyData.keys.toList()}');
          if (historyData.containsKey('content')) {
            log('PaymentService: Content type: ${historyData['content'].runtimeType}');
            log('PaymentService: Content length: ${(historyData['content'] as List).length}');
          }
        }
        
        log('PaymentService: Attempting to parse PageableResponse...');
        try {
          final history = PageableResponse<TransactionResponse>.fromJson(
            historyData,
            (json) {
              log('PaymentService: Parsing transaction item: $json');
              return TransactionResponse.fromJson(json as Map<String, dynamic>);
            },
          );
          log('PaymentService: Successfully parsed PageableResponse with ${history.content.length} items');
          return ApiResponse.success('Transaction history retrieved successfully', history);
        } catch (parseError, parseStackTrace) {
          log('PaymentService: Error parsing PageableResponse: $parseError', stackTrace: parseStackTrace);
          return ApiResponse.error('Failed to parse transaction data: $parseError');
        }
      } else {
        log('PaymentService: Non-200 status code: ${response.statusCode}');
        return ApiResponse.error(responseData['message'] ?? 'Failed to get transaction history');
      }
    } catch (e, stackTrace) {
      log('PaymentService: Error getting transaction history: $e', stackTrace: stackTrace);
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Get payment statistics
  Future<ApiResponse<PaymentStatisticsResponse>> getPaymentStatistics({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      log('PaymentService: Getting payment statistics...');
      
      final queryParams = <String, String>{};
      if (startDate != null) {
        queryParams['startDate'] = startDate.toIso8601String().split('T')[0];
      }
      if (endDate != null) {
        queryParams['endDate'] = endDate.toIso8601String().split('T')[0];
      }

      final uri = Uri.parse('${ApiConstants.baseUrl}/payments/statistics')
          .replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final response = await http.get(uri, headers: _headers);

      log('PaymentService: Statistics response status: ${response.statusCode}');
      log('PaymentService: Statistics response body: ${response.body}');

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        final statisticsData = responseData['data'];
        final statistics = PaymentStatisticsResponse.fromJson(statisticsData);
        return ApiResponse.success('Payment statistics retrieved successfully', statistics);
      } else {
        return ApiResponse.error(responseData['message'] ?? 'Failed to get payment statistics');
      }
    } catch (e, stackTrace) {
      log('PaymentService: Error getting payment statistics: $e', stackTrace: stackTrace);
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Get payment methods
  Future<ApiResponse<PaymentMethodResponse>> getPaymentMethods() async {
    try {
      log('PaymentService: Getting payment methods...');
      
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/payments/methods'),
        headers: _headers,
      );

      log('PaymentService: Payment methods response status: ${response.statusCode}');
      log('PaymentService: Payment methods response body: ${response.body}');

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        final methodsData = responseData['data'];
        final methods = PaymentMethodResponse.fromJson(methodsData);
        return ApiResponse.success('Payment methods retrieved successfully', methods);
      } else {
        return ApiResponse.error(responseData['message'] ?? 'Failed to get payment methods');
      }
    } catch (e, stackTrace) {
      log('PaymentService: Error getting payment methods: $e', stackTrace: stackTrace);
      return ApiResponse.error('Network error: ${e.toString()}');
    }
  }

  // Test method for debugging transaction API
  Future<void> testTransactionAPI() async {
    try {
      log('=== TESTING TRANSACTION API ===');
      
      final uri = Uri.parse('${ApiConstants.baseUrl}/payments/transactions')
          .replace(queryParameters: {'page': '0', 'size': '20'});
      
      log('Test: URL: $uri');
      log('Test: Headers: ${_headers}');
      
      final response = await http.get(uri, headers: _headers);
      
      log('Test: Status Code: ${response.statusCode}');
      log('Test: Response Headers: ${response.headers}');
      log('Test: Raw Response Body: ${response.body}');
      
      if (response.body.isNotEmpty) {
        try {
          final decoded = json.decode(response.body);
          log('Test: Decoded JSON: $decoded');
          log('Test: JSON Type: ${decoded.runtimeType}');
          
          if (decoded is Map<String, dynamic>) {
            log('Test: Top level keys: ${decoded.keys.toList()}');
            if (decoded.containsKey('data')) {
              log('Test: Data value: ${decoded['data']}');
              log('Test: Data type: ${decoded['data'].runtimeType}');
            }
          }
        } catch (e) {
          log('Test: JSON decode error: $e');
        }
      }
      
      log('=== END TEST ===');
    } catch (e, stackTrace) {
      log('Test: Exception: $e', stackTrace: stackTrace);
    }
  }

  // Utility methods
  String formatCurrency(double amount) {
    return '${amount.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')} VND';
  }

  bool isValidAmount({
    required double amount,
    required double minAmount,
    required double maxAmount,
  }) {
    return amount >= minAmount && amount <= maxAmount;
  }

  // Get transaction type display name
  String getTransactionTypeDisplayName(String type) {
    switch (type.toUpperCase()) {
      case 'TOPUP':
        return 'Nạp tiền';
      case 'WITHDRAW':
        return 'Rút tiền';
      case 'GIFT':
        return 'Tặng gift';
      case 'COMMISSION':
        return 'Hoa hồng';
      default:
        return type;
    }
  }

  // Get transaction status display name
  String getTransactionStatusDisplayName(String status) {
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
}
