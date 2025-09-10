import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app_links/app_links.dart';
import '../providers/payment_provider.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/loading_button.dart';

class TopupScreen extends StatefulWidget {
  const TopupScreen({Key? key}) : super(key: key);

  @override
  State<TopupScreen> createState() => _TopupScreenState();
}

class _TopupScreenState extends State<TopupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  late AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;

  double? _selectedAmount;
  final List<double> _quickAmounts = [
    10000,
    20000,
    50000,
    100000,
    200000,
    500000,
    1000000,
    2000000,
  ];

  @override
  void initState() {
    super.initState();
    _initAppLinks();
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _initAppLinks() async {
    _appLinks = AppLinks();
    
    // Listen for incoming links when app is already running
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (Uri uri) {
        log('TopupScreen: Received deep link: $uri');
        _handleDeepLink(uri);
      },
      onError: (err) {
        log('TopupScreen: Deep link error: $err');
      },
    );
    
    // Handle deep link when app is launched from link
    try {
      final Uri? initialLink = await _appLinks.getInitialLink();
      if (initialLink != null) {
        log('TopupScreen: Initial deep link: $initialLink');
        _handleDeepLink(initialLink);
      }
    } catch (err) {
      log('TopupScreen: Failed to get initial link: $err');
    }
  }

  void _handleDeepLink(Uri uri) {
    log('TopupScreen: Handling deep link: $uri');
    
    if (uri.scheme == 'tiklive' && uri.host == 'payment') {
      final String? status = uri.queryParameters['status'];
      final String? txnRef = uri.queryParameters['txnRef'];
      
      log('TopupScreen: Payment callback - status: $status, txnRef: $txnRef');
      
      if (mounted) {
        // Close any open dialogs
        Navigator.of(context).popUntil((route) => route.settings.name != null);
        
        if (status == 'success') {
          _handleSuccessfulPayment(txnRef);
        } else {
          _handleFailedPayment(txnRef);
        }
      }
    }
  }

  Future<void> _handleSuccessfulPayment(String? txnRef) async {
    log('TopupScreen: Handling successful payment for txnRef: $txnRef');
    
    // Refresh payment data
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    await paymentProvider.getBalance();
    await paymentProvider.getTransactionHistory(refresh: true);
    
    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Thanh toán thành công! Số dư đã được cập nhật.'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 3),
      ),
    );
    
    // Clear form
    _amountController.clear();
    _descriptionController.clear();
    setState(() {
      _selectedAmount = null;
    });
    
    // Go back to wallet
    Navigator.of(context).pop();
  }

  void _handleFailedPayment(String? txnRef) {
    log('TopupScreen: Handling failed payment for txnRef: $txnRef');
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Thanh toán không thành công. Vui lòng thử lại.'),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _selectQuickAmount(double amount) {
    setState(() {
      _selectedAmount = amount;
      _amountController.text = amount.toStringAsFixed(0);
    });
  }

  Future<void> _handleTopup() async {
    if (_formKey.currentState!.validate()) {
      final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
      
      final amount = double.tryParse(_amountController.text.replaceAll(',', '')) ?? 0;
      
      if (amount < 10000) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Số tiền nạp tối thiểu là 10,000 VND'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final paymentUrl = await paymentProvider.createTopupPayment(
        amount: amount,
        description: _descriptionController.text.trim(),
        returnUrl: 'http://192.168.1.4:8080/api/v1/payments/vnpay/callback',
        cancelUrl: 'http://192.168.1.4:8080/api/v1/payments/vnpay/callback',
      );

      if (paymentUrl != null) {
        // Launch VNPay URL in external browser
        log('TopupScreen: Opening VNPay URL in external browser: ${paymentUrl.paymentUrl}');
        
        try {
          final uri = Uri.parse(paymentUrl.paymentUrl);
          log('TopupScreen: Parsed URI: $uri');
          
          // Launch in external browser
          final launched = await launchUrl(
            uri,
            mode: LaunchMode.externalApplication,
          );
          
          log('TopupScreen: Launch result: $launched');
          
          if (launched) {
            log('TopupScreen: VNPay URL launched successfully');
            
            if (mounted) {
              // Show dialog while waiting for payment
              _showPaymentProcessingDialog(paymentUrl.transactionId);
              
              // Start a timer to check payment status periodically
              _startPaymentStatusCheck(paymentUrl.transactionId);
            }
          } else {
            log('TopupScreen: Failed to launch VNPay URL');
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Không thể mở cổng thanh toán'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
          
        } catch (e) {
          log('TopupScreen: Error opening WebView: $e');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Không thể mở cổng thanh toán: $e'),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 5),
              ),
            );
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(paymentProvider.errorMessage ?? 'Tạo yêu cầu nạp tiền thất bại'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _showPaymentProcessingDialog(String transactionId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Đang xử lý thanh toán'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text('Mã giao dịch: $transactionId'),
            const SizedBox(height: 8),
            const Text(
              'Vui lòng hoàn tất thanh toán trên trang VNPay. Hệ thống sẽ tự động kiểm tra trạng thái thanh toán.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            const Text(
              'Sau khi thanh toán xong, hãy quay lại app và nhấn "Kiểm tra thanh toán".',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              // Manual check payment status
              await _checkPaymentStatusManually(transactionId);
            },
            child: const Text('Kiểm tra thanh toán'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
              Navigator.of(context).pop(); // Go back to wallet
            },
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Future<void> _checkPaymentStatusManually(String transactionId) async {
    log('TopupScreen: Manual payment status check for transaction: $transactionId');
    
    try {
      final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
      
      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );
      
      // Refresh transaction history
      await paymentProvider.getTransactionHistory(refresh: true);
      
      // Close loading dialog
      Navigator.of(context).pop();
      
      // Look for the transaction
      final transaction = paymentProvider.transactions.firstWhere(
        (t) => t.transactionId == transactionId,
        orElse: () => throw StateError('Transaction not found'),
      );
      
      if (transaction.status == 'COMPLETED') {
        // Payment successful
        Navigator.of(context).pop(); // Close payment dialog
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thanh toán thành công! Số dư đã được cập nhật.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
        
        // Clear form and go back
        _amountController.clear();
        _descriptionController.clear();
        setState(() {
          _selectedAmount = null;
        });
        
        // Refresh balance
        paymentProvider.getBalance();
        
        Navigator.of(context).pop(); // Go back to wallet
        
      } else if (transaction.status == 'FAILED' || transaction.status == 'CANCELLED') {
        // Payment failed
        Navigator.of(context).pop(); // Close payment dialog
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thanh toán không thành công. Vui lòng thử lại.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
        
      } else {
        // Still pending
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Giao dịch vẫn đang được xử lý. Vui lòng đợi thêm ít phút.'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 3),
          ),
        );
      }
      
    } catch (e) {
      log('TopupScreen: Error checking payment status: $e');
      
      // Close loading dialog if still open
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi kiểm tra trạng thái: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _startPaymentStatusCheck(String transactionId) {
    // Check payment status every 5 seconds for up to 2 minutes
    int attempts = 0;
    const maxAttempts = 24; // 24 * 5 seconds = 2 minutes
    
    Timer.periodic(const Duration(seconds: 5), (timer) async {
      attempts++;
      log('TopupScreen: Checking payment status, attempt $attempts');
      
      try {
        final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
        
        // Refresh transaction history to check for the payment
        await paymentProvider.getTransactionHistory(refresh: true);
        
        // Look for the transaction in the history
        final transaction = paymentProvider.transactions.firstWhere(
          (t) => t.transactionId == transactionId,
          orElse: () => throw StateError('Transaction not found'),
        );
        
        if (transaction.status == 'COMPLETED') {
          // Payment successful
          timer.cancel();
          if (mounted) {
            Navigator.of(context).pop(); // Close dialog
            
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Thanh toán thành công! Số dư đã được cập nhật.'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 3),
              ),
            );
            
            // Clear form and go back
            _amountController.clear();
            _descriptionController.clear();
            setState(() {
              _selectedAmount = null;
            });
            
            // Refresh balance
            paymentProvider.getBalance();
            
            Navigator.of(context).pop(); // Go back to wallet
          }
        } else if (transaction.status == 'FAILED' || transaction.status == 'CANCELLED') {
          // Payment failed
          timer.cancel();
          if (mounted) {
            Navigator.of(context).pop(); // Close dialog
            
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Thanh toán không thành công. Vui lòng thử lại.'),
                backgroundColor: Colors.red,
                duration: Duration(seconds: 3),
              ),
            );
          }
        }
        
      } catch (e) {
        log('TopupScreen: Error checking payment status: $e');
      }
      
      // Stop checking after max attempts
      if (attempts >= maxAttempts) {
        timer.cancel();
        if (mounted) {
          Navigator.of(context).pop(); // Close dialog
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Hết thời gian chờ. Vui lòng kiểm tra lại trạng thái giao dịch.'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
    });
  }

  String _formatCurrency(String value) {
    if (value.isEmpty) return value;
    
    final number = double.tryParse(value.replaceAll(',', ''));
    if (number == null) return value;
    
    return number.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nạp tiền'),
        centerTitle: true,
      ),
      body: Consumer<PaymentProvider>(
        builder: (context, paymentProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Balance Info
                  if (paymentProvider.balance != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Số dư hiện tại',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            paymentProvider.formatCurrency(
                              paymentProvider.balance!.currentBalance,
                            ),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),

                  // Quick Amount Selection
                  const Text(
                    'Chọn số tiền nạp',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 3,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: _quickAmounts.length,
                    itemBuilder: (context, index) {
                      final amount = _quickAmounts[index];
                      final isSelected = _selectedAmount == amount;
                      
                      return InkWell(
                        onTap: () => _selectQuickAmount(amount),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isSelected ? Colors.blue : Colors.grey.shade300,
                              width: isSelected ? 2 : 1,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            color: isSelected ? Colors.blue.shade50 : null,
                          ),
                          child: Center(
                            child: Text(
                              paymentProvider.formatCurrency(amount),
                              style: TextStyle(
                                color: isSelected ? Colors.blue : Colors.black87,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Custom Amount Input
                  CustomTextField(
                    controller: _amountController,
                    label: 'Số tiền nạp (VND)',
                    hintText: 'Nhập số tiền muốn nạp',
                    prefixIcon: Icons.money,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      TextInputFormatter.withFunction((oldValue, newValue) {
                        if (newValue.text.isEmpty) {
                          setState(() => _selectedAmount = null);
                          return newValue;
                        }
                        
                        final formatted = _formatCurrency(newValue.text);
                        final amount = double.tryParse(newValue.text);
                        
                        setState(() {
                          _selectedAmount = _quickAmounts.contains(amount) ? amount : null;
                        });
                        
                        return TextEditingValue(
                          text: formatted,
                          selection: TextSelection.collapsed(offset: formatted.length),
                        );
                      }),
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Vui lòng nhập số tiền';
                      }
                      
                      final amount = double.tryParse(value.replaceAll(',', ''));
                      if (amount == null || amount <= 0) {
                        return 'Số tiền không hợp lệ';
                      }
                      
                      if (amount < 10000) {
                        return 'Số tiền nạp tối thiểu là 10,000 VND';
                      }
                      
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Description Input
                  CustomTextField(
                    controller: _descriptionController,
                    label: 'Ghi chú (tùy chọn)',
                    hintText: 'Nhập ghi chú cho giao dịch',
                    prefixIcon: Icons.note,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),

                  // Payment Method Info
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.payment, color: Colors.blue),
                            SizedBox(width: 8),
                            Text(
                              'Phương thức thanh toán',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'VNPay - Cổng thanh toán trực tuyến',
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '• Hỗ trợ thanh toán qua thẻ ATM, Internet Banking\n'
                          '• Hỗ trợ ví điện tử VNPay, MoMo, ZaloPay\n'
                          '• Giao dịch an toàn và bảo mật',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    child: LoadingButton(
                      onPressed: _handleTopup,
                      isLoading: paymentProvider.isLoading,
                      text: 'Nạp tiền',
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Terms and conditions
                  Text(
                    'Bằng việc tiếp tục, bạn đồng ý với các điều khoản và điều kiện sử dụng dịch vụ.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
