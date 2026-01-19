class ContactInfo {
  final String? email;
  final List<String> phones;
  final String? linkedin;
  final String? github;
  final List<String> links;

  const ContactInfo({
    required this.email,
    required this.phones,
    required this.linkedin,
    required this.github,
    required this.links,
  });
}

class RolePrediction {
  final String? role;
  final double? confidence;

  const RolePrediction({required this.role, required this.confidence});
}

class MatchResult {
  final double? similarityScore;
  final double? skillCoverage;
  final double? finalScore;

  final List<String> resumeSkills;
  final List<String> jdSkills;
  final List<String> matchedSkills;
  final List<String> missingSkills;

  const MatchResult({
    required this.similarityScore,
    required this.skillCoverage,
    required this.finalScore,
    required this.resumeSkills,
    required this.jdSkills,
    required this.matchedSkills,
    required this.missingSkills,
  });
}

class AnalyzeResponse {
  final String resumeFilename;
  final ContactInfo contact;
  final List<String> skills;
  final RolePrediction? rolePrediction;
  final MatchResult? match;

  const AnalyzeResponse({
    required this.resumeFilename,
    required this.contact,
    required this.skills,
    required this.rolePrediction,
    required this.match,
  });
}
