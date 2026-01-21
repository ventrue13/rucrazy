/// Corresponding to: [quiz_definitions].
///
/// Defines a set of quiz questions for assessments.
class QuizSet {
  /// int4 id;
  final int id;

  /// String title;
  final String title;

  /// int4 question_count;
  final int questionCount;

  /// jsonb questions;
  final List<dynamic> questions;

  /// bool is_active;
  final bool isActive;

  QuizSet({
    required this.id,
    required this.title,
    required this.questionCount,
    required this.questions,
    required this.isActive,
  });

  factory QuizSet.fromMap(Map<String, dynamic> map) {
    final jsonContent = map['content_json'] as Map<String, dynamic>?;
    return QuizSet(
      id: map['id'],
      title: map['title'],
      questionCount: map['question_count'],
      questions: jsonContent?['questions'] ?? [],
      isActive: map['is_active'],
    );
  }
}
