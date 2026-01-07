import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/mcq.dart';

class ResultsScreen extends StatefulWidget {
  final int score;
  final int total;
  final Map<int, int> answers;
  final List<Mcq> mcqs;

  const ResultsScreen({
    super.key,
    required this.score,
    required this.total,
    required this.answers,
    required this.mcqs,
  });

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  @override
  void initState() {
    super.initState();
    updateXp();
  }

  Future<void> updateXp() async {
    final user = Supabase.instance.client.auth.currentUser!;
    final xpEarned = widget.score * 10;
    final current = await Supabase.instance.client.from('users').select('xp').eq('id', user.id).single();
    final newXp = (current['xp'] ?? 0) + xpEarned;
    await Supabase.instance.client.from('users').update({'xp': newXp}).eq('id', user.id);

    if (widget.score == widget.total) {
      await Supabase.instance.client.from('badges').insert({
        'user_id': user.id,
        'badge_type': 'Perfect Score',
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Results')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Score: ${widget.score} / ${widget.total}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: widget.mcqs.length,
                itemBuilder: (context, index) {
                  final mcq = widget.mcqs[index];
                  final userAnswer = widget.answers[index];
                  final isCorrect = userAnswer == mcq.correctAnswer;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(mcq.question),
                          Text(
                            'Your answer: ${userAnswer != null ? mcq.options[userAnswer!] : 'Not answered'}',
                            style: TextStyle(
                              color: isCorrect ? Colors.green : Colors.red,
                            ),
                          ),
                          Text('Correct: ${mcq.options[mcq.correctAnswer]}'),
                          if (mcq.explanation != null) Text('Explanation: ${mcq.explanation}'),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false),
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }
}
