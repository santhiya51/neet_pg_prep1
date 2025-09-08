import 'package:flutter/material.dart';
import 'quiz_options_page.dart';

class QuizzesPage extends StatefulWidget {
  final String? selectedSubject;
  final String? selectedTopic;

  const QuizzesPage({Key? key, this.selectedSubject, this.selectedTopic})
    : super(key: key);

  @override
  State<QuizzesPage> createState() => _QuizzesPageState();
}

class _QuizzesPageState extends State<QuizzesPage> {
  final List<String> subjects = [
    "Anatomy",
    "Physiology",
    "Biochemistry",
    "Pathology",
    "Pharmacology",
    "Microbiology",
    "Forensic Medicine",
    "Preventive and Social Medicine (PSM)",
    "ENT",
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
  ];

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

  final Map<String, List<String>> subjectTopics = {
    "Anatomy": [
      "General Embryology",
      "Histology",
      "Osteology And Arthrology",
      "Neuro Anatomy",
      "Head And Neck",
      "Back Region",
      "Thorax",
      "Upper Limb",
      "Abdomen",
      "Pelvis And Perineum",
      "Lower Limb",
    ],
    "Physiology": [
      "Cell Physiology",
      "Membrane physiology",
      "Nerve and muscle physiology",
      "Acid-base balance",
      "Blood and body fluids",
      "Endocrine physiology",
      "Cardiovascular system physiology",
      "Gastrointestinal system physiology",
      "Renal and urinary system physiology",
      "Reproductive system physiology",
      "Respiratory system physiology",
      "Neurophysiology",
      "Environmental physiology",
      "Exercise physiology",
      "Sleep physiology",
      "Aging physiology",
      "Growth and development physiology",
      "Genetics and molecular physiology",
      "Cellular and molecular mechanisms of disease",
      "Principles of pharmacology and therapeutics",
      "Immunology and inflammation",
      "Hematology and oncology",
      "Endocrinology and metabolic disorders",
      "Neurological disorders",
    ],
    "Biochemistry": [
      "Cell and Suborganelles",
      "Transport and Receptors",
      "Carbohydrate chemistry",
      "Carbohydrates metabolism",
      "Lipid chemistry",
      "Amino acid chemistry",
      "Amino acid metabolism",
      "Genetics",
      "Heme Metabolism",
      "Vitamins",
      "Minerals",
    ],
    "Pathology": [
      "Cell injury",
      "Inflammation",
      "Genetics",
      "Respiratory system",
      "Immunity",
      "GIT",
      "kidney",
      "CVS",
      "Hematology",
      "Neoplasia",
    ],
    "Pharmacology": [
      "General Pharmacology",
      "Ans Pharmacology",
      "Cardiovascular Drugs",
      "Gastrointestinal Drugs",
      "Antimicrobials",
      "Chemotherapy",
      "Endocrine Drugs",
      "CNS Drugs",
      "Autacoids",
      "Renal Pharmacology",
      "Cvs Pharmacology",
      "Endocrine Pharmacology",
      "Antimicrobials",
      "Respiratory Pharmacology",
      "Drugs Affecting Blood And Blood Formation",
      "Anticancer Drugs",
      "Immunomodulator Drugs",
      "Anaesthetics",
    ],
    "Microbiology": [
      "Bacteriology",
      "Virology",
      "Mycology",
      "Parasitology",
      "Immunology",
    ],
    "Forensic Medicine": [
      "Medico-legal aspects",
      "Medical Law and Ethics",
      "Trauma & Injuries",
      "Identification",
      "Autopsy",
      "Thanatology",
      "Burn Injuries",
      "Toxicology",
    ],
    "Preventive and Social Medicine (PSM)": [
      "Epidemiology",
      "Biostatistics",
      "Communicable Diseases",
      "Health Programs",
      "Nutrition",
      "Environmental Health",
      "Occupational Health",
    ],
    "ENT": ["Ear", "Nose", "Throat"],
    "Ophthalmology": [
      "Anterior Segment",
      "Posterior Segment",
      "Glaucoma",
      "Retina & Vitreous",
    ],
    "General Medicine": [
      "Cardiology",
      "Respiratory Medicine",
      "Neurology",
      "Gastroenterology",
      "Nephrology",
      "Endocrinology",
    ],
    "General Surgery": [
      "Trauma",
      "Gastrointestinal Surgery",
      "Hepatobiliary",
      "Urology",
      "Orthopedic Surgery",
    ],
    "Pediatrics": [
      "Neonatology",
      "Growth & Development",
      "Infections",
      "Nutrition",
      "Hematology",
    ],
    "Obstetrics & Gynecology": [
      "Antenatal Care",
      "Intrapartum Care",
      "Postnatal Care",
      "Gynecologic Disorders",
    ],
    "Orthopedics": [
      "Fractures",
      "Joint Disorders",
      "Spine",
      "Pediatric Orthopedics",
    ],
    "Dermatology": ["Infections", "Inflammatory Diseases", "Neoplasms"],
    "Psychiatry": [
      "Mood Disorders",
      "Psychotic Disorders",
      "Anxiety Disorders",
      "Child & Adolescent Psychiatry",
    ],
    "Radiology": ["X-ray", "CT Scan", "MRI", "Ultrasound"],
    "Anesthesia": [
      "General Anesthesia",
      "Regional Anesthesia",
      "Local Anesthesia",
      "Airway Management",
    ],
  };

  String? selectedSubject;
  String? selectedTopic;

  @override
  void initState() {
    super.initState();
    selectedSubject = widget.selectedSubject;
    selectedTopic = widget.selectedTopic;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(selectedSubject ?? "Quizzes"),
        backgroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: selectedSubject == null
            // ✅ Subjects grid (images only, no text overlay)
            ? GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.2,
                ),
                itemCount: subjects.length,
                itemBuilder: (context, index) {
                  final subject = subjects[index];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedSubject = subject;
                        selectedTopic = null;
                      });
                    },
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.asset(
                        subjectImages[subject] ?? "assets/default.png",
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              )
            // ✅ Topics grid (still text-based for now)
            : GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.2,
                ),
                itemCount: subjectTopics[selectedSubject!]!.length,
                itemBuilder: (context, index) {
                  final topic = subjectTopics[selectedSubject!]![index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QuizOptionsPage(
                            subject: selectedSubject!,
                            topic: topic,
                          ),
                        ),
                      );
                    },
                    child: Card(
                      color: const Color.fromARGB(255, 210, 193, 243),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            topic,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
