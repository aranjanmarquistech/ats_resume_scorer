import 'package:flutter/material.dart';
import '../../domain/entities/analyze_response.dart';

class ResultPanel extends StatelessWidget {
  final AnalyzeResponse data;
  const ResultPanel({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Results', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(
                data.resumeFilename,
                style: TextStyle(color: scheme.onSurface.withOpacity(0.85), fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 14),

              _Section(
                title: 'Contact',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _kv('Email', data.contact.email ?? '-'),
                    _kv('Phone', data.contact.phones.isEmpty ? '-' : data.contact.phones.join(', ')),
                    _kv('LinkedIn', data.contact.linkedin ?? '-'),
                    _kv('GitHub', data.contact.github ?? '-'),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              if (data.rolePrediction != null) ...[
                _Section(
                  title: 'Role Prediction',
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _prettyRole(data.rolePrediction!.role ?? 'Unknown'),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                          softWrap: true,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        data.rolePrediction!.confidence == null
                            ? ''
                            : 'Confidence: ${(data.rolePrediction!.confidence! * 100).toStringAsFixed(0)}%',
                        style: TextStyle(color: Colors.white.withOpacity(0.75)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // ✅ NEW: Match section (only if JD provided and backend returns "match")
              if (data.match != null) ...[
                _Section(
                  title: 'Match',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _scoreRow('Final score', data.match!.finalScore),
                      const SizedBox(height: 10),
                      _scoreRow('Similarity', data.match!.similarityScore),
                      const SizedBox(height: 10),
                      _scoreRow('Skill coverage', data.match!.skillCoverage),
                      const SizedBox(height: 14),

                      if (data.match!.missingSkills.isNotEmpty) ...[
                        Text('Missing skills', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: data.match!.missingSkills
                              .map((s) => _chip(context, s, danger: true))
                              .toList(),
                        ),
                        const SizedBox(height: 14),
                      ],

                      if (data.match!.matchedSkills.isNotEmpty) ...[
                        Text('Matched skills', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: data.match!.matchedSkills
                              .map((s) => _chip(context, s))
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              _Section(
                title: 'Skills',
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: data.skills.map((s) => _chip(context, s)).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 90, child: Text(k, style: const TextStyle(fontWeight: FontWeight.w800))),
          Expanded(child: Text(v, softWrap: true)),
        ],
      ),
    );
  }

  Widget _scoreRow(String label, double? value) {
    final v = (value ?? 0).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800))),
            Text('${(v * 100).toStringAsFixed(0)}%'),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: v,
            minHeight: 8,
            backgroundColor: Colors.white.withOpacity(0.08),
          ),
        ),
      ],
    );
  }

  Widget _chip(BuildContext context, String text, {bool danger = false}) {
    final scheme = Theme.of(context).colorScheme;
    final border = danger ? scheme.error.withOpacity(0.55) : Colors.white.withOpacity(0.16);
    final bg = danger ? scheme.error.withOpacity(0.10) : Colors.white.withOpacity(0.06);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Text(text),
    );
  }

  String _prettyRole(String s) {
    final cleaned = s.replaceAll('_', ' ').trim();
    if (cleaned.isEmpty) return s;
    return cleaned
        .split(RegExp(r'\s+'))
        .map((w) => w.isEmpty ? w : (w[0].toUpperCase() + w.substring(1)))
        .join(' ');
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
