import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/payment_provider.dart';
import '../models/payment_models.dart';
import '../widgets/loading_button.dart';

class VerifyTransactionScreen extends StatefulWidget {
  final TransactionResponse transaction;

  const VerifyTransactionScreen({
    Key? key,
    required this.transaction,
  }) : super(key: key);

  @override
  State<VerifyTransactionScreen> createState() => _VerifyTransactionScreenState();
}

class _VerifyTransactionScreenState extends State<VerifyTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();
  final List<TextEditingController> _otpControllers = List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _otpFocusNodes = List.generate(6, (index) => FocusNode());

  @override
  void dispose() {
    _otpController.dispose();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var node in _otpFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _onOtpChanged(int index, String value) {
    if (value.isNotEmpty && index < 5) {
      _otpFocusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _otpFocusNodes[index - 1].requestFocus();
    }

    // Update the main OTP controller
    final otp = _otpControllers.map((controller) => controller.text).join();
    _otpController.text = otp;
  }

  Future<void> _handleVerify() async {
    if (_formKey.currentState!.validate()) {
      final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
      
      final otp = _otpControllers.map((controller) => controller.text).join();
      
      if (otp.length != 6) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Vui lòng nhập đủ 6 chữ số OTP'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final result = await paymentProvider.verifyTransaction(
        transactionId: widget.transaction.transactionId,
        otpCode: otp,
      );

      if (result != null) {
        if (mounted) {
          _showSuccessDialog(result);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(paymentProvider.errorMessage ?? 'Xác thực thất bại'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _showSuccessDialog(TransactionResponse transaction) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Xác thực thành công'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              'Giao dịch ${transaction.typeDisplayName.toLowerCase()} đã được xác thực thành công.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Mã giao dịch: ${transaction.transactionId}',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
              Navigator.of(context).popUntil((route) => route.isFirst); // Go back to main screen
            },
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  String _formatAmount(double amount) {
    return Provider.of<PaymentProvider>(context, listen: false).formatCurrency(amount);
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Xác thực giao dịch'),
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
                  // Transaction Info Card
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
                          'Thông tin giao dịch',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildInfoRow('Loại giao dịch', widget.transaction.typeDisplayName),
                        _buildInfoRow('Số tiền', _formatAmount(widget.transaction.amount)),
                        _buildInfoRow('Mã giao dịch', widget.transaction.transactionId),
                        _buildInfoRow('Thời gian', _formatDate(widget.transaction.createdAt)),
                        _buildInfoRow('Trạng thái', widget.transaction.statusDisplayName),
                        
                        if (widget.transaction.metadata != null && widget.transaction.metadata!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          const Divider(),
                          const SizedBox(height: 8),
                          const Text(
                            'Thông tin ngân hàng',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (widget.transaction.metadata!['bankName'] != null)
                            _buildInfoRow('Ngân hàng', widget.transaction.metadata!['bankName']!),
                          if (widget.transaction.metadata!['accountNumber'] != null)
                            _buildInfoRow('Số tài khoản', widget.transaction.metadata!['accountNumber']!),
                          if (widget.transaction.metadata!['accountHolderName'] != null)
                            _buildInfoRow('Chủ tài khoản', widget.transaction.metadata!['accountHolderName']!),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // OTP Instructions
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.mail, color: Colors.orange),
                            SizedBox(width: 8),
                            Text(
                              'Xác thực OTP',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.orange,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Chúng tôi đã gửi mã OTP gồm 6 chữ số đến email của bạn. Vui lòng kiểm tra hộp thư và nhập mã để xác thực giao dịch.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.orange.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // OTP Input
                  const Text(
                    'Nhập mã OTP',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(6, (index) {
                      return SizedBox(
                        width: 50,
                        child: TextFormField(
                          controller: _otpControllers[index],
                          focusNode: _otpFocusNodes[index],
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          maxLength: 1,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: InputDecoration(
                            counterText: '',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Colors.blue, width: 2),
                            ),
                          ),
                          onChanged: (value) => _onOtpChanged(index, value),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '';
                            }
                            return null;
                          },
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),

                  // Resend OTP Button
                  Center(
                    child: TextButton(
                      onPressed: () {
                        // TODO: Implement resend OTP
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Tính năng gửi lại OTP sẽ được cập nhật sớm'),
                            backgroundColor: Colors.blue,
                          ),
                        );
                      },
                      child: const Text('Gửi lại mã OTP'),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Verify Button
                  SizedBox(
                    width: double.infinity,
                    child: LoadingButton(
                      onPressed: _handleVerify,
                      isLoading: paymentProvider.isLoading,
                      text: 'Xác thực',
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Cancel Button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: paymentProvider.isLoading ? null : () {
                        Navigator.of(context).pop();
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Hủy'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
