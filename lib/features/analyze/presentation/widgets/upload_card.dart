import 'package:flutter/material.dart';

class UploadCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final String? fileName;
  final VoidCallback onPick;
  final VoidCallback? onClear;

  const UploadCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.fileName,
    required this.onPick,
    this.onClear,
  });

  @override
  State<UploadCard> createState() => _UploadCardState();
}

class _UploadCardState extends State<UploadCard> {
  bool hover = false;

  @override
  Widget build(BuildContext context) {
    final hasFile = widget.fileName != null;
    final border = Colors.white.withOpacity(hover ? 0.18 : 0.10);
    final fill = Colors.white.withOpacity(hover ? 0.07 : 0.05);

    return MouseRegion(
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        transform: Matrix4.identity()..translate(0.0, hover ? -2.0 : 0.0),
        child: Card(
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(0.12)),
                  ),
                  child: Icon(hasFile ? Icons.check_circle : Icons.description, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(widget.fileName ?? widget.subtitle, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                if (widget.onClear != null)
                  IconButton(
                    onPressed: widget.onClear,
                    tooltip: 'Clear',
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                FilledButton.tonal(
                  onPressed: widget.onPick,
                  child: Text(hasFile ? 'Replace' : 'Pick'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
