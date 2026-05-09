import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import '../../providers/app_state_provider.dart';

class ResultsPanel extends ConsumerWidget {
  const ResultsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(analysisResultProvider);
    final isAnalyzing = ref.watch(isAnalyzingProvider);

    if (isAnalyzing) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Analyzing code with Gemini...'),
          ],
        ),
      );
    }

    if (result == null) {
      return const Center(
        child: Text(
          'No analysis results yet.\nSelect a file and click "Analyze Code".',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'AI Probability Score',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(
            height: 250,
            child: SfRadialGauge(
              axes: <RadialAxis>[
                RadialAxis(
                  minimum: 0,
                  maximum: 100,
                  ranges: <GaugeRange>[
                    GaugeRange(startValue: 0, endValue: 30, color: Colors.green),
                    GaugeRange(startValue: 30, endValue: 70, color: Colors.orange),
                    GaugeRange(startValue: 70, endValue: 100, color: Colors.red),
                  ],
                  pointers: <GaugePointer>[
                    NeedlePointer(value: result.aiProbabilityScore.toDouble()),
                  ],
                  annotations: <GaugeAnnotation>[
                    GaugeAnnotation(
                      widget: Text(
                        '${result.aiProbabilityScore}%',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      angle: 90,
                      positionFactor: 0.5,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(),
          _buildSection('Logic Validation', result.logicValidation, Icons.check_circle_outline),
          _buildSection('Code Quality', result.codeQuality, Icons.code),
          
          if (result.strengths.isNotEmpty) ...[
            const Divider(),
            const Text('Strengths', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            ...result.strengths.map((s) => _buildListItem(s, Colors.green)),
          ],

          if (result.weaknesses.isNotEmpty) ...[
            const Divider(),
            const Text('Weaknesses', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            ...result.weaknesses.map((w) => _buildListItem(w, Colors.orange)),
          ],

          if (result.aiWarnings.isNotEmpty) ...[
            const Divider(),
            const Text('AI Generation Warnings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.red)),
            const SizedBox(height: 8),
            ...result.aiWarnings.map((w) => _buildListItem(w, Colors.red)),
          ],
        ],
      ),
    );
  }

  Widget _buildSection(String title, String content, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 4),
          Text(content),
        ],
      ),
    );
  }

  Widget _buildListItem(String text, Color iconColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.circle, size: 10, color: iconColor),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
