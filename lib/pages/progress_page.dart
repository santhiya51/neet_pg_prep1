import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  final User? user = FirebaseAuth.instance.currentUser;
  Map<String, List<String>> allSubjectsMap = {};
  Map<String, List<double>> subjectScores = {};
  Map<String, Map<String, List<double>>> topicWiseScores = {};
  String selectedSubject = "";

  @override
  void initState() {
    super.initState();
    _loadProgressData();
  }

  Future<void> _loadProgressData() async {
    if (user == null) return;

    final subjectsSnapshot = await FirebaseFirestore.instance
        .collection("subjects")
        .get();
    final Map<String, List<String>> allSubjects = {};
    for (var doc in subjectsSnapshot.docs) {
      final data = doc.data();
      final subjectName = doc.id;
      final topics = List<String>.from(data["topics"] ?? []);
      allSubjects[subjectName] = topics;
    }

    final quizSnapshot = await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .collection("quizzes")
        .get();

    final Map<String, List<double>> tempSubjectScores = {};
    final Map<String, Map<String, List<double>>> tempTopicScores = {};
    for (var doc in quizSnapshot.docs) {
      final data = doc.data();
      final String subject = (data["subject"] ?? "").toString();
      final String topic = (data["topic"] ?? "").toString();
      final double score = (data["score"] ?? 0).toDouble();
      final double total = (data["total"] ?? 1).toDouble();
      final double percent = (score / total) * 100;

      tempSubjectScores.putIfAbsent(subject, () => []);
      tempSubjectScores[subject]!.add(percent);

      tempTopicScores.putIfAbsent(subject, () => {});
      tempTopicScores[subject]!.putIfAbsent(topic, () => []);
      tempTopicScores[subject]![topic]!.add(percent);
    }

    for (final subject in allSubjects.keys) {
      tempSubjectScores.putIfAbsent(subject, () => []);
      tempTopicScores.putIfAbsent(subject, () => {});
      for (final topic in allSubjects[subject]!) {
        tempTopicScores[subject]!.putIfAbsent(topic, () => []);
      }
    }

    setState(() {
      allSubjectsMap = allSubjects;
      subjectScores = tempSubjectScores;
      topicWiseScores = tempTopicScores;
      if (selectedSubject.isEmpty && allSubjectsMap.isNotEmpty) {
        selectedSubject = allSubjectsMap.keys.first;
      }
    });
  }

  double getOverallAverage() {
    final allValues = subjectScores.values.expand((e) => e).toList();
    if (allValues.isEmpty) return 0.0;
    return (allValues.reduce((a, b) => a + b) / allValues.length).toDouble();
  }

  /// Pie chart with legend and %
  Widget _pieChartWithLegend(
    List<String> labels,
    Map<String, List<double>> data,
    List<Color> colors,
  ) {
    final List<PieChartSectionData> sections = [];
    final Map<String, double> mapping = {};

    for (int i = 0; i < labels.length; i++) {
      final subject = labels[i];
      final values = data[subject] ?? [];
      final avg = values.isEmpty
          ? 0.0
          : (values.reduce((a, b) => a + b) / values.length).toDouble();

      if (avg > 0) {
        sections.add(
          PieChartSectionData(
            value: avg,
            color: colors[i % colors.length],
            title: "${avg.toStringAsFixed(0)}%",
            radius: 60,
            titleStyle: const TextStyle(
              color: Colors.black,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      }
      mapping[subject] = avg;
    }

    return SizedBox(
      height: 260,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 250,
              child: PieChart(
                PieChartData(
                  sections: sections.isEmpty
                      ? [
                          PieChartSectionData(
                            value: 100,
                            color: Colors.grey.shade700,
                            title: "No Data",
                            radius: 60,
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ]
                      : sections,
                  centerSpaceRadius: 40,
                  sectionsSpace: 2,
                ),
              ),
            ),
            const SizedBox(width: 20),
            // ✅ Scrollable legend (fixes overflow)
            SizedBox(
              width: 160,
              height: 240,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: mapping.entries.map((entry) {
                    final idx = labels.indexOf(entry.key);
                    final color = idx >= 0
                        ? colors[idx % colors.length]
                        : Colors.grey.shade700;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(2),
                            ),
                            margin: const EdgeInsets.only(right: 6),
                          ),
                          Flexible(
                            child: Text(
                              "${entry.key} (${entry.value.toStringAsFixed(1)}%)",
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final subjectList = allSubjectsMap.keys.toList();
    final overallAvg = getOverallAverage();
    final colors = [
      Colors.redAccent,
      Colors.greenAccent,
      Colors.blueAccent,
      Colors.orangeAccent,
      Colors.purpleAccent,
      Colors.yellowAccent,
      Colors.tealAccent,
      Colors.pinkAccent,
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Progress"),
        backgroundColor: Colors.black,
      ),
      body: allSubjectsMap.isEmpty
          ? const Center(
              child: Text(
                "No subjects found",
                style: TextStyle(color: Colors.white),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Improved overall progress
                  Column(
                    children: [
                      SizedBox(
                        width: 160,
                        height: 160,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 160,
                              height: 160,
                              child: CircularProgressIndicator(
                                strokeWidth: 14,
                                backgroundColor: Colors.white12,
                                value: 1,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.grey.shade900,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 160,
                              height: 160,
                              child: CircularProgressIndicator(
                                strokeWidth: 14,
                                backgroundColor: Colors.transparent,
                                value: overallAvg / 100,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  overallAvg >= 75
                                      ? Colors.greenAccent
                                      : overallAvg >= 50
                                      ? Colors.orangeAccent
                                      : Colors.redAccent,
                                ),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "${overallAvg.toStringAsFixed(0)}%",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  "Overall Progress",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Subject-wise Performance",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _pieChartWithLegend(subjectList, subjectScores, colors),
                  const SizedBox(height: 20),
                  // Subject selector
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: subjectList.map((subject) {
                        final selected = selectedSubject == subject;
                        return GestureDetector(
                          onTap: () =>
                              setState(() => selectedSubject = subject),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? Colors.purpleAccent
                                  : Colors.grey.shade800,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Text(
                              subject,
                              style: TextStyle(
                                color: selected ? Colors.black : Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (selectedSubject.isNotEmpty &&
                      allSubjectsMap.containsKey(selectedSubject))
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "$selectedSubject - Topic-wise Performance",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _pieChartWithLegend(
                          allSubjectsMap[selectedSubject]!,
                          topicWiseScores[selectedSubject] ?? {},
                          colors,
                        ),
                      ],
                    ),
                ],
              ),
            ),
    );
  }
}
