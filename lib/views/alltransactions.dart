import 'package:financetracker/views/add_transactions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/transaction/transaction_bloc.dart';
import '../model/transaction.dart';

class AllTransactionsPage extends StatefulWidget {
  const AllTransactionsPage({super.key});

  @override
  State<AllTransactionsPage> createState() => _AllTransactionsPageState();
}

class _AllTransactionsPageState extends State<AllTransactionsPage> with TickerProviderStateMixin {
  String selectedType = 'All';
  String selectedSort = 'Date';
  DateTimeRange? selectedDateRange;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  List<String> types = ['All', 'Income', 'Expense'];
  List<String> sortOptions = ['Date', 'Amount'];

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOut,
    ));
    _slideController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  List<TransactionModel> filterTransactions(List<TransactionModel> transactions) {
    List<TransactionModel> list = [...transactions];

    if (selectedType != 'All') {
      list = list.where((txn) => txn.type.toLowerCase() == selectedType.toLowerCase()).toList();
    }

    if (selectedDateRange != null) {
      list = list.where((txn) {
        return txn.date.isAfter(selectedDateRange!.start.subtract(const Duration(days: 1))) &&
            txn.date.isBefore(selectedDateRange!.end.add(const Duration(days: 1)));
      }).toList();
    }

    if (selectedSort == 'Date') {
      list.sort((a, b) => b.date.compareTo(a.date));
    } else {
      list.sort((a, b) => b.amount.compareTo(a.amount));
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildModernAppBar(),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              Color(0xFFF8FAFC),
              Colors.white,
            ],
          ),
        ),
        child: SlideTransition(
          position: _slideAnimation,
          child: BlocBuilder<TransactionBloc, TransactionState>(
            builder: (context, state) {
              if (state is TransactionLoading) {
                return Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
                    strokeWidth: 3,
                  ),
                );
              } else if (state is TransactionLoaded) {
                final filteredList = filterTransactions(state.transactions);
                return Column(
                  children: [

                    _buildFilterSection(),

                    // Transactions List
                    Expanded(
                      child: filteredList.isEmpty
                          ? _buildEmptyState()
                          : _buildTransactionsList(filteredList),
                    ),
                  ],
                );
              } else {
                return _buildEmptyState();
              }
            },
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildModernAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Color(0xFFE2E8F0)),
        ),
        child: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, color: Color(0xFF374151), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      title: Text(
        'All Transactions',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Color(0xFF0F172A),
          letterSpacing: -0.3,
        ),
      ),
      centerTitle: true,
      actions: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Color(0xFFE2E8F0)),
          ),
          child: IconButton(
            icon: Icon(Icons.more_vert_rounded, color: Color(0xFF374151), size: 20),
            onPressed: () {},
          ),
        ),
      ],
    );
  }

  Widget _buildFilterSection() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF64748B).withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date Range Filter
          InkWell(
            onTap: () async {
              final picked = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: ColorScheme.light(
                        primary: Color(0xFF10B981),
                        onPrimary: Colors.white,
                        surface: Colors.white,
                        onSurface: Color(0xFF374151),
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (picked != null) {
                setState(() {
                  selectedDateRange = picked;
                });
              }
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Color(0xFF10B981).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.calendar_today_rounded,
                      size: 18,
                      color: Color(0xFF10B981),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      selectedDateRange != null
                          ? '${_formatDate(selectedDateRange!.start)} → ${_formatDate(selectedDateRange!.end)}'
                          : 'Filter by Date Range',
                      style: TextStyle(
                        fontSize: 14,
                        color: selectedDateRange != null ? Color(0xFF0F172A) : Color(0xFF64748B),
                        fontWeight: selectedDateRange != null ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                  if (selectedDateRange != null)
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedDateRange = null;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Color(0xFFEF4444).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: Color(0xFFEF4444),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Type and Sort Filters
          Row(
            children: [
              Expanded(child: _buildModernDropdown('Type', selectedType, types, (val) {
                setState(() {
                  selectedType = val!;
                });
              })),
              const SizedBox(width: 12),
              Expanded(child: _buildModernDropdown('Sort by', selectedSort, sortOptions, (val) {
                setState(() {
                  selectedSort = val!;
                });
              })),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModernDropdown(String label, String value, List<String> items, Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Color(0xFF64748B),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Color(0xFFE2E8F0)),
          ),
          child: DropdownButtonFormField<String>(
            value: value,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            dropdownColor: Colors.white,
            icon: Icon(Icons.expand_more_rounded, color: Color(0xFF64748B)),
            items: items.map((item) {
              return DropdownMenuItem(
                value: item,
                child: Text(
                  item,
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF374151),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
  Widget _buildTransactionsList(List<TransactionModel> transactions) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 12),
            child: Text(
              '${transactions.length} Transaction${transactions.length != 1 ? 's' : ''}',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(bottom: 20),
              itemCount: transactions.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final txn = transactions[index];
                final isIncome = txn.type.toLowerCase() == 'income';

                return Dismissible(
                  key: ValueKey(txn.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                      alignment: Alignment.centerRight,
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      color: Colors.red,
                      child: Icon(Icons.delete, color: Colors.white, size: 28),
                  ),

                  confirmDismiss: (direction) async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text("Delete Transaction"),
                        content: Text("Are you sure want to delete this transaction?"),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: Text("Cancel"),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: Text(
                              "Delete",
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      final deletedTxn = txn;
                      context.read<TransactionBloc>().add(DeleteTransaction(txn.id!));

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Transaction deleted"),
                          duration: Duration(seconds: 5),
                          action: SnackBarAction(
                            label: "UNDO",
                            textColor: Colors.yellow,
                            onPressed: () {
                              context.read<TransactionBloc>().add(AddTransaction(deletedTxn));
                            },
                          ),
                        ),
                      );
                    }

                    return confirm;
                  },
                  onDismissed: (direction) {
                    context.read<TransactionBloc>().add(DeleteTransaction(txn.id!));
                  },

                  child: TweenAnimationBuilder<double>(
                    duration: Duration(milliseconds: 300 + (index * 50)),
                    tween: Tween(begin: 0.0, end: 1.0),
                    builder: (context, value, child) {
                      return Transform.translate(
                        offset: Offset(0, 20 * (1 - value)),
                        child: Opacity(
                          opacity: value,
                          child: _buildTransactionTile(txn, isIncome),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionTile(TransactionModel txn, bool isIncome) {
    return InkWell(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => AddTransactionScreen(existing: txn),
        ));
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isIncome
                ? Color(0xFF10B981).withOpacity(0.2)
                : Color(0xFFEF4444).withOpacity(0.2),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: (isIncome ? Color(0xFF10B981) : Color(0xFFEF4444)).withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: isIncome
                    ? Color(0xFF10B981).withOpacity(0.1)
                    : Color(0xFFEF4444).withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isIncome
                      ? Color(0xFF10B981).withOpacity(0.3)
                      : Color(0xFFEF4444).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Icon(
                isIncome ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                color: isIncome ? Color(0xFF10B981) : Color(0xFFEF4444),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    txn.category,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (txn.note.isNotEmpty) ...[
                        Flexible(
                          child: Text(
                            txn.note,
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          ' • ',
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 12,
                          ),
                        ),
                      ],
                      Text(
                        _formatDate(txn.date),
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${isIncome ? '+' : '-'} ₹${txn.amount.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: isIncome ? Color(0xFF10B981) : Color(0xFFEF4444),
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: isIncome
                        ? Color(0xFF10B981).withOpacity(0.1)
                        : Color(0xFFEF4444).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isIncome ? 'Income' : 'Expense',
                    style: TextStyle(
                      fontSize: 10,
                      color: isIncome ? Color(0xFF10B981) : Color(0xFFEF4444),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Color(0xFFE2E8F0)),
            ),
            child: Icon(
              Icons.receipt_long_rounded,
              size: 36,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'No Transactions Found',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your filters\nto see more results',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF64748B),
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}