import 'package:flutter/material.dart';
import 'theme.dart';
import 'package:fl_chart/fl_chart.dart';

class ExpenseChartPage extends StatelessWidget {
  final Map<String, double> expenseData; // name → amount

  const ExpenseChartPage({super.key, required this.expenseData});

  @override
  Widget build(BuildContext context) {
    final total = expenseData.values.fold(0.0, (a, b) => a + b);

    // 🔥 COMMON EMPTY STATE FOR ALL CHARTS
    if (expenseData.isEmpty || total == 0) {
      return Scaffold(
        resizeToAvoidBottomInset: false,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: const Text("Expense Overview"),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: BackButton(color: AppTheme.primaryColor),
        ),
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/bg flutter.jpg',
                fit: BoxFit.cover,
                color: Colors.black.withOpacity(0.3),
                colorBlendMode: BlendMode.darken,
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.pie_chart, size: 80, color: Colors.white70),
                  SizedBox(height: 20),
                  Text(
                    "No expenses added yet",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Add your first expense to view insights",
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // 🔥 SHOW CHARTS WHEN DATA EXISTS
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Expense Overview"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/bg flutter.jpg',
              fit: BoxFit.cover,
              color: Colors.black.withOpacity(0.3),
              colorBlendMode: BlendMode.darken,
            ),
          ),

          PageView(
            children: [
              _ChartScreen(
                title: "Category Split",
                description:
                    "This pie chart shows how your total expenses are divided based on percentage.",
                child: _DynamicPieChart(expenseData: expenseData),
              ),
              _ChartScreen(
                title: "Expense by Person",
                description:
                    "This bar chart compares how much each person/category spent.",
                child: _DynamicBarChart(expenseData: expenseData),
              ),
              _ChartScreen(
                title: "Category Weight",
                description:
                    "Each bubble represents the relative importance based on value.",
                child: _DynamicScatterChart(expenseData: expenseData),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

//
// -----------------------------------------------
// COMMON CHART SCREEN DECORATION
// -----------------------------------------------
//

class _ChartScreen extends StatelessWidget {
  final String title;
  final String description;
  final Widget child;

  const _ChartScreen({
    required this.title,
    required this.description,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 100, 16, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, color: Colors.white70),
          ),
          const SizedBox(height: 40),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white24),
              ),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

//
// -----------------------------------------------
// DYNAMIC PIE CHART
// -----------------------------------------------
//

class _DynamicPieChart extends StatelessWidget {
  final Map<String, double> expenseData;

  const _DynamicPieChart({required this.expenseData});

  @override
  Widget build(BuildContext context) {
    final total = expenseData.values.reduce((a, b) => a + b);

    final colors = [
      Colors.purple,
      Colors.orange,
      Colors.green,
      Colors.blue,
      Colors.teal,
      Colors.red,
      Colors.yellow,
    ];

    int index = 0;

    return PieChart(
      PieChartData(
        sectionsSpace: 3,
        centerSpaceRadius: 45,
        sections: expenseData.entries.map((entry) {
          final percent = (entry.value / total) * 100;

          return PieChartSectionData(
            color: colors[index++ % colors.length],
            value: percent,
            title: "${entry.key}\n${percent.toStringAsFixed(1)}%",
            radius: 60,
            titleStyle: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          );
        }).toList(),
      ),
    );
  }
}

//
// -----------------------------------------------
// DYNAMIC BAR CHART
// -----------------------------------------------
//

class _DynamicBarChart extends StatelessWidget {
  final Map<String, double> expenseData;

  const _DynamicBarChart({required this.expenseData});

  @override
  Widget build(BuildContext context) {
    final colors = [
      Colors.purple,
      Colors.orange,
      Colors.green,
      Colors.blue,
      Colors.teal,
      Colors.red,
      Colors.yellow,
    ];

    int index = 0;

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        barGroups: expenseData.entries.map((entry) {
          final x = index;
          final color = colors[index % colors.length];
          index++;

          return BarChartGroupData(
            x: x,
            barRods: [
              BarChartRodData(toY: entry.value, color: color, width: 20),
            ],
          );
        }).toList(),

        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, _) {
                if (value.toInt() >= 0 && value.toInt() < expenseData.length) {
                  return Text(
                    expenseData.keys.elementAt(value.toInt()),
                    style: const TextStyle(color: Colors.white),
                  );
                }
                return const Text("");
              },
            ),
          ),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),

        gridData: FlGridData(show: false),
        borderData: FlBorderData(show: false),
      ),
    );
  }
}

class _DynamicScatterChart extends StatelessWidget {
  final Map<String, double> expenseData;

  const _DynamicScatterChart({required this.expenseData});

  @override
  Widget build(BuildContext context) {
    final colors = [
      Colors.purple,
      Colors.orange,
      Colors.green,
      Colors.blue,
      Colors.teal,
      Colors.red,
    ];

    final entries = expenseData.entries.toList();
    final maxAmount = entries
        .map((e) => e.value)
        .reduce((a, b) => a > b ? a : b);

    return ScatterChart(
      ScatterChartData(
        scatterSpots: List.generate(entries.length, (i) {
          final amount = entries[i].value;
          final radius = (amount / maxAmount) * 30 + 10;

          return ScatterSpot(
            (i + 1) * 2,
            (i + 1).toDouble(),
            dotPainter: FlDotCirclePainter(
              radius: radius,
              color: colors[i % colors.length],
            ),
          );
        }),

        minX: 0,
        maxX: (entries.length + 1) * 2,
        minY: 0,
        maxY: entries.length + 2,

        gridData: FlGridData(show: false),
        borderData: FlBorderData(show: false),
      ),
    );
  }
}
