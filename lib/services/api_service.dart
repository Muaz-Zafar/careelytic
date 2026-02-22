import 'dart:typed_data';
import 'package:dio/dio.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:5000';

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );

  Future<List<Job>> getRecommendations(Uint8List bytes, String fileName) async {
    final formData = FormData.fromMap({
      'resume': MultipartFile.fromBytes(bytes, filename: fileName),
    });

    final res = await _dio.post(
      '/resume/upload',
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );

    final data = res.data;
    if (data is! Map) throw Exception('Invalid response from server');

    final jobsRaw = data['jobs'];
    if (jobsRaw is! List) return [];

    return jobsRaw
        .map((e) => Job.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<AtsResult> checkATS(Uint8List bytes, String fileName) async {
    final formData = FormData.fromMap({
      'resume': MultipartFile.fromBytes(bytes, filename: fileName),
    });

    final res = await _dio.post(
      '/resume/ats',
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );

    final data = res.data;
    if (data is! Map) throw Exception('Invalid ATS response from server');

    return AtsResult.fromJson(Map<String, dynamic>.from(data));
  }
}

class AtsResult {
  final double atsScore;
  final Map<String, dynamic> sections;
  final int wordCount;
  final List<String> detectedSkills;
  final List<String> suggestions;

  AtsResult({
    required this.atsScore,
    required this.sections,
    required this.wordCount,
    required this.detectedSkills,
    required this.suggestions,
  });

  factory AtsResult.fromJson(Map<String, dynamic> json) {
    return AtsResult(
      atsScore: (json['atsScore'] is num) ? (json['atsScore'] as num).toDouble() : 0.0,
      sections: (json['sections'] is Map) ? Map<String, dynamic>.from(json['sections']) : {},
      wordCount: (json['wordCount'] is num) ? (json['wordCount'] as num).toInt() : 0,
      detectedSkills: (json['detectedSkills'] is List)
          ? (json['detectedSkills'] as List).map((e) => e.toString()).toList()
          : <String>[],
      suggestions: (json['suggestions'] is List)
          ? (json['suggestions'] as List).map((e) => e.toString()).toList()
          : <String>[],
    );
  }
}

class Job {
  final String title;
  final String company;
  final String location;
  final String url;
  final double matchScore;
  final List<String> matchedSkills;

  Job({
    required this.title,
    required this.company,
    required this.location,
    required this.url,
    required this.matchScore,
    required this.matchedSkills,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic v) {
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    return Job(
      title: (json['title'] ?? '').toString(),
      company: (json['company'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      url: (json['url'] ?? '').toString(),
      matchScore: toDouble(json['matchScore']),
      matchedSkills: (json['matchedSkills'] is List)
          ? (json['matchedSkills'] as List).map((x) => x.toString()).toList()
          : <String>[],
    );
  }
}
