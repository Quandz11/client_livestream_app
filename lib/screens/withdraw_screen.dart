import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/payment_provider.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/loading_button.dart';
import 'verify_transaction_screen.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({Key? key}) : super(key: key);

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _bankAccountController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _accountHolderController = TextEditingController();
  final _bankCodeController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _selectedBankCode;
  final List<Map<String, String>> _banks = [
    {'code': 'VCB', 'name': 'Vietcombank'},
    {'code': 'TCB', 'name': 'Techcombank'},
    {'code': 'VTB', 'name': 'VietinBank'},
    {'code': 'BID', 'name': 'BIDV'},
    {'code': 'ACB', 'name': 'ACB'},
    {'code': 'MB', 'name': 'MB Bank'},
    {'code': 'VPB', 'name': 'VPBank'},
    {'code': 'TPB', 'name': 'TPBank'},
    {'code': 'STB', 'name': 'Sacombank'},
    {'code': 'EIB', 'name': 'Eximbank'},
    {'code': 'OCB', 'name': 'OCB'},
    {'code': 'MSB', 'name': 'MSB'},
    {'code': 'HDBank', 'name': 'HDBank'},
    {'code': 'SHB', 'name': 'SHB'},
    {'code': 'ABBank', 'name': 'ABBank'},
    {'code': 'VAB', 'name': 'VietABank'},
    {'code': 'NAB', 'name': 'NamABank'},
    {'code': 'PGB', 'name': 'PGBank'},
    {'code': 'AGRI', 'name': 'Agribank'},
    {'code': 'SEAB', 'name': 'SeABank'},
  ];

  @override
  void dispose() {
    _amountController.dispose();
    _bankAccountController.dispose();
    _bankNameController.dispose();
    _accountHolderController.dispose();
    _bankCodeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _selectBank(Map<String, String> bank) {
    setState(() {
      _selectedBankCode = bank['code'];
      _bankNameController.text = bank['name'] ?? '';
      _bankCodeController.text = bank['code'] ?? '';
    });
  }

  Future<void> _handleWithdraw() async {
    if (_formKey.currentState!.validate()) {
      final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
      
      final amount = double.tryParse(_amountController.text.replaceAll(',', '')) ?? 0;
      
      // Validate amount against balance
      final balance = paymentProvider.balance?.currentBalance ?? 0;
      if (amount > balance) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Số dư không đủ để thực hiện giao dịch'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (amount < 50000) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Số tiền rút tối thiểu là 50,000 VND'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final transaction = await paymentProvider.requestWithdrawal(
        amount: amount,
        bankAccount: _bankAccountController.text.trim(),
        bankName: _bankNameController.text.trim(),
        accountHolder: _accountHolderController.text.trim(),
        bankCode: _bankCodeController.text.trim(),
        description: _descriptionController.text.trim(),
      );

      if (transaction != null) {
        if (mounted) {
          // Navigate to OTP verification screen
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => VerifyTransactionScreen(
                transaction: transaction,
              ),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(paymentProvider.errorMessage ?? 'Tạo yêu cầu rút tiền thất bại'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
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

  void _showBankSelector() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Chọn ngân hàng',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _banks.length,
                itemBuilder: (context, index) {
                  final bank = _banks[index];
                  final isSelected = _selectedBankCode == bank['code'];
                  
                  return ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          bank['code'] ?? '',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                    ),
                    title: Text(bank['name'] ?? ''),
                    trailing: isSelected 
                        ? const Icon(Icons.check, color: Colors.blue)
                        : null,
                    onTap: () {
                      _selectBank(bank);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rút tiền'),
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
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.orange.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Số dư có thể rút',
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
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),

                  // Withdrawal Amount
                  CustomTextField(
                    controller: _amountController,
                    label: 'Số tiền rút (VND)',
                    hintText: 'Nhập số tiền muốn rút',
                    prefixIcon: Icons.money,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      TextInputFormatter.withFunction((oldValue, newValue) {
                        if (newValue.text.isEmpty) {
                          return newValue;
                        }
                        
                        final formatted = _formatCurrency(newValue.text);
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
                      
                      if (amount < 50000) {
                        return 'Số tiền rút tối thiểu là 50,000 VND';
                      }
                      
                      final balance = paymentProvider.balance?.currentBalance ?? 0;
                      if (amount > balance) {
                        return 'Số dư không đủ';
                      }
                      
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Bank Selection
                  InkWell(
                    onTap: _showBankSelector,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.account_balance, color: Colors.grey),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Ngân hàng',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _selectedBankCode != null
                                      ? _bankNameController.text
                                      : 'Chọn ngân hàng',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: _selectedBankCode != null
                                        ? Colors.black87
                                        : Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_drop_down, color: Colors.grey),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Bank Account Number
                  CustomTextField(
                    controller: _bankAccountController,
                    label: 'Số tài khoản',
                    hintText: 'Nhập số tài khoản ngân hàng',
                    prefixIcon: Icons.credit_card,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Vui lòng nhập số tài khoản';
                      }
                      if (value.length < 6 || value.length > 20) {
                        return 'Số tài khoản phải từ 6-20 ký tự';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Account Holder Name
                  CustomTextField(
                    controller: _accountHolderController,
                    label: 'Tên chủ tài khoản',
                    hintText: 'Nhập tên chủ tài khoản',
                    prefixIcon: Icons.person,
                    textCapitalization: TextCapitalization.words,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Vui lòng nhập tên chủ tài khoản';
                      }
                      if (value.length > 100) {
                        return 'Tên chủ tài khoản không được vượt quá 100 ký tự';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Description
                  CustomTextField(
                    controller: _descriptionController,
                    label: 'Ghi chú (tùy chọn)',
                    hintText: 'Nhập ghi chú cho giao dịch',
                    prefixIcon: Icons.note,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),

                  // Warning Info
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
                            Icon(Icons.warning, color: Colors.orange),
                            SizedBox(width: 8),
                            Text(
                              'Lưu ý quan trọng',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.orange,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '• Số tiền rút tối thiểu: 50,000 VND\n'
                          '• Thời gian xử lý: 1-3 ngày làm việc\n'
                          '• Hệ thống sẽ gửi mã OTP xác thực qua email\n'
                          '• Kiểm tra kỹ thông tin tài khoản trước khi gửi',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.orange.shade700,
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
                      onPressed: _selectedBankCode != null ? () => _handleWithdraw() : null,
                      isLoading: paymentProvider.isLoading,
                      text: 'Tạo yêu cầu rút tiền',
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Terms and conditions
                  Text(
                    'Bằng việc tiếp tục, bạn đồng ý với các điều khoản và điều kiện rút tiền.',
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
