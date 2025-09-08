import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'quiz_page.dart';
import 'review1_page.dart';

class QuizOptionsPage extends StatelessWidget {
  final String subject;
  final String topic;

  const QuizOptionsPage({
    super.key,
    required this.subject,
    required this.topic,
  });

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text("$subject - $topic"),
        backgroundColor: Colors.purpleAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Already answered
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: () async {
                if (user == null) return;

                final docId = "$subject-$topic";
                final doc = await FirebaseFirestore.instance
                    .collection("users")
                    .doc(user.uid)
                    .collection("quizzes")
                    .doc(docId)
                    .get();

                if (doc.exists) {
                  final data = doc.data()!;
                  final answers = List<Map<String, dynamic>>.from(
                    data["answers"] ?? [],
                  );

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReviewPage(
                        questions: answers,
                        score: data["score"] ?? 0,
                        total: data["total"] ?? answers.length,
                        subject: subject,
                        topic: topic,
                      ),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("No answered quiz found.")),
                  );
                }
              },
              child: const Text(
                "📖 Already Answered Questions",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 20),

            // New Quiz Section
            const Text(
              "New Quiz",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _quizOptionButton(
                  context,
                  "Easy",
                  Colors.green,
                  subject,
                  topic,
                ),
                _quizOptionButton(
                  context,
                  "Medium",
                  Colors.orange,
                  subject,
                  topic,
                ),
                _quizOptionButton(context, "Hard", Colors.red, subject, topic),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _quizOptionButton(
    BuildContext context,
    String level,
    Color color,
    String subject,
    String topic,
  ) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
      ),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                QuizPage(subject: subject, topic: topic, difficulty: level),
          ),
        );
      },
      child: Text(
        "$level Quiz",
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }
}
