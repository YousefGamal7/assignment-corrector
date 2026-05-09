import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../core/constants.dart';
import '../models/analysis_result.dart';
import '../models/final_report.dart';

class AiService {
  static Future<AnalysisResult> analyzeCode(String apiKey, String code) async {
    if (apiKey.isEmpty) {
      throw Exception('API Key is required');
    }

    final model = GenerativeModel(
      model: 'gemini-flash-latest',
      apiKey: apiKey,
    );

    final prompt = '${AppConstants.geminiPromptTemplate}\n$code';

    try {
      final response = await model.generateContent([Content.text(prompt)]);
      
      final text = response.text;
      if (text == null) {
        throw Exception('Received empty response from Gemini API');
      }

      // Sometimes Gemini returns the JSON wrapped in markdown code blocks like ```json ... ```
      // Let's clean that up.
      String cleanJson = text.trim();
      if (cleanJson.startsWith('```json')) {
        cleanJson = cleanJson.substring(7);
      }
      if (cleanJson.startsWith('```')) {
        cleanJson = cleanJson.substring(3);
      }
      if (cleanJson.endsWith('```')) {
        cleanJson = cleanJson.substring(0, cleanJson.length - 3);
      }
      cleanJson = cleanJson.trim();

      final decoded = jsonDecode(cleanJson);
      return AnalysisResult.fromJson(decoded);
    } catch (e) {
      throw Exception('Failed to analyze code: $e');
    }
  }

  static Future<FinalReport> generateFinalReport(String apiKey, Map<String, AnalysisResult> resultsMap) async {
    if (apiKey.isEmpty) {
      throw Exception('API Key is required');
    }

    // Try to use gemini-1.5-pro or whatever is stable for their key.
    // The user had model name issues so we'll just use what they have configured for analysis.
    final model = GenerativeModel(
      model: 'gemini-flash-latest',
      apiKey: apiKey,
    );

    // Format the results into a string representation
    final StringBuffer resultsString = StringBuffer();
    resultsMap.forEach((path, result) {
      resultsString.writeln('File: $path');
      resultsString.writeln('Logic Validation: ${result.logicValidation}');
      resultsString.writeln('AI Probability Score: ${result.aiProbabilityScore}');
      resultsString.writeln('Code Quality: ${result.codeQuality}');
      resultsString.writeln('Strengths: ${result.strengths.join(", ")}');
      resultsString.writeln('Weaknesses: ${result.weaknesses.join(", ")}');
      resultsString.writeln('---');
    });

    final prompt = '${AppConstants.geminiFinalReportTemplate}\n${resultsString.toString()}';

    try {
      final response = await model.generateContent([Content.text(prompt)]);
      
      final text = response.text;
      if (text == null) {
        throw Exception('Received empty response from Gemini API');
      }

      String cleanJson = text.trim();
      if (cleanJson.startsWith('```json')) {
        cleanJson = cleanJson.substring(7);
      }
      if (cleanJson.startsWith('```')) {
        cleanJson = cleanJson.substring(3);
      }
      if (cleanJson.endsWith('```')) {
        cleanJson = cleanJson.substring(0, cleanJson.length - 3);
      }
      cleanJson = cleanJson.trim();

      final decoded = jsonDecode(cleanJson);
      return FinalReport.fromJson(decoded);
    } catch (e) {
      throw Exception('Failed to generate final report: $e');
    }
  }
}
