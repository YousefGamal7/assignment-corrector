class AnalysisResult {
  final String logicValidation;
  final int aiProbabilityScore;
  final String codeQuality;
  final List<String> strengths;
  final List<String> weaknesses;
  final List<String> aiWarnings;

  AnalysisResult({
    required this.logicValidation,
    required this.aiProbabilityScore,
    required this.codeQuality,
    required this.strengths,
    required this.weaknesses,
    required this.aiWarnings,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> json) {
    return AnalysisResult(
      logicValidation: json['logicValidation'] as String? ?? 'N/A',
      aiProbabilityScore: json['aiProbabilityScore'] as int? ?? 0,
      codeQuality: json['codeQuality'] as String? ?? 'N/A',
      strengths: List<String>.from(json['strengths'] ?? []),
      weaknesses: List<String>.from(json['weaknesses'] ?? []),
      aiWarnings: List<String>.from(json['aiWarnings'] ?? []),
    );
  }
}
