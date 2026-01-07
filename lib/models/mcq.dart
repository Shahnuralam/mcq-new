class Mcq {
  final String id;
  final String question;
  final List<String> options;
  final int correctAnswer;
  final String? explanation;

  Mcq({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswer,
    this.explanation,
  });

  factory Mcq.fromJson(Map<String, dynamic> json) {
    return Mcq(
      id: json['id'],
      question: json['question'],
      options: List<String>.from(json['options']),
      correctAnswer: json['correct_answer'],
      explanation: json['explanation'],
    );
  }
}
