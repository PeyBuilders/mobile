class RecommendationRequestDto {
  const RecommendationRequestDto({required this.question});

  final String question;

  Map<String, dynamic> toJson() => {if (question.isNotEmpty) 'question': question};
}
