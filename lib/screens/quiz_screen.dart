import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/mcq.dart';

class QuizScreen extends StatefulWidget {
  final String grade;
  final String subject;
  final String chapter;

  const QuizScreen({
    super.key,
    required this.grade,
    required this.subject,
    required this.chapter,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<Mcq> mcqs = [];
  int currentIndex = 0;
  int? selectedAnswer;
  int timeLeft = 60;
  Timer? timer;
  Map<int, int> answers = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchMcqs();
  }

  Future<void> fetchMcqs() async {
    try {
      final response = await Supabase.instance.client
          .from('mcqs')
          .select()
          .eq('grade', widget.grade)
          .eq('subject', widget.subject)
          .eq('chapter', widget.chapter);

      setState(() {
        mcqs = response.map((json) => Mcq.fromJson(json)).toList();
        isLoading = false;
      });
      startTimer();
    } catch (e) {
    }
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (timeLeft > 0) {
          timeLeft--;
        } else {
          nextQuestion();
        }
      });
    });
  }

  void selectAnswer(int index) {
    setState(() {
      selectedAnswer = index;
    });
  }

  void nextQuestion() {
    answers[currentIndex] = selectedAnswer ?? -1;
    if (currentIndex < mcqs.length - 1) {
      setState(() {
        currentIndex++;
        selectedAnswer = null;
        timeLeft = 60;
      });
    } else {
      finishQuiz();
    }
  }

  void finishQuiz() {
    timer?.cancel();
    answers[currentIndex] = selectedAnswer ?? -1;
    int score = 0;
    for (int i = 0; i < mcqs.length; i++) {
      if (answers[i] == mcqs[i].correctAnswer) score++;
    }
    Navigator.of(context).pushReplacementNamed('/results', arguments: {
      'score': score,
      'total': mcqs.length,
      'answers': answers,
      'mcqs': mcqs,
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (mcqs.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('No MCQs found')),
      );
    }

    final mcq = mcqs[currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('Question ${currentIndex + 1}/${mcqs.length}'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text('Time: $timeLeft'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              mcq.question,
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 16),
            ...mcq.options.asMap().entries.map((entry) {
              return ListTile(
                title: Text(entry.value),
                leading: Radio<int>(
                  value: entry.key,
                  groupValue: selectedAnswer,
                  onChanged: selectAnswer,
                ),
                onTap: () => selectAnswer(entry.key),
              );
            }),
            const Spacer(),
            ElevatedButton(
              onPressed: selectedAnswer != null ? nextQuestion : null,
              child: Text(currentIndex < mcqs.length - 1 ? 'Next' : 'Finish'),
            ),
          ],
        ),
      ),
    );
  }
}
