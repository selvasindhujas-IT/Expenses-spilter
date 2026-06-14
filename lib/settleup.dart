// import 'package:splitsmart/theme.dart';
// import 'package:flutter/material.dart';
// import 'package:share_plus/share_plus.dart';
// import 'package:upi_india/upi_india.dart';

// class Settleup extends StatefulWidget {
//   final String payerName;
//   final String receiverName;
//   final double amount;

//   const Settleup({
//     super.key,
//     required this.payerName,
//     required this.receiverName,
//     required this.amount,
//   });

//   @override
//   State<Settleup> createState() => _SettleupState();
// }

// final UpiIndia _upiIndia = UpiIndia();

// class _SettleupState extends State<Settleup> {
//   bool showPaymentOptions = false;

//   void shareReminder() {
//     final message =
//         "${widget.payerName} owes Rs.${widget.amount} to ${widget.receiverName}. Please pay soon 🙂";
//     Share.share(message);
//   }

//   List<UpiApp> apps = [];

//   @override
//   void initState() {
//     super.initState();
//     checkInstalledUpiApps();
//   }

//   void checkInstalledUpiApps() async {
//     apps = await _upiIndia.getAllUpiApps(mandatoryTransactionId: false);
//     setState(() {});
//   }

//   Future<void> startUpiPayment(UpiApp app) async {
//     try {
//       final response = await _upiIndia.startTransaction(
//         app: app,
//         receiverUpiId: "selvasindhuja1245@oksbi", // 🔴 replace with real UPI ID
//         receiverName: widget.receiverName,
//         transactionRefId: DateTime.now().millisecondsSinceEpoch.toString(),
//         transactionNote: "Settle up payment",
//         amount: widget.amount,
//       );

//       if (response.status == UpiPaymentStatus.SUCCESS) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(const SnackBar(content: Text("Payment Successful 🎉")));
//       } else {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text("Payment ${response.status}")));
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text("Payment failed: $e")));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppTheme.backgroundColor,
//       body: Container(
//         width: double.infinity,
//         height: double.infinity,
//         decoration: const BoxDecoration(
//           image: DecorationImage(
//             image: AssetImage('assets/bg flutter.jpg'),
//             fit: BoxFit.cover,
//           ),
//         ),
//         child: SafeArea(
//           child: SingleChildScrollView(
//             child: Column(
//               children: [
//                 Padding(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 12,
//                     vertical: 8,
//                   ),
//                   child: Row(
//                     children: [
//                       IconButton(
//                         icon: const Icon(
//                           Icons.arrow_back,
//                           color: Colors.white,
//                           size: 28,
//                         ),
//                         onPressed: () {
//                           Navigator.pop(context);
//                         },
//                       ),
//                       const SizedBox(width: 10),
//                       Text(
//                         "Settle Up",
//                         style: TextStyle(
//                           color: AppTheme.primaryColor,
//                           fontSize: 24,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),

//                 const SizedBox(height: 100),

//                 // 💸 Payment Info
//                 Text(
//                   "You are paying Rs:${widget.amount} to ${widget.receiverName}",
//                   style: TextStyle(
//                     fontSize: 18,
//                     color: AppTheme.mutedText,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),

//                 const SizedBox(height: 30),

//                 // ▼ Select Payment Method ▼
//                 TextButton(
//                   onPressed: () {
//                     setState(() {
//                       showPaymentOptions = !showPaymentOptions;
//                     });
//                   },
//                   child: Text(
//                     showPaymentOptions
//                         ? "▲ Hide Payment Methods ▲"
//                         : "▼ Select Payment Method ▼",
//                     style: TextStyle(
//                       color: AppTheme.primaryColor,
//                       fontSize: 16,
//                     ),
//                   ),
//                 ),

//                 // 🏦 Payment Options Animated Container
//                 AnimatedContainer(
//                   duration: const Duration(milliseconds: 400),
//                   curve: Curves.easeInOut,
//                   height: showPaymentOptions ? 160 : 0,
//                   width: showPaymentOptions ? 300 : 0,
//                   child: SingleChildScrollView(
//                     child: Container(
//                       decoration: BoxDecoration(
//                         color: AppTheme.primaryColor,
//                         borderRadius: BorderRadius.circular(12),
//                         border: Border.all(color: AppTheme.textDark, width: 2),
//                       ),
//                       padding: const EdgeInsets.all(16),
//                       child: Column(
//                         children: apps.map((app) {
//                           return TextButton.icon(
//                             onPressed: () => startUpiPayment(app),
//                             icon: Icon(
//                               Icons.payment,
//                               color: AppTheme.textLight,
//                             ),
//                             label: Text(
//                               app.name,
//                               style: TextStyle(color: Colors.white),
//                             ),
//                           );
//                         }).toList(),
//                       ),
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 50),

//                 // 🔔 Remind Button (Native Share)
//                 ElevatedButton.icon(
//                   onPressed: shareReminder,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppTheme.primaryColor,
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 25,
//                       vertical: 14,
//                     ),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                   icon: const Icon(
//                     Icons.notifications_active,
//                     color: Colors.white,
//                   ),
//                   label: const Text(
//                     "Remind",
//                     style: TextStyle(color: Colors.white, fontSize: 16),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:splitsmart/theme.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class Settleup extends StatefulWidget {
  final String payerName;
  final String receiverName;
  final double amount;

  const Settleup({
    super.key,
    required this.payerName,
    required this.receiverName,
    required this.amount,
  });

  @override
  State<Settleup> createState() => _SettleupState();
}

class _SettleupState extends State<Settleup> {
  bool showPaymentOptions = false;

  void shareReminder() {
    final message =
        "${widget.payerName} owes Rs.${widget.amount} to ${widget.receiverName}. Please pay soon 🙂";
    Share.share(message);
  }

  // ✅ Dummy payment apps (UI only)
  final List<String> apps = ["Google Pay", "PhonePe", "Paytm", "Amazon Pay"];

  // ✅ Fake payment function
  void startPayment(String appName) async {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Opening $appName...")));

    await Future.delayed(const Duration(seconds: 2));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Payment Successful via $appName 🎉")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(leading: BackButton(color: AppTheme.primaryColor)),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/bg flutter.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 28,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                      const SizedBox(width: 10),
                      Text(
                        "Settle Up",
                        style: TextStyle(
                          color: AppTheme.primaryColor,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 100),

                // 💸 Payment Info
                Text(
                  "You are paying Rs:${widget.amount} to ${widget.receiverName}",
                  style: TextStyle(
                    fontSize: 18,
                    color: AppTheme.mutedText,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 30),

                // ▼ Select Payment Method ▼
                TextButton(
                  onPressed: () {
                    setState(() {
                      showPaymentOptions = !showPaymentOptions;
                    });
                  },
                  child: Text(
                    showPaymentOptions
                        ? "▲ Hide Payment Methods ▲"
                        : "▼ Select Payment Method ▼",
                    style: TextStyle(
                      color: AppTheme.primaryColor,
                      fontSize: 16,
                    ),
                  ),
                ),

                // 🏦 Payment Options Animated Container
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                  height: showPaymentOptions ? 160 : 0,
                  width: showPaymentOptions ? 300 : 0,
                  child: SingleChildScrollView(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.textDark, width: 2),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: apps.map((app) {
                          return TextButton.icon(
                            onPressed: () => startPayment(app),
                            icon: Icon(
                              Icons.payment,
                              color: AppTheme.textLight,
                            ),
                            label: Text(
                              app,
                              style: const TextStyle(color: Colors.white),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 50),

                // 🔔 Remind Button
                ElevatedButton.icon(
                  onPressed: shareReminder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 25,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(
                    Icons.notifications_active,
                    color: Colors.white,
                  ),
                  label: const Text(
                    "Remind",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
