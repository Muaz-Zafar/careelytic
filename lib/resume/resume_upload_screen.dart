import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../services/api_service.dart';
import '../jobs/recommendations_screen.dart';
import '../screens/ats_result_screen.dart';


class ResumeUploadScreen extends StatefulWidget {
  const ResumeUploadScreen({super.key});

  @override
  State<ResumeUploadScreen> createState() => _ResumeUploadScreenState();
}

class _ResumeUploadScreenState extends State<ResumeUploadScreen> {
  Uint8List? _fileBytes;
  String? _fileName;

  bool _loading = false;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx', 'txt'],
      withData: true, // ✅ important for web
    );

    if (result == null) return;

    final file = result.files.single;

    setState(() {
      _fileBytes = file.bytes;
      _fileName = file.name;
    });
  }

  Future<void> _getRecommendations() async {
    if (_fileBytes == null || _fileName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a resume first.")),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final api = ApiService();
      final jobs = await api.getRecommendations(_fileBytes!, _fileName!);

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RecommendationsScreen(jobs: jobs),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Recommendation Error: $e")),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _checkATS() async {
    if (_fileBytes == null || _fileName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a resume first.")),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final api = ApiService();
      final result = await api.checkATS(_fileBytes!, _fileName!);

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AtsResultScreen(result: result),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("ATS Error: $e")),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasFile = _fileBytes != null && _fileName != null;

    return Scaffold(
      appBar: AppBar(title: const Text("Upload Resume")),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.upload_file_rounded, size: 46),
                    const SizedBox(height: 10),
                    const Text(
                      "Upload your resume to get Job Recommendations and ATS Score",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 16),

                    OutlinedButton.icon(
                      onPressed: _loading ? null : _pickFile,
                      icon: const Icon(Icons.attach_file_rounded),
                      label: const Text("Select Resume (PDF/DOCX/TXT)"),
                    ),

                    const SizedBox(height: 12),

                    if (hasFile)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(.05),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "Selected: $_fileName",
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      )
                    else
                      Text(
                        "No file selected",
                        style: TextStyle(color: Colors.black.withOpacity(.6)),
                      ),

                    const SizedBox(height: 16),

                    if (_loading) const LinearProgressIndicator(),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: (_loading || !hasFile) ? null : _getRecommendations,
                            child: const Text("Get Recommendations"),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: (_loading || !hasFile) ? null : _checkATS,
                            child: const Text("Check ATS Score"),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
