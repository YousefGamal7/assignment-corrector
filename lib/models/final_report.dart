class FinalReport {
  final int totalGrade;
  final String justification;
  final String consistencyFeedback;

  FinalReport({
    required this.totalGrade,
    required this.justification,
    required this.consistencyFeedback,
  });

  factory FinalReport.fromJson(Map<String, dynamic> json) {
    return FinalReport(
      totalGrade: json['totalGrade'] as int? ?? 0,
      justification: json['justification'] as String? ?? 'N/A',
      consistencyFeedback: json['consistencyFeedback'] as String? ?? 'N/A',
    );
  }
}
