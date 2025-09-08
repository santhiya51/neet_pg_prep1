import 'package:flutter/material.dart';
import 'premium_checkout_page.dart';

class PremiumPage extends StatelessWidget {
  const PremiumPage({super.key});

  final List<Map<String, dynamic>> plans = const [
    {
      "title": "Monthly",
      "offerPrice": 199.0,
      "monthlyPrice": 199.0,
      "durationMonths": 1,
      "accounts": 1,
      "features": [
        "• 1 Premium account",
        "• Cancel anytime",
        "• Access to 75,000+ NEET PG MCQs",
        "• Monthly subscription",
      ],
    },
    {
      "title": "Quarterly",
      "offerPrice": 499.0,
      "monthlyPrice": 166.33,
      "durationMonths": 3,
      "accounts": 1,
      "features": [
        "• 1 Premium account",
        "• Cancel anytime",
        "• Access to 75,000+ NEET PG MCQs",
        "• Save 15% compared to monthly",
      ],
    },
    {
      "title": "Yearly",
      "offerPrice": 1799.0,
      "monthlyPrice": 149.92,
      "durationMonths": 12,
      "accounts": 1,
      "features": [
        "• 1 Premium account",
        "• Cancel anytime",
        "• Access to 75,000+ NEET PG MCQs",
        "• Save 25% compared to monthly",
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    final Color bgColor = const Color(0xFF181818);
    final Color cardColor = const Color(0xFF232323);
    final Color accentPink = const Color(0xFFEFB5B8);
    final Color accentGrey = Colors.grey.shade400;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text(
          "Premium Plans",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: bgColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: plans.map((plan) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Card(
                color: cardColor,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(22.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Plan Title
                      Row(
                        children: [
                          Icon(Icons.verified, color: accentPink, size: 26),
                          const SizedBox(width: 8),
                          Text(
                            plan['title'],
                            style: TextStyle(color: accentGrey, fontSize: 18),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      // Price
                      Text(
                        "₹${plan['offerPrice'].toStringAsFixed(0)}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Features
                      ...plan['features'].map<Widget>(
                        (feature) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3.5),
                          child: Text(
                            feature,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16.2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Go to Checkout Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accentPink,
                            foregroundColor: Colors.black87,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 17.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PremiumCheckoutPage(
                                  planName: plan['title'],
                                  offerPrice: plan['offerPrice'],
                                  monthlyPrice: plan['monthlyPrice'],
                                  durationMonths: plan['durationMonths'],
                                  accountCount: plan['accounts'],
                                ),
                              ),
                            );
                          },
                          child: Text("Subscribe"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
