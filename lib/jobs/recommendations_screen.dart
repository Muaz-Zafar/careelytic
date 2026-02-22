import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:url_launcher/url_launcher.dart';

class RecommendationsScreen extends StatelessWidget {
  final List<Job> jobs;

  const RecommendationsScreen({super.key, required this.jobs});

  Future<void> openJobLink(BuildContext context, String url) async {
    if (url.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No job link available")),
      );
      return;
    }

    final uri = Uri.tryParse(url);
    if (uri == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid job link")),
      );
      return;
    }

    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open link")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recommended Jobs')),
      body: jobs.isEmpty
          ? const Center(child: Text('No jobs found. Try another resume or filters.'))
          : ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: jobs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final j = jobs[i];
          final pct = (j.matchScore * 100).clamp(0, 100).toStringAsFixed(0);

          return InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => openJobLink(context, j.url), // ✅ whole card clickable
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      j.title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text('${j.company} • ${j.location}'),
                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: (j.matchScore).clamp(0.0, 1.0),
                              minHeight: 10,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text('$pct%'),
                      ],
                    ),

                    const SizedBox(height: 10),

                    if (j.matchedSkills.isNotEmpty)
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: j.matchedSkills
                            .take(8)
                            .map((s) => Chip(label: Text(s)))
                            .toList(),
                      ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => openJobLink(context, j.url), // ✅ button clickable
                            icon: const Icon(Icons.open_in_new, size: 18),
                            label: const Text('Apply / Open Link'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
