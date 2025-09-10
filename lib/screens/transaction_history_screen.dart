import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/payment_provider.dart';
import '../models/payment_models.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({Key? key}) : super(key: key);

  @override
  State<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  final ScrollController _scrollController = ScrollController();
  TransactionFilterRequest? _currentFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTransactions();
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _loadMoreTransactions();
    }
  }

  Future<void> _loadTransactions() async {
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    await paymentProvider.getTransactionHistory(refresh: true);
  }

  Future<void> _testAPI() async {
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    final paymentService = paymentProvider.paymentService;
    await paymentService.testTransactionAPI();
  }

  Future<void> _loadMoreTransactions() async {
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    if (!paymentProvider.isLoadingTransactions && paymentProvider.canLoadMoreTransactions) {
      await paymentProvider.loadMoreTransactions(filter: _currentFilter);
    }
  }

  Future<void> _onRefresh() async {
    await _loadTransactions();
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => _FilterDialog(
        currentFilter: _currentFilter,
        onApplyFilter: (filter) {
          setState(() {
            _currentFilter = filter;
          });
          _loadTransactions();
        },
      ),
    );
  }

  void _showTransactionDetail(TransactionResponse transaction) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.3,
        maxChildSize: 0.95,
        builder: (context, scrollController) => _TransactionDetailSheet(
          transaction: transaction,
          scrollController: scrollController,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch sử giao dịch'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _showFilterDialog,
            icon: const Icon(Icons.filter_list),
          ),
          IconButton(
            onPressed: _testAPI,
            icon: const Icon(Icons.bug_report),
            tooltip: 'Test API',
          ),
        ],
      ),
      body: Consumer<PaymentProvider>(
        builder: (context, paymentProvider, child) {
          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: Column(
              children: [
                // Filter indicator
                if (_currentFilter != null) _buildFilterIndicator(),
                
                // Transaction list
                Expanded(
                  child: _buildTransactionList(paymentProvider),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterIndicator() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.filter_list, color: Colors.blue, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _buildFilterText(),
              style: const TextStyle(color: Colors.blue, fontSize: 12),
            ),
          ),
          InkWell(
            onTap: () {
              setState(() {
                _currentFilter = null;
              });
              _loadTransactions();
            },
            child: const Icon(Icons.clear, color: Colors.blue, size: 20),
          ),
        ],
      ),
    );
  }

  String _buildFilterText() {
    if (_currentFilter == null) return '';
    
    final filters = <String>[];
    if (_currentFilter!.type != null) {
      filters.add('Loại: ${_getTypeDisplayName(_currentFilter!.type!)}');
    }
    if (_currentFilter!.status != null) {
      filters.add('Trạng thái: ${_getStatusDisplayName(_currentFilter!.status!)}');
    }
    if (_currentFilter!.startDate != null || _currentFilter!.endDate != null) {
      filters.add('Thời gian đã lọc');
    }
    
    return filters.join(', ');
  }

  String _getTypeDisplayName(String type) {
    return Provider.of<PaymentProvider>(context, listen: false)
        .getTransactionTypeDisplayName(type);
  }

  String _getStatusDisplayName(String status) {
    return Provider.of<PaymentProvider>(context, listen: false)
        .getTransactionStatusDisplayName(status);
  }

  Widget _buildTransactionList(PaymentProvider paymentProvider) {
    if (paymentProvider.isLoadingTransactions && paymentProvider.transactions.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (paymentProvider.transactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'Không có giao dịch nào',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Lịch sử giao dịch sẽ hiển thị tại đây',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: paymentProvider.transactions.length + 
          (paymentProvider.canLoadMoreTransactions ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == paymentProvider.transactions.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final transaction = paymentProvider.transactions[index];
        return _buildTransactionItem(transaction);
      },
    );
  }

  Widget _buildTransactionItem(TransactionResponse transaction) {
    final isCredit = transaction.isCredit;
    final color = isCredit ? Colors.green : Colors.red;
    final icon = _getTransactionIcon(transaction.type);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showTransactionDetail(transaction),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icon
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title and amount row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            Provider.of<PaymentProvider>(context, listen: false)
                                .getTransactionTypeDisplayName(transaction.type),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${isCredit ? '+' : '-'}${Provider.of<PaymentProvider>(context, listen: false).formatCurrency(transaction.amount)}',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    
                    // Date and status row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _formatDate(transaction.createdAt),
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: _getStatusColor(transaction.status).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              Provider.of<PaymentProvider>(context, listen: false)
                                  .getTransactionStatusDisplayName(transaction.status),
                              style: TextStyle(
                                color: _getStatusColor(transaction.status),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    // Transaction ID
                    const SizedBox(height: 4),
                    Text(
                      'ID: ${transaction.transactionId}',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 11,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getTransactionIcon(String type) {
    switch (type.toUpperCase()) {
      case 'TOPUP':
        return Icons.add_circle;
      case 'WITHDRAWAL':
        return Icons.remove_circle;
      case 'GIFT':
        return Icons.card_giftcard;
      case 'COMMISSION':
        return Icons.percent;
      default:
        return Icons.payment;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'COMPLETED':
        return Colors.green;
      case 'PENDING':
        return Colors.orange;
      case 'FAILED':
        return Colors.red;
      case 'CANCELLED':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class _FilterDialog extends StatefulWidget {
  final TransactionFilterRequest? currentFilter;
  final Function(TransactionFilterRequest?) onApplyFilter;

  const _FilterDialog({
    required this.currentFilter,
    required this.onApplyFilter,
  });

  @override
  State<_FilterDialog> createState() => _FilterDialogState();
}

class _FilterDialogState extends State<_FilterDialog> {
  String? _selectedType;
  String? _selectedStatus;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.currentFilter?.type;
    _selectedStatus = widget.currentFilter?.status;
    // Parse dates if needed
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Lọc giao dịch'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Transaction Type Filter
            const Text('Loại giao dịch:', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                _buildFilterChip('Tất cả', null, _selectedType, (value) {
                  setState(() => _selectedType = value);
                }),
                _buildFilterChip('Nạp tiền', 'TOPUP', _selectedType, (value) {
                  setState(() => _selectedType = value);
                }),
                _buildFilterChip('Rút tiền', 'WITHDRAWAL', _selectedType, (value) {
                  setState(() => _selectedType = value);
                }),
                _buildFilterChip('Tặng gift', 'GIFT', _selectedType, (value) {
                  setState(() => _selectedType = value);
                }),
              ],
            ),
            const SizedBox(height: 16),

            // Transaction Status Filter
            const Text('Trạng thái:', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                _buildFilterChip('Tất cả', null, _selectedStatus, (value) {
                  setState(() => _selectedStatus = value);
                }),
                _buildFilterChip('Đang xử lý', 'PENDING', _selectedStatus, (value) {
                  setState(() => _selectedStatus = value);
                }),
                _buildFilterChip('Hoàn thành', 'COMPLETED', _selectedStatus, (value) {
                  setState(() => _selectedStatus = value);
                }),
                _buildFilterChip('Thất bại', 'FAILED', _selectedStatus, (value) {
                  setState(() => _selectedStatus = value);
                }),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        TextButton(
          onPressed: () {
            setState(() {
              _selectedType = null;
              _selectedStatus = null;
              _startDate = null;
              _endDate = null;
            });
          },
          child: const Text('Xóa bộ lọc'),
        ),
        ElevatedButton(
          onPressed: () {
            final filter = (_selectedType != null || _selectedStatus != null || _startDate != null || _endDate != null)
                ? TransactionFilterRequest(
                    type: _selectedType,
                    status: _selectedStatus,
                    startDate: _startDate?.toIso8601String(),
                    endDate: _endDate?.toIso8601String(),
                  )
                : null;
            
            widget.onApplyFilter(filter);
            Navigator.pop(context);
          },
          child: const Text('Áp dụng'),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, String? value, String? selectedValue, Function(String?) onSelected) {
    final isSelected = selectedValue == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) => onSelected(selected ? value : null),
    );
  }
}

class _TransactionDetailSheet extends StatelessWidget {
  final TransactionResponse transaction;
  final ScrollController scrollController;

  const _TransactionDetailSheet({
    required this.transaction,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final isCredit = transaction.isCredit;
    final color = isCredit ? Colors.green : Colors.red;
    final icon = _getTransactionIcon(transaction.type);
    
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar (fixed)
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Scrollable content
          Expanded(
            child: SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Header with icon and amount
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(icon, color: color, size: 30),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          Provider.of<PaymentProvider>(context, listen: false)
                              .getTransactionTypeDisplayName(transaction.type),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade800,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${isCredit ? '+' : '-'}${Provider.of<PaymentProvider>(context, listen: false).formatCurrency(transaction.amount)}',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: _getStatusColor(transaction.status).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            Provider.of<PaymentProvider>(context, listen: false)
                                .getTransactionStatusDisplayName(transaction.status),
                            style: TextStyle(
                              color: _getStatusColor(transaction.status),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Transaction details
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Chi tiết giao dịch',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        _buildDetailRow('Mã giao dịch', transaction.transactionId, isMonospace: true),
                        _buildDetailRow('Thời gian tạo', _formatDate(transaction.createdAt)),
                        
                        if (transaction.updatedAt != null)
                          _buildDetailRow('Cập nhật lần cuối', _formatDate(transaction.updatedAt!)),
                        
                        if (transaction.paymentMethod != null)
                          _buildDetailRow('Phương thức', transaction.paymentMethod!),
                        
                        if (transaction.description != null && transaction.description!.isNotEmpty)
                          _buildDetailRow('Mô tả', transaction.description!),
                        
                        if (transaction.vnpayTransactionId != null)
                          _buildDetailRow('Mã VNPay', transaction.vnpayTransactionId!, isMonospace: true),
                        
                        if (transaction.referenceId != null)
                          _buildDetailRow('Mã tham chiếu', transaction.referenceId!, isMonospace: true),
                        
                        // Metadata section
                        if (transaction.metadata != null && transaction.metadata!.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          const Divider(),
                          const SizedBox(height: 16),
                          const Text(
                            'Thông tin ngân hàng',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...transaction.metadata!.entries.map(
                            (entry) => _buildDetailRow(_formatMetadataKey(entry.key), entry.value),
                          ),
                        ],
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Close button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Đóng',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  
                  // Extra bottom padding for safe area
                  SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isMonospace = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 13,
                fontFamily: isMonospace ? 'monospace' : null,
                color: Colors.grey.shade800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getTransactionIcon(String type) {
    switch (type.toUpperCase()) {
      case 'TOPUP':
        return Icons.add_circle;
      case 'WITHDRAWAL':
        return Icons.remove_circle;
      case 'GIFT':
        return Icons.card_giftcard;
      case 'COMMISSION':
        return Icons.percent;
      default:
        return Icons.payment;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'COMPLETED':
        return Colors.green;
      case 'PENDING':
        return Colors.orange;
      case 'FAILED':
        return Colors.red;
      case 'CANCELLED':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  String _formatMetadataKey(String key) {
    switch (key) {
      case 'bankName':
        return 'Ngân hàng';
      case 'accountNumber':
        return 'Số tài khoản';
      case 'accountHolderName':
        return 'Chủ tài khoản';
      case 'bankCode':
        return 'Mã ngân hàng';
      default:
        return key;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
