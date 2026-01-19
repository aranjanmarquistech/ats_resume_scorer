import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../injection_container.dart';
import '../bloc/analyze_bloc.dart';
import '../bloc/analyze_event.dart';
import '../bloc/analyze_state.dart';
import '../widgets/result_panel.dart';
import '../widgets/upload_card.dart';

class AnalyzePage extends StatefulWidget {
  const AnalyzePage({super.key});

  @override
  State<AnalyzePage> createState() => _AnalyzePageState();
}

class _AnalyzePageState extends State<AnalyzePage> {
  late final AnalyzeBloc bloc = sl<AnalyzeBloc>();
  final jdTextCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    bloc.add(HealthRequested());
  }

  @override
  void dispose() {
    jdTextCtrl.dispose();
    bloc.close();
    super.dispose();
  }

  Future<PickedDoc?> _pickDoc({required List<String> exts}) async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: exts,
      withData: true,
    );
    if (res == null || res.files.isEmpty) return null;
    final f = res.files.single;
    if (f.bytes == null) return null;
    return PickedDoc(bytes: f.bytes!, filename: f.name);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: bloc,
      child: Scaffold(
        body: Stack(
          children: [
            const _AnimatedMonoBackground(),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 980;

                  return Scrollbar(
                    thumbVisibility: true,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1100),
                          child: BlocBuilder<AnalyzeBloc, AnalyzeState>(
                            builder: (context, s) {
                              final left = _FadeSlide(
                                delayMs: 0,
                                child: _LeftPanel(
                                  state: s,
                                  jdTextCtrl: jdTextCtrl,
                                  onPickResume: () async {
                                    final doc = await _pickDoc(exts: const ['pdf', 'docx']);
                                    if (doc != null) bloc.add(ResumeSelected(doc));
                                  },
                                  onPickJd: () async {
                                    // Allow txt too (your screenshot shows txt)
                                    final doc = await _pickDoc(exts: const ['pdf', 'docx', 'txt']);
                                    if (doc != null) bloc.add(JdSelected(doc));
                                  },
                                  onClearJd: s.jd == null ? null : () => bloc.add(JdCleared()),
                                  onAnalyze: () => bloc.add(AnalyzeSubmitted(jdText: jdTextCtrl.text)),
                                  onReset: () {
                                    jdTextCtrl.clear();
                                    bloc.add(ResetPressed());
                                    bloc.add(HealthRequested());
                                  },
                                ),
                              );

                              final right = _FadeSlide(
                                delayMs: 80,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 350),
                                  switchInCurve: Curves.easeOutCubic,
                                  switchOutCurve: Curves.easeInCubic,
                                  transitionBuilder: (child, anim) {
                                    final offset = Tween<Offset>(
                                      begin: const Offset(0.06, 0),
                                      end: Offset.zero,
                                    ).animate(anim);
                                    return FadeTransition(
                                      opacity: anim,
                                      child: SlideTransition(position: offset, child: child),
                                    );
                                  },
                                  child: s.result == null
                                      ? _EmptyResultCard(key: const ValueKey('empty'), canRun: s.resume != null)
                                      : ResultPanel(key: const ValueKey('result'), data: s.result!),
                                ),
                              );

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _TopBar(health: s.health),
                                  const SizedBox(height: 16),

                                  if (isWide)
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(child: left),
                                        const SizedBox(width: 16),
                                        Expanded(child: right),
                                      ],
                                    )
                                  else
                                    Column(
                                      children: [
                                        left,
                                        const SizedBox(height: 16),
                                        right,
                                      ],
                                    ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LeftPanel extends StatelessWidget {
  final AnalyzeState state;
  final TextEditingController jdTextCtrl;
  final VoidCallback onPickResume;
  final VoidCallback onPickJd;
  final VoidCallback? onClearJd;
  final VoidCallback onAnalyze;
  final VoidCallback onReset;

  const _LeftPanel({
    required this.state,
    required this.jdTextCtrl,
    required this.onPickResume,
    required this.onPickJd,
    required this.onClearJd,
    required this.onAnalyze,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final loading = state.status == AnalyzeStatus.loading;

    return Column(
      children: [
        UploadCard(
          title: 'Resume',
          subtitle: 'PDF / DOCX',
          fileName: state.resume?.filename,
          onPick: onPickResume,
        ),
        const SizedBox(height: 14),
        UploadCard(
          title: 'Job Description (optional)',
          subtitle: 'PDF / DOCX / TXT',
          fileName: state.jd?.filename,
          onPick: onPickJd,
          onClear: onClearJd,
        ),
        const SizedBox(height: 14),
        TextField(
          controller: jdTextCtrl,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Paste JD text (optional)',
            hintText: 'Paste job description here…',
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: (state.resume != null && !loading) ? onAnalyze : null,
                icon: loading
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.auto_awesome),
                label: Text(loading ? 'Analyzing…' : 'Analyze'),
              ),
            ),
            const SizedBox(width: 10),
            OutlinedButton.icon(
              onPressed: loading ? null : onReset,
              icon: const Icon(Icons.refresh),
              label: const Text('Reset'),
            ),
          ],
        ),
        if (state.error != null) ...[
          const SizedBox(height: 10),
          _ErrorBanner(text: state.error!),
        ],
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  final String? health;
  const _TopBar({required this.health});

  @override
  Widget build(BuildContext context) {
    final ok = health != null;
    final scheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Text(
          'Resume Analyzer',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(ok ? 0.08 : 0.05),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
          ),
          child: Row(
            children: [
              Icon(ok ? Icons.verified : Icons.sync_problem, size: 16, color: ok ? Colors.white : scheme.error),
              const SizedBox(width: 6),
              Text(ok ? 'API: $health' : 'API: unknown'),
            ],
          ),
        ),
        const Spacer(),
        const _PulseIcon(),
      ],
    );
  }
}

class _PulseIcon extends StatefulWidget {
  const _PulseIcon();

  @override
  State<_PulseIcon> createState() => _PulseIconState();
}

class _PulseIconState extends State<_PulseIcon> with SingleTickerProviderStateMixin {
  late final AnimationController c =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))..repeat(reverse: true);

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: c,
      builder: (_, __) {
        final t = c.value;
        return Opacity(
          opacity: 0.55 + (t * 0.45),
          child: Transform.scale(
            scale: 0.95 + (t * 0.08),
            child: const Icon(Icons.auto_awesome, color: Colors.white),
          ),
        );
      },
    );
  }
}

class _EmptyResultCard extends StatelessWidget {
  final bool canRun;
  const _EmptyResultCard({super.key, required this.canRun});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Results', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.10)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.tips_and_updates, color: Colors.white),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      canRun ? 'Ready. Hit Analyze to fetch structured resume data.' : 'Pick a resume first.',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String text;
  const _ErrorBanner({required this.text});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.error.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.error.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: scheme.error),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _FadeSlide extends StatelessWidget {
  final int delayMs;
  final Widget child;
  const _FadeSlide({required this.delayMs, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 420 + delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 10),
            child: child,
          ),
        );
      },
    );
  }
}

class _AnimatedMonoBackground extends StatelessWidget {
  const _AnimatedMonoBackground();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(seconds: 2),
      curve: Curves.easeInOut,
      builder: (context, t, _) {
        return Positioned.fill(
          child: CustomPaint(
            painter: _GlowPainter(t),
          ),
        );
      },
    );
  }
}

class _GlowPainter extends CustomPainter {
  final double t;
  _GlowPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFF0B0B0C);
    canvas.drawRect(Offset.zero & size, bg);

    // Subtle drifting glows (monochrome)
    final p1 = Paint()..color = Colors.white.withOpacity(0.06);
    final p2 = Paint()..color = Colors.white.withOpacity(0.04);

    final o1 = Offset(size.width * (0.15 + 0.06 * t), size.height * (0.20 + 0.04 * (1 - t)));
    final o2 = Offset(size.width * (0.85 - 0.05 * t), size.height * (0.10 + 0.06 * t));

    canvas.drawCircle(o1, size.shortestSide * 0.45, p1);
    canvas.drawCircle(o2, size.shortestSide * 0.35, p2);
  }

  @override
  bool shouldRepaint(covariant _GlowPainter oldDelegate) => oldDelegate.t != t;
}
