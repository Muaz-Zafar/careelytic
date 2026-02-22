import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/api_service.dart';

class AtsResultScreen extends StatelessWidget {
  final AtsResult result;

  const AtsResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final score = result.atsScore.clamp(0, 100);
    final remaining = 100 - score;

    return Scaffold(
      appBar: AppBar(title: const Text("ATS Score")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  SizedBox(
                    width: 130,
                    height: 130,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 0,
                        centerSpaceRadius: 42,
                        sections: [
                          PieChartSectionData(
                            value: score.toDouble(),
                            title: '',
                            radius: 22,
                          ),
                          PieChartSectionData(
                            value: remaining.toDouble(),
                            title: '',
                            radius: 22,
                            color: Colors.black12,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${score.toStringAsFixed(1)}% ATS Friendly",
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text("Word count: ${result.wordCount}"),
                        const SizedBox(height: 8),
                        _ScoreLabel(score: score.toDouble()),

                      ],
                    ),
                  )
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          const Text("ATS Checklist", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: result.sections.entries.map((e) {
                  final ok = e.value == true;
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(ok ? Icons.check_circle : Icons.cancel, color: ok ? Colors.green : Colors.red),
                    title: Text(e.key),
                    subtitle: Text(ok ? "Good" : "Missing / needs improvement"),
                  );
                }).toList(),
              ),
            ),
          ),

          const SizedBox(height: 14),

          const Text("Detected Skills", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: result.detectedSkills.isEmpty
                    ? [const Chip(label: Text("No skills detected"))]
                    : result.detectedSkills.take(20).map((s) => Chip(label: Text(s))).toList(),
              ),
            ),
          ),

          const SizedBox(height: 14),

          const Text("Suggestions to Improve ATS", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: result.suggestions.isEmpty
                  ? const Text("Your resume looks good! No major ATS issues found.")
                  : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: result.suggestions
                    .map(
                      (s) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("•  "),
                        Expanded(child: Text(s)),
                      ],
                    ),
                  ),
                )
                    .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreLabel extends StatelessWidget {
  final double score;

  const _ScoreLabel({required this.score});

  @override
  Widget build(BuildContext context) {
    String label;
    if (score >= 85) label = "Excellent (ATS-ready)";
    else if (score >= 70) label = "Good (minor improvements)";
    else if (score >= 50) label = "Average (needs improvement)";
    else label = "Low (needs major improvements)";

    return Text(
      label,
      style: TextStyle(
        fontWeight: FontWeight.w600,
        color: score >= 70 ? Colors.green : (score >= 50 ? Colors.orange : Colors.red),
      ),
    );
  }
}
