import 'dart:convert';
import 'package:http/http.dart' as http;

class OpenAIService {
  final String apiKey;

  OpenAIService({required this.apiKey});

  Future<List<Map<String, dynamic>>> generateQuestions(String topic) async {
    final url = Uri.parse("https://api.openai.com/v1/chat/completions");

    final prompt =
        """
Generate 50 multiple-choice questions (MCQs) for NEET PG on the topic "$topic".
Each question should have 4 options (A, B, C, D) and one correct answer.
Return as JSON array like:
[
  {"question": "...", "options": ["A", "B", "C", "D"], "correct": "A"},
  ...
]
""";

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $apiKey",
      },
      body: jsonEncode({
        "model": "gpt-3.5-turbo",
        "messages": [
          {"role": "user", "content": prompt},
        ],
        "temperature": 0.7,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final content = data['choices'][0]['message']['content'];

      // Parse JSON array returned by OpenAI
      return List<Map<String, dynamic>>.from(jsonDecode(content));
    } else {
      throw Exception("Failed to fetch questions: ${response.body}");
    }
  }
}
