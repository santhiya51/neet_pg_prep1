import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'review_page.dart';

class QuizPage extends StatefulWidget {
  final String subject;
  final String topic;
  final String difficulty; // 👈 added

  const QuizPage({
    Key? key,
    required this.subject,
    required this.topic,
    this.difficulty = "Easy", // 👈 default if not passed
  }) : super(key: key);

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  final User? user = FirebaseAuth.instance.currentUser;

  // For now still static — later you can load based on difficulty
  List<Map<String, dynamic>> questions = [
    {
      "question": "What is the normal human body temperature?",
      "options": ["36°C", "37°C", "38°C", "39°C"],
      "correct": "37°C",
      "selected": null,
      "explanation": "Normal human body temperature is around 37°C.",
    },
    {
      "question": "Which vitamin is essential for blood clotting?",
      "options": ["Vitamin A", "Vitamin D", "Vitamin K", "Vitamin C"],
      "correct": "Vitamin K",
      "selected": null,
      "explanation": "Vitamin K is required for synthesizing clotting factors.",
    },
    {
      "question": "What is the main function of red blood cells?",
      "options": [
        "Transport oxygen",
        "Fight infections",
        "Carry hormones",
        "Produce enzymes",
      ],
      "correct": "Transport oxygen",
      "selected": null,
      "explanation": "RBCs carry oxygen from lungs to tissues.",
    },
  ];

  void submitQuiz() async {
    bool allAnswered = questions.every((q) => q['selected'] != null);
    if (!allAnswered) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please answer all questions.")),
      );
      return;
    }

    int score = questions.where((q) => q['selected'] == q['correct']).length;

    if (user != null) {
      final docId = "${widget.subject}-${widget.topic}-${widget.difficulty}";
      final quizRef = FirebaseFirestore.instance
          .collection("users")
          .doc(user!.uid)
          .collection("quizzes")
          .doc(docId);

      await quizRef.set({
        "subject": widget.subject,
        "topic": widget.topic,
        "difficulty": widget.difficulty, // 👈 save difficulty
        "score": score,
        "total": questions.length,
        "timestamp": Timestamp.now(),
        "answers": questions.map((q) {
          return {
            "question": q['question'],
            "selected": q['selected'],
            "correct": q['correct'],
            "explanation": q['explanation'],
          };
        }).toList(),
      });
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ReviewPage(
          questions: questions,
          score: score,
          total: questions.length,
          subject: widget.subject,
          topic: widget.topic,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          "${widget.subject} - ${widget.topic} (${widget.difficulty})", // 👈 show difficulty
        ),
        backgroundColor: const Color.fromARGB(255, 156, 135, 247),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: questions.length,
              itemBuilder: (context, index) {
                final q = questions[index];
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  color: Colors.grey.shade900,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Q${index + 1}: ${q['question']}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...q['options'].map<Widget>((opt) {
                          bool isSelected = q['selected'] == opt;
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                q['selected'] = opt;
                              });
                            },
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color.fromARGB(255, 168, 139, 247)
                                    : Colors.grey.shade800,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.greenAccent
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Text(
                                opt,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.greenAccent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: submitQuiz,
              child: const Text(
                "Submit Quiz",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
