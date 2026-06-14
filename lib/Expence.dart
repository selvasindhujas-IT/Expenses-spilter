import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:splitsmart/theme.dart';

class ExpenseModern extends StatefulWidget {
  final List<String> members;
  final String groupId;
  final String? expenseId; // only for edit
  final Map<String, dynamic>? expenseToEdit;
  final bool isEditing;

  const ExpenseModern({
    super.key,
    required this.members,
    required this.groupId,
    this.expenseId,
    this.expenseToEdit,
    this.isEditing = false,
  });

  @override
  State<ExpenseModern> createState() => _ExpenseModernState();
}

class _ExpenseModernState extends State<ExpenseModern> {
  String? paidBy;
  String? paymentType;
  final List<String> selectedMembers = [];

  final TextEditingController titleController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  final List<String> paymentTypes = ['Fully Paid', 'Split Among Members'];

  // ---------- FIREBASE METHODS ----------
  Future<void> addExpenseToFirebase(
    String groupId,
    Map<String, dynamic> expenseData,
  ) async {
    await firestore
        .collection('groups')
        .doc(groupId)
        .collection('expenses')
        .add({
          'title': expenseData['title'],
          'amount': double.parse(expenseData['amount']),
          'paidBy': expenseData['paidBy'],
          'paymentType': expenseData['paymentType'],
          'splitWith': expenseData['splitWith'],
          'createdAt': FieldValue.serverTimestamp(),
        });
  }

  Future<void> updateExpenseInFirebase(
    String groupId,
    String expenseId,
    Map<String, dynamic> expenseData,
  ) async {
    await firestore
        .collection('groups')
        .doc(groupId)
        .collection('expenses')
        .doc(expenseId)
        .update({
          'title': expenseData['title'],
          'amount': double.parse(expenseData['amount']),
          'paidBy': expenseData['paidBy'],
          'paymentType': expenseData['paymentType'],
          'splitWith': expenseData['splitWith'],
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }

  // ---------- INIT ----------
  @override
  void initState() {
    super.initState();

    if (widget.isEditing && widget.expenseToEdit != null) {
      final e = widget.expenseToEdit!;
      titleController.text = e['title'] ?? '';
      amountController.text = e['amount'].toString();
      paidBy = e['paidBy'];
      paymentType = e['paymentType'];

      if (e['splitWith'] is List) {
        selectedMembers.addAll(
          (e['splitWith'] as List).map((e) => e.toString()),
        );
      }
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    super.dispose();
  }

  // ---------- UI ----------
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
          widget.isEditing ? "Edit Expense" : "Add Expense",
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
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

          // CONTENT
          LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      MediaQuery.of(context).padding.top + 90,
                      20,
                      30,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        _inputCard(),
                        const SizedBox(height: 20),
                        _paymentCard(),
                        const SizedBox(height: 20),
                        if (paymentType == 'Split Among Members') _splitCard(),
                        const SizedBox(height: 35),
                        _saveButton(),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ---------- WIDGETS ----------
  Widget _inputCard() {
    return _card(
      Column(
        children: [
          TextField(
            controller: titleController,
            decoration: const InputDecoration(
              labelText: "Expense Title",
              prefixIcon: Icon(Icons.receipt_long),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: "Total Amount (₹)",
              prefixIcon: Icon(Icons.currency_rupee),
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentCard() {
    return _card(
      Column(
        children: [
          DropdownButtonFormField<String>(
            value: paidBy,
            decoration: const InputDecoration(
              labelText: "Who Paid?",
              prefixIcon: Icon(Icons.person),
            ),
            items: widget.members
                .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                .toList(),
            onChanged: (v) => setState(() => paidBy = v),
          ),
          const SizedBox(height: 15),
          DropdownButtonFormField<String>(
            value: paymentType,
            decoration: const InputDecoration(
              labelText: "Payment Type",
              prefixIcon: Icon(Icons.account_balance_wallet),
            ),
            items: paymentTypes
                .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                .toList(),
            onChanged: (v) => setState(() => paymentType = v),
          ),
        ],
      ),
    );
  }

  Widget _splitCard() {
    return _card(
      Wrap(
        spacing: 10,
        children: widget.members.map((m) {
          final selected = selectedMembers.contains(m);
          return ChoiceChip(
            label: Text(m),
            selected: selected,
            onSelected: widget.isEditing
                ? null
                : (s) {
                    setState(() {
                      s ? selectedMembers.add(m) : selectedMembers.remove(m);
                    });
                  },
          );
        }).toList(),
      ),
    );
  }

  Widget _saveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: const Icon(Icons.save),
        label: Text(widget.isEditing ? "Save Changes" : "Save Expense"),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.accentColor,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onPressed: () async {
          if (titleController.text.isEmpty ||
              amountController.text.isEmpty ||
              paidBy == null ||
              paymentType == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Fill all required fields")),
            );
            return;
          }

          if (paymentType == 'Split Among Members' && selectedMembers.isEmpty) {
            selectedMembers.addAll(widget.members);
          }

          final expenseData = {
            'title': titleController.text.trim(),
            'amount': amountController.text.trim(),
            'paidBy': paidBy,
            'paymentType': paymentType,
            'splitWith': selectedMembers,
          };

          try {
            if (widget.isEditing && widget.expenseId != null) {
              await updateExpenseInFirebase(
                widget.groupId,
                widget.expenseId!,
                expenseData,
              );
            } else {
              await addExpenseToFirebase(widget.groupId, expenseData);
            }

            Navigator.pop(context, true);
          } catch (e) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text("Error: $e")));
          }
        },
      ),
    );
  }

  Widget _card(Widget child) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }
}
