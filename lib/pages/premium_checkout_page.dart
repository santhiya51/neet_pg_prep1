import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PremiumCheckoutPage extends StatefulWidget {
  final String planName;
  final double offerPrice;
  final double monthlyPrice;
  final int durationMonths;
  final int accountCount;

  const PremiumCheckoutPage({
    super.key,
    required this.planName,
    required this.offerPrice,
    required this.monthlyPrice,
    required this.durationMonths,
    required this.accountCount,
  });

  @override
  State<PremiumCheckoutPage> createState() => _PremiumCheckoutPageState();
}

class _PremiumCheckoutPageState extends State<PremiumCheckoutPage> {
  Razorpay? _razorpay;
  String selectedTab = "Spotify";

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay!.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay?.clear();
    super.dispose();
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    // Save subscription details in Firebase
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .collection("subscriptions")
          .doc(response.paymentId)
          .set({
            "planName": widget.planName,
            "amountPaid": widget.offerPrice,
            "durationMonths": widget.durationMonths,
            "accountCount": widget.accountCount,
            "paymentId": response.paymentId,
            "startDate": DateTime.now(),
            "endDate": DateTime(
              DateTime.now().year,
              DateTime.now().month + widget.durationMonths,
              DateTime.now().day,
            ),
          });
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Payment Success"),
        content: Text(
          "You have successfully subscribed to ${widget.planName}!\nPayment ID: ${response.paymentId}",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Payment Failed"),
        content: Text(
          "Payment failed. Code: ${response.code}\nMessage: ${response.message}",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("External Wallet Selected: ${response.walletName}"),
      ),
    );
  }

  void _openRazorpayCheckout() {
    var options = {
      'key': 'rzp_test_RDqcCeo7yrtTfZ', // Replace with your Razorpay test key
      'amount': (widget.offerPrice * 100).toInt(), // Amount in paise
      'name': 'NEET PG Prep Premium',
      'description': '${widget.planName} Plan Subscription',
      'prefill': {'contact': '', 'email': ''},
      'external': {
        'wallets': ['paytm', 'phonepe', 'gpay', 'bhim'],
      },
    };

    try {
      _razorpay!.open(options);
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final startDate = DateTime.now();
    final endDate = DateTime(
      startDate.year,
      startDate.month + widget.durationMonths,
      startDate.day,
    );

    return Scaffold(
      backgroundColor: const Color(0xFF181818),
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Checkout",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Go back to select plan
            },
            child: const Text(
              "Change plan",
              style: TextStyle(
                color: Colors.blueAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Plan Summary Card
            Card(
              color: const Color(0xFF232323),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.greenAccent,
                      child: const Icon(
                        Icons.music_note,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.planName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "${widget.accountCount} Premium account(s)",
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          "₹${widget.offerPrice.toStringAsFixed(0)}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "For ${widget.durationMonths} month(s)",
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Billing Timeline
            const Text(
              "Billing",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(
                Icons.fiber_manual_record,
                color: Colors.greenAccent,
                size: 14,
              ),
              title: Text(
                "${widget.durationMonths} months for ₹${widget.offerPrice.toStringAsFixed(0)}",
                style: const TextStyle(color: Colors.white70),
              ),
            ),
            ListTile(
              leading: const Icon(
                Icons.fiber_manual_record,
                color: Colors.greenAccent,
                size: 14,
              ),
              title: Text(
                "Starting ${endDate.day}/${endDate.month}/${endDate.year}: ₹${widget.monthlyPrice.toStringAsFixed(0)}/month",
                style: const TextStyle(color: Colors.white70),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Cancel anytime online. Terms apply.",
                style: TextStyle(color: Colors.white38, fontSize: 12),
              ),
            ),
            const SizedBox(height: 20),

            // Payment Section
            const Text(
              "Choose how to pay",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Card(
              color: const Color(0xFF232323),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Pay through with any supported payment method",
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      children: [
                        _paymentLogo("assets/bhim.jpg"),
                        _paymentLogo("assets/phonepe.jpg"),
                        _paymentLogo("assets/googlepay.jpg"),
                        _paymentLogo("assets/paytm.jpg"),
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white54),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Center(
                            child: Text(
                              "+18",
                              style: TextStyle(color: Colors.white70),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Pay Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _openRazorpayCheckout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.greenAccent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  "Pay ₹${widget.offerPrice.toStringAsFixed(0)}",
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paymentLogo(String assetPath) {
    return Image.asset(assetPath, width: 50, height: 50);
  }
}
