// home_page.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'quizzes_page.dart';
import 'flashcards_page.dart';
import 'search_page.dart';
import 'progress_page.dart';
import 'premium_page.dart';
import 'pdf_viewer_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  final User? user = FirebaseAuth.instance.currentUser;
  late TabController _tabController;
  int _selectedIndex = 0;

  // Subject → Image mapping
  final Map<String, String> subjectImages = {
    "Anatomy": "assets/anatomy.png",
    "Physiology": "assets/physiology.png",
    "Biochemistry": "assets/biochemistry.png",
    "Pathology": "assets/pathology.png",
    "Pharmacology": "assets/pharmacology.png",
    "Microbiology": "assets/microbiology.png",
    "Forensic Medicine": "assets/forensic medicine.png",
    "Preventive and Social Medicine (PSM)":
        "assets/Preventive and Social Medicine (PSM).png",
    "ENT": "assets/ENT.png",
    "Ophthalmology": "assets/Ophthalmology.png",
    "General Medicine": "assets/general medicine.png",
    "General Surgery": "assets/general surgery.png",
    "Pediatrics": "assets/pediatrics.png",
    "Obstetrics & Gynecology": "assets/Obstetrics & Gynecology.png",
    "Orthopedics": "assets/Orthopedics.png",
    "Dermatology": "assets/Dermatology.png",
    "Psychiatry": "assets/Psychiatry.png",
    "Radiology": "assets/Radiology.png",
    "Anesthesia": "assets/anesthesia.png",
  };

  // Just a simple list of papers (not tied to subjects)
  final List<Map<String, String>> pyqPapers = [
    // {"title": "2020 Question Paper", "path": "assets/papers/pyq_2020.pdf"},
    // {"title": "2021 Question Paper", "path": "assets/papers/pyq_2021.pdf"},
    {"title": "2022 Question Paper", "path": "assets/papers/NEET_PG_2022.pdf"},
    // {"title": "2023 Question Paper", "path": "assets/papers/pyq_2023.pdf"},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  void _onBottomNavTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    switch (_selectedIndex) {
      case 0:
        body = TabBarView(
          controller: _tabController,
          children: [
            _buildAllTab(),
            const QuizzesPage(),
            const FlashcardsPage(),
          ],
        );
        break;
      case 1:
        body = const SearchPage();
        break;
      case 2:
        body = const ProgressPage();
        break;
      case 3:
        body = const PremiumPage();
        break;
      default:
        body = _buildAllTab();
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          "Hi, ${user?.displayName ?? 'User'} 👋",
          style: const TextStyle(color: Colors.white),
        ),
        bottom: _selectedIndex == 0
            ? TabBar(
                controller: _tabController,
                labelColor: Colors.greenAccent,
                unselectedLabelColor: Colors.white70,
                indicatorColor: Colors.purpleAccent,
                tabs: const [
                  Tab(text: "All"),
                  Tab(text: "Quizzes"),
                  Tab(text: "Flashcards"),
                ],
              )
            : null,
      ),
      body: body,
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.greenAccent,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: _onBottomNavTap,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: "Search"),
          BottomNavigationBarItem(
            icon: Icon(Icons.show_chart),
            label: "Progress",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: "Premium"),
        ],
      ),
    );
  }

  Widget _buildAllTab() {
    final List<Map<String, dynamic>> categories = [
      {
        "title": "Pre-clinical",
        "subjects": ["Anatomy", "Physiology", "Biochemistry"],
      },
      {
        "title": "Para-clinical",
        "subjects": [
          "Pathology",
          "Pharmacology",
          "Microbiology",
          "Forensic Medicine",
          "Preventive and Social Medicine (PSM)",
          "ENT",
        ],
      },
      {
        "title": "Clinical",
        "subjects": [
          "Ophthalmology",
          "General Medicine",
          "General Surgery",
          "Pediatrics",
          "Obstetrics & Gynecology",
          "Orthopedics",
          "Dermatology",
          "Psychiatry",
          "Radiology",
          "Anesthesia",
        ],
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Recently Attempted Quizzes
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection("users")
                .doc(user!.uid)
                .collection("quizzes")
                .orderBy("timestamp", descending: true)
                .limit(4)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const SizedBox();
              }

              final docs = snapshot.data!.docs;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Recently Attempted Quizzes",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Column(
                    children: docs.map((doc) {
                      var data = doc.data() as Map<String, dynamic>;
                      return Card(
                        color: Colors.grey.shade900,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          leading: const Icon(
                            Icons.quiz,
                            color: Colors.purpleAccent,
                          ),
                          title: Text(
                            "${data['subject']} - ${data['topic']}",
                            style: const TextStyle(color: Colors.white),
                          ),
                          subtitle: Text(
                            "Score: ${data['score']}/${data['total']}",
                            style: const TextStyle(color: Colors.white70),
                          ),
                          trailing: Text(
                            "${(data['score'] / data['total'] * 100).toStringAsFixed(0)}%",
                            style: const TextStyle(
                              color: Colors.greenAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => QuizzesPage(
                                  selectedSubject: data['subject'],
                                  selectedTopic: data['topic'],
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                ],
              );
            },
          ),

          // Subjects Categories
          const Text(
            "Subjects",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Column(
            children: categories.map((cat) {
              return _buildHorizontalCategory(cat['title'], cat['subjects']);
            }).toList(),
          ),

          const SizedBox(height: 20),

          // Previous Year Papers
          const Text(
            "Previous Year Question Papers",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.5,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: pyqPapers.length,
            itemBuilder: (context, index) {
              final paper = pyqPapers[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PdfViewerPage(pdfPath: paper['path']!),
                    ),
                  );
                },
                child: Card(
                  color: Colors.grey.shade900,
                  child: Center(
                    child: Text(
                      paper['title']!,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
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

  Widget _buildHorizontalCategory(String title, List<String> subjects) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 90,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: subjects.length,
            itemBuilder: (context, index) {
              final subject = subjects[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuizzesPage(selectedSubject: subject),
                    ),
                  );
                },
                child: Container(
                  width: 130,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      image: AssetImage(
                        subjectImages[subject] ?? "assets/default.png",
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
