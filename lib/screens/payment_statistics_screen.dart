import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/payment_provider.dart';
import '../models/payment_models.dart';

class PaymentStatisticsScreen extends StatefulWidget {
  const PaymentStatisticsScreen({Key? key}) : super(key: key);

  @override
  State<PaymentStatisticsScreen> createState() => _PaymentStatisticsScreenState();
}

class _PaymentStatisticsScreenState extends State<PaymentStatisticsScreen> {
  String _selectedPeriod = 'thisMonth';
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadStatistics();
    });
  }

  Future<void> _loadStatistics() async {
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    
    // Calculate date range based on selected period
    final now = DateTime.now();
    DateTime? startDate;
    DateTime? endDate;

    switch (_selectedPeriod) {
      case 'thisMonth':
        startDate = DateTime(now.year, now.month, 1);
        endDate = DateTime(now.year, now.month + 1, 0);
        break;
      case 'lastMonth':
        startDate = DateTime(now.year, now.month - 1, 1);
        endDate = DateTime(now.year, now.month, 0);
        break;
      case 'thisYear':
        startDate = DateTime(now.year, 1, 1);
        endDate = DateTime(now.year, 12, 31);
        break;
      case 'custom':
        startDate = _startDate;
        endDate = _endDate;
        break;
    }

    await paymentProvider.getPaymentStatistics(
      startDate: startDate,
      endDate: endDate,
    );
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );

    if (range != null) {
      setState(() {
        _selectedPeriod = 'custom';
        _startDate = range.start;
        _endDate = range.end;
      });
      _loadStatistics();
    }
  }

  String _getPeriodDisplayName() {
    switch (_selectedPeriod) {
      case 'thisMonth':
        return 'Tháng này';
      case 'lastMonth':
        return 'Tháng trước';
      case 'thisYear':
        return 'Năm này';
      case 'custom':
        if (_startDate != null && _endDate != null) {
          return '${_formatDate(_startDate!)} - ${_formatDate(_endDate!)}';
        }
        return 'Tùy chọn';
      default:
        return '';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thống kê thu chi'),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _selectedPeriod = value;
              });
              if (value != 'custom') {
                _loadStatistics();
              } else {
                _selectDateRange();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'thisMonth',
                child: Text('Tháng này'),
              ),
              const PopupMenuItem(
                value: 'lastMonth',
                child: Text('Tháng trước'),
              ),
              const PopupMenuItem(
                value: 'thisYear',
                child: Text('Năm này'),
              ),
              const PopupMenuItem(
                value: 'custom',
                child: Text('Tùy chọn...'),
              ),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _getPeriodDisplayName(),
                    style: const TextStyle(fontSize: 14),
                  ),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Consumer<PaymentProvider>(
        builder: (context, paymentProvider, child) {
          if (paymentProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final statistics = paymentProvider.statistics;
          if (statistics == null) {
            return const Center(
              child: Text('Không có dữ liệu thống kê'),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadStatistics,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary Cards
                  _buildSummaryCards(statistics),
                  const SizedBox(height: 24),

                  // Transaction Overview
                  _buildTransactionOverview(statistics),
                  const SizedBox(height: 24),

                  // Income by Type
                  if (statistics.incomeByType.isNotEmpty) ...[
                    _buildIncomeByType(statistics),
                    const SizedBox(height: 24),
                  ],

                  // Expense by Type
                  if (statistics.expenseByType.isNotEmpty) ...[
                    _buildExpenseByType(statistics),
                    const SizedBox(height: 24),
                  ],

                  // Daily Statistics
                  if (statistics.dailyStatistics.isNotEmpty) ...[
                    _buildDailyStatistics(statistics),
                    const SizedBox(height: 24),
                  ],

                  // Monthly Statistics
                  if (statistics.monthlyStatistics.isNotEmpty) ...[
                    _buildMonthlyStatistics(statistics),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCards(PaymentStatisticsResponse statistics) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                'Tổng thu',
                statistics.totalIncome,
                Colors.green,
                Icons.trending_up,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildSummaryCard(
                'Tổng chi',
                statistics.totalExpense,
                Colors.red,
                Icons.trending_down,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                'Thu nhập ròng',
                statistics.netIncome,
                statistics.netIncome >= 0 ? Colors.green : Colors.red,
                statistics.netIncome >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildSummaryCard(
                'Số giao dịch',
                statistics.totalTransactions.toDouble(),
                Colors.blue,
                Icons.receipt_long,
                isCount: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard(String title, double value, Color color, IconData icon, {bool isCount = false}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            isCount 
                ? value.toInt().toString()
                : Provider.of<PaymentProvider>(context, listen: false).formatCurrency(value),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionOverview(PaymentStatisticsResponse statistics) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tổng quan giao dịch',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildOverviewItem(
                  'Nạp tiền',
                  statistics.totalTopups,
                  Icons.add_circle,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildOverviewItem(
                  'Rút tiền',
                  statistics.totalWithdrawals,
                  Icons.remove_circle,
                  Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildOverviewItem(
            'Trung bình mỗi giao dịch',
            null,
            Icons.calculate,
            Colors.blue,
            value: Provider.of<PaymentProvider>(context, listen: false)
                .formatCurrency(statistics.averageTransactionAmount),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewItem(String title, int? count, IconData icon, Color color, {String? value}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value ?? count?.toString() ?? '0',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIncomeByType(PaymentStatisticsResponse statistics) {
    return _buildTypeBreakdown(
      'Thu nhập theo loại',
      statistics.incomeByType,
      Colors.green,
    );
  }

  Widget _buildExpenseByType(PaymentStatisticsResponse statistics) {
    return _buildTypeBreakdown(
      'Chi tiêu theo loại',
      statistics.expenseByType,
      Colors.red,
    );
  }

  Widget _buildTypeBreakdown(String title, Map<String, double> data, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 16),
          ...data.entries.map((entry) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  Provider.of<PaymentProvider>(context, listen: false)
                      .getTransactionTypeDisplayName(entry.key),
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  Provider.of<PaymentProvider>(context, listen: false)
                      .formatCurrency(entry.value),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildDailyStatistics(PaymentStatisticsResponse statistics) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thống kê theo ngày',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: statistics.dailyStatistics.length,
              itemBuilder: (context, index) {
                final daily = statistics.dailyStatistics[index];
                return Container(
                  width: 120,
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${daily.date.day}/${daily.date.month}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildDailyItem('Thu', daily.income, Colors.green),
                      _buildDailyItem('Chi', daily.expense, Colors.red),
                      _buildDailyItem('GD', daily.transactionCount.toDouble(), Colors.blue, isCount: true),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyItem(String label, double value, Color color, {bool isCount = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade600,
            ),
          ),
          Text(
            isCount 
                ? value.toInt().toString()
                : '${(value / 1000).toStringAsFixed(0)}K',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyStatistics(PaymentStatisticsResponse statistics) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thống kê theo tháng',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...statistics.monthlyStatistics.map((monthly) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'Tháng ${monthly.month}/${monthly.year}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Thu: ${Provider.of<PaymentProvider>(context, listen: false).formatCurrency(monthly.income)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.green,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        'Chi: ${Provider.of<PaymentProvider>(context, listen: false).formatCurrency(monthly.expense)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        'GD: ${monthly.transactionCount}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.blue,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}
