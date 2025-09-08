import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'quizzes_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({Key? key}) : super(key: key);

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("Search"),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: "Search by subject or topic...",
                hintStyle: TextStyle(color: Colors.white70),
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search, color: Colors.white),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value.trim().toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: searchQuery.isEmpty
                ? const Center(
                    child: Text(
                      "Type something to search...",
                      style: TextStyle(color: Colors.white70),
                    ),
                  )
                : StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection("subjects")
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Center(
                          child: Text(
                            "No subjects found",
                            style: TextStyle(color: Colors.white70),
                          ),
                        );
                      }

                      List<Map<String, dynamic>> results = [];

                      for (var doc in snapshot.data!.docs) {
                        String subjectName = doc.id;
                        List<dynamic> topics = doc.get('topics') ?? [];

                        if (subjectName.toLowerCase().contains(searchQuery)) {
                          results.add({"subject": subjectName, "topic": null});
                        }

                        for (var topic in topics) {
                          if (topic.toString().toLowerCase().contains(
                            searchQuery,
                          )) {
                            results.add({
                              "subject": subjectName,
                              "topic": topic,
                            });
                          }
                        }
                      }

                      if (results.isEmpty) {
                        return const Center(
                          child: Text(
                            "No results match your search",
                            style: TextStyle(color: Colors.white70),
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: results.length,
                        itemBuilder: (context, index) {
                          final result = results[index];
                          final subject = result['subject'];
                          final topic = result['topic'];

                          return Card(
                            color: Colors.deepPurple[100],
                            margin: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: ListTile(
                              title: Text(
                                topic ?? subject,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => QuizzesPage(
                                      selectedSubject: subject,
                                      selectedTopic: topic,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
