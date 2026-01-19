import '../../domain/entities/analyze_response.dart';

class AnalyzeResponseModel extends AnalyzeResponse {
  const AnalyzeResponseModel({
    required super.resumeFilename,
    required super.contact,
    required super.skills,
    required super.rolePrediction,
    required super.match,
  });

  factory AnalyzeResponseModel.fromJson(Map<String, dynamic> json) {
    final contactJson = (json['contact'] as Map<String, dynamic>? ?? {});

    // role_prediction can be Map OR List OR String OR null
    final roleRaw = json['role_prediction'];
    RolePrediction? role;

    if (roleRaw is Map<String, dynamic>) {
      role = _parseRoleMap(roleRaw);
    } else if (roleRaw is List && roleRaw.isNotEmpty) {
      final first = roleRaw.first;
      if (first is Map<String, dynamic>) {
        role = _parseRoleMap(first);
      } else if (first is String) {
        role = RolePrediction(role: first, confidence: null);
      }
    } else if (roleRaw is String) {
      role = RolePrediction(role: roleRaw, confidence: null);
    }

    // match is a Map (when JD is provided)
    final matchRaw = json['match'];
    MatchResult? match;
    if (matchRaw is Map<String, dynamic>) {
      match = MatchResult(
        similarityScore: (matchRaw['similarity_score'] is num) ? (matchRaw['similarity_score'] as num).toDouble() : null,
        skillCoverage: (matchRaw['skill_coverage'] is num) ? (matchRaw['skill_coverage'] as num).toDouble() : null,
        finalScore: (matchRaw['final_score'] is num) ? (matchRaw['final_score'] as num).toDouble() : null,
        resumeSkills: _stringList(matchRaw['resume_skills']),
        jdSkills: _stringList(matchRaw['jd_skills']),
        matchedSkills: _stringList(matchRaw['matched_skills']),
        missingSkills: _stringList(matchRaw['missing_skills']),
      );
    }

    return AnalyzeResponseModel(
      resumeFilename: (json['resume_filename'] ?? '').toString(),
      contact: ContactInfo(
        email: contactJson['email']?.toString(),
        phones: _stringList(contactJson['phones']),
        linkedin: contactJson['linkedin']?.toString(),
        github: contactJson['github']?.toString(),
        links: _stringList(contactJson['links']),
      ),
      skills: _stringList(json['skills']),
      rolePrediction: role,
      match: match,
    );
  }

  static List<String> _stringList(dynamic v) {
    if (v is List) return v.map((e) => e.toString()).toList();
    return const <String>[];
  }

  static RolePrediction _parseRoleMap(Map<String, dynamic> m) {
    // Prefer "label" (your backend returns label), fallback to other keys
    final role = (m['label'] ?? m['role'] ?? m['predicted_role'])?.toString();
    final confRaw = (m['confidence'] ?? m['score'] ?? m['probability']);

    double? confidence;
    if (confRaw is num) confidence = confRaw.toDouble();

    return RolePrediction(role: role, confidence: confidence);
  }
}
