import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/transaction/transaction_bloc.dart';
import '../model/transaction.dart';

class Analytics extends StatefulWidget {
  const Analytics({super.key});

  @override
  State<Analytics> createState() => _AnalyticsState();
}

class _AnalyticsState extends State<Analytics> {
  int selectedTab = 0;
  final List<String> tabs = ["Weekly", "Monthly", "Yearly"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Color(0xFFF8FAFC),
        title: Center(
          child: Text(
            'Statistics',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 28,color: Colors.black),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTabs(),
            const SizedBox(height: 20),
            Expanded(
              child: BlocBuilder<TransactionBloc, TransactionState>(
                builder: (context, state) {
                  if (state is TransactionLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is TransactionLoaded) {
                    final groupedData =
                    _generateChartData(state.transactions, selectedTab);

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildBarChart(groupedData),
                        const SizedBox(height: 20),
                        const Text(
                          "Transactions",
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: ListView(
                            children: state.transactions.map((txn) {
                              return _buildTransactionTile(
                                txn.type.toLowerCase() == 'income'
                                    ? Icons.attach_money
                                    : Icons.shopping_cart,
                                txn.type.toLowerCase() == 'income'
                                    ? Colors.green
                                    : Colors.red,
                                txn.category,
                                txn.note,
                                txn.amount,
                                DateFormat('dd MMM').format(txn.date),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    );
                  }
                  return const Center(child: Text('No data available'));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Tab Bar
  Widget _buildTabs() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(tabs.length, (index) {
        bool isSelected = selectedTab == index;
        return GestureDetector(
          onTap: () => setState(() => selectedTab = index),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? Colors.grey[300] : Colors.grey[200],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              tabs[index],
              style: TextStyle(
                color: Colors.black,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        );
      }),
    );
  }

  // Group transactions for chart
  Map<int, Map<String, double>> _generateChartData(
      List<TransactionModel> txns, int tab) {
    final data = <int, Map<String, double>>{};

    for (var txn in txns) {
      int key;
      if (tab == 0) {
        // Weekly - group by weekday
        key = txn.date.weekday;
      } else if (tab == 1) {
        // Monthly - group by day of month
        key = txn.date.day;
      } else {
        // Yearly - group by month number
        key = txn.date.month;
      }

      data.putIfAbsent(key, () => {"income": 0, "expense": 0});
      if (txn.type.toLowerCase() == "income") {
        data[key]!["income"] = (data[key]!["income"] ?? 0) + txn.amount;
      } else {
        data[key]!["expense"] = (data[key]!["expense"] ?? 0) + txn.amount;
      }
    }

    return data;
  }

  // Build chart
  Widget _buildBarChart(Map<int, Map<String, double>> groupedData) {
    final barGroups = groupedData.entries.map((entry) {
      return BarChartGroupData(
        x: entry.key,
        barRods: [
          BarChartRodData(
              toY: entry.value["income"] ?? 0,
              color: Colors.green,
              width: 8),
          BarChartRodData(
              toY: entry.value["expense"] ?? 0,
              color: Colors.red,
              width: 8),
        ],
        barsSpace: 4,
      );
    }).toList();

    return AspectRatio(
      aspectRatio: 1.7,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: _getMaxY(groupedData),
          barGroups: barGroups,
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  return Text("₹${value.toInt()}");
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (selectedTab == 0) {
                    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                    return Text(days[(value.toInt() - 1) % 7]);
                  } else if (selectedTab == 1) {
                    return Text(value.toInt().toString());
                  } else {
                    const months = [
                      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
                    ];
                    return Text(months[(value.toInt() - 1) % 12]);
                  }
                },
              ),
            ),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(show: false),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }

  double _getMaxY(Map<int, Map<String, double>> groupedData) {
    double maxY = 0;
    for (var values in groupedData.values) {
      maxY = [
        maxY,
        (values["income"] ?? 0),
        (values["expense"] ?? 0)
      ].reduce((a, b) => a > b ? a : b);
    }
    return maxY + 10; // Add padding
  }

  // Transaction tile
  Widget _buildTransactionTile(IconData icon, Color color, String title,
      String subtitle, double amount, String date) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.1),
        child: Icon(icon, color: color),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "${amount > 0 ? '+' : '-'}₹${amount.abs()}",
            style: TextStyle(
              color: amount > 0 ? Colors.green : Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(date, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }
}
