import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:splitsmart/theme.dart';
import 'Expence.dart';
import 'settleup.dart';
import 'expensechatpage.dart';

class Groups extends StatefulWidget {
  final String groupId; // 🔴 REQUIRED
  final String grpname;
  final IconData icon;
  final List<String> members;

  const Groups({
    super.key,
    required this.groupId,
    required this.grpname,
    required this.icon,
    required this.members,
  });

  @override
  State<Groups> createState() => _GroupsState();
}

class _GroupsState extends State<Groups> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Map<String, double> buildExpenseData(List<Map<String, dynamic>> expenses) {
    final Map<String, double> data = {};

    for (var e in expenses) {
      final title = e['title'] ?? 'Unknown';
      final amount = (e['amount'] ?? 0).toDouble();

      data[title] = (data[title] ?? 0) + amount;
    }

    return data;
  }

  // ---------------- BALANCE LOGIC ----------------
  Map<String, double> calculateBalances(List<Map<String, dynamic>> expenses) {
    Map<String, double> paid = {};
    Map<String, double> net = {};

    for (var m in widget.members) {
      paid[m] = 0;
      net[m] = 0;
    }

    double total = 0;

    for (var e in expenses) {
      final amount = (e['amount'] ?? 0).toDouble();
      total += amount;
      final payer = e['paidBy'];

      if (paid.containsKey(payer)) {
        paid[payer] = paid[payer]! + amount;
      }
    }

    if (total == 0) return net;

    final share = total / widget.members.length;

    for (var m in widget.members) {
      net[m] = (paid[m] ?? 0) - share;
    }

    return net;
  }

  List<Map<String, dynamic>> generateBalanceData(
    List<Map<String, dynamic>> expenses,
  ) {
    final net = calculateBalances(expenses);
    List<String> owes = [];
    List<String> gets = [];

    net.forEach((k, v) {
      if (v < 0) owes.add(k);
      if (v > 0) gets.add(k);
    });

    List<Map<String, dynamic>> results = [];
    final temp = Map<String, double>.from(net);

    int i = 0, j = 0;
    while (i < owes.length && j < gets.length) {
      final o = owes[i];
      final g = gets[j];

      double settle = (-temp[o]!).clamp(0, temp[g]!);
      settle = double.parse(settle.toStringAsFixed(2));

      if (settle > 0) {
        results.add({
          'text': "$o owes Rs ${settle.toStringAsFixed(0)} to $g",
          'payer': o,
          'receiver': g,
          'amount': settle,
        });

        temp[o] = temp[o]! + settle;
        temp[g] = temp[g]! - settle;
      }

      if (temp[o]!.abs() < 0.01) i++;
      if (temp[g]!.abs() < 0.01) j++;
    }

    if (results.isEmpty) {
      results.add({
        'text': "No balance to show.",
        'payer': null,
        'receiver': null,
        'amount': 0,
      });
    }

    return results;
  }

  // ---------------- ADD / EDIT ----------------
  Future<void> _addExpense() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ExpenseModern(members: widget.members, groupId: widget.groupId),
      ),
    );
  }

  Future<void> _editExpense(
    String expenseId,
    Map<String, dynamic> expense,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExpenseModern(
          members: widget.members,
          groupId: widget.groupId,
          expenseId: expenseId,
          expenseToEdit: expense,
          isEditing: true,
        ),
      ),
    );
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(color: AppTheme.primaryColor),
        title: Text(
          widget.grpname,
          style: TextStyle(
            color: AppTheme.primaryColor,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/bg flutter.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          StreamBuilder<QuerySnapshot>(
            stream: firestore
                .collection('groups')
                .doc(widget.groupId)
                .collection('expenses')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snapshot.data!.docs;
              final expenses = docs
                  .map((d) => {...d.data() as Map<String, dynamic>, 'id': d.id})
                  .toList();

              final balanceData = generateBalanceData(expenses);

              return LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          16,
                          MediaQuery.of(context).padding.top + 80,
                          16,
                          20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ---------------- EXPENSES ----------------
                            _card(
                              title: "Expenses",
                              buttonText: "Add Expense",
                              onPressed: _addExpense,
                              children: expenses.isEmpty
                                  ? [const Text("No expenses added yet.")]
                                  : expenses.map<Widget>((e) {
                                      return ListTile(
                                        title: Text(e['title']),
                                        subtitle: Text(
                                          "Rs ${e['amount']} • Paid by ${e['paidBy']}",
                                        ),
                                        trailing: IconButton(
                                          icon: const Icon(Icons.edit),
                                          onPressed: () =>
                                              _editExpense(e['id'], e),
                                        ),
                                      );
                                    }).toList(),
                            ),

                            const SizedBox(height: 25),

                            // ---------------- BALANCE ----------------
                            _card(
                              title: "Balance",
                              buttonText: "Settle Up",
                              onPressed: balanceData.first['payer'] == null
                                  ? null
                                  : () {
                                      final b = balanceData.first;
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => Settleup(
                                            payerName: b['payer'],
                                            receiverName: b['receiver'],
                                            amount: b['amount'],
                                          ),
                                        ),
                                      );
                                    },
                              children: balanceData.map<Widget>((b) {
                                return Text(b['text']);
                              }).toList(),
                            ),

                            const SizedBox(height: 40),

                            Center(
                              child: ElevatedButton(
                                child: const Text("Charts"),
                                onPressed: () {
                                  final chartData = buildExpenseData(expenses);

                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ExpenseChartPage(
                                        expenseData: chartData,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _card({
    required String title,
    required List<Widget> children,
    required String buttonText,
    required VoidCallback? onPressed,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            ...children,
            const SizedBox(height: 15),
            Center(
              child: ElevatedButton(
                onPressed: onPressed,
                child: Text(buttonText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
