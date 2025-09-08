import 'package:flutter/material.dart';

class CategoryCard extends StatelessWidget {
  final String title;
  final List<String> subjects;
  final Color backgroundColor;
  final Color textColor;
  final Color highlightColor;

  const CategoryCard({
    super.key,
    required this.title,
    required this.subjects,
    this.backgroundColor = Colors.white,
    this.textColor = Colors.black,
    this.highlightColor = Colors.deepPurple,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: backgroundColor,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: highlightColor, // Title highlighted
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: subjects.map((subject) {
                return Chip(
                  label: Text(subject, style: TextStyle(color: textColor)),
                  backgroundColor: backgroundColor.withOpacity(0.8),
                  shape: StadiumBorder(side: BorderSide(color: highlightColor)),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
