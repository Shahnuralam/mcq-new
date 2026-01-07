import 'package:flutter/material.dart';

class SelectionScreen extends StatefulWidget {
  const SelectionScreen({super.key});

  @override
  State<SelectionScreen> createState() => _SelectionScreenState();
}

class _SelectionScreenState extends State<SelectionScreen> {
  String? selectedGrade;
  String? selectedSubject;
  String? selectedChapter;

  final Map<String, List<String>> subjectsByGrade = {
    'Grade 3': ['Bangla', 'English', 'Math'],
    'Grade 4': ['Bangla', 'English', 'Math', 'Science'],
  };

  final Map<String, List<String>> chaptersBySubject = {
    'Bangla': ['Chapter 1', 'Chapter 2'],
    'English': ['Chapter 1', 'Chapter 2'],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Quiz')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select Grade'),
            DropdownButton<String>(
              value: selectedGrade,
              items: subjectsByGrade.keys.map((grade) {
                return DropdownMenuItem(value: grade, child: Text(grade));
              }).toList(),
              onChanged: (value) => setState(() {
                selectedGrade = value;
                selectedSubject = null;
                selectedChapter = null;
              }),
            ),
            if (selectedGrade != null) ...[
              const SizedBox(height: 16),
              const Text('Select Subject'),
              DropdownButton<String>(
                value: selectedSubject,
                items: subjectsByGrade[selectedGrade]!.map((subject) {
                  return DropdownMenuItem(value: subject, child: Text(subject));
                }).toList(),
                onChanged: (value) => setState(() {
                  selectedSubject = value;
                  selectedChapter = null;
                }),
              ),
            ],
            if (selectedSubject != null) ...[
              const SizedBox(height: 16),
              const Text('Select Chapter'),
              DropdownButton<String>(
                value: selectedChapter,
                items: chaptersBySubject[selectedSubject]!.map((chapter) {
                  return DropdownMenuItem(value: chapter, child: Text(chapter));
                }).toList(),
                onChanged: (value) => setState(() => selectedChapter = value),
              ),
            ],
            const Spacer(),
            if (selectedChapter != null)
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushNamed('/quiz', arguments: {
                    'grade': selectedGrade,
                    'subject': selectedSubject,
                    'chapter': selectedChapter,
                  });
                },
                child: const Text('Start Quiz'),
              ),
          ],
        ),
      ),
    );
  }
}
