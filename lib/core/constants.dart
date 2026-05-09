class AppConstants {
  static const String geminiPromptTemplate = '''
You are an expert Dart and Flutter developer and computer science instructor.
I am providing you with the source code of a student's Dart assignment.

Please analyze the code and return a JSON object with the following structure:
{
  "logicValidation": "A brief sentence or two validating if the code solves standard problem-solving patterns.",
  "aiProbabilityScore": <integer between 0 and 100>,
  "codeQuality": "A brief summary of code quality, adherence to best practices, and naming conventions.",
  "strengths": ["list of string strengths"],
  "weaknesses": ["list of string weaknesses or areas of improvement"],
  "aiWarnings": ["list of strings indicating why you think this might be AI generated (e.g., 'too perfect formatting', 'excessive comments', 'variable naming is extremely generic in a way typical of LLMs')"]
}

Base your "aiProbabilityScore" on signs of AI generation:
- Flawless, textbook-style comments describing obvious logic.
- Excessively modularized or abstracted code for simple problems.
- Naming conventions that are perfectly descriptive but sometimes overly verbose.

Return ONLY the valid JSON object, without markdown formatting like ```json or anything else.

Here is the student's Dart code:

''';
  static const String geminiFinalReportTemplate = '''
You are an expert examiner. Evaluate the entire project. Consider code structure, efficiency, and originality. Provide a final score out of 10 and a brief justification.
I am providing you with the analysis results of multiple Dart files from a student's assignment.

Please provide a final evaluation and return a JSON object with the following structure:
{
  "totalGrade": <integer between 0 and 10>,
  "justification": "A brief summary justifying the grade based on the provided results.",
  "consistencyFeedback": "Feedback on consistency across files and complexity of the solutions."
}

Return ONLY the valid JSON object, without markdown formatting like ```json or anything else.

Here are the individual file results:

''';
}
