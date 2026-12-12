import 'package:flutter/material.dart';

/// Tiny dependency-free markdown renderer for lesson theory: headings
/// (`#`, `##`), bullet lists (`- `), `**bold**`, `*italic*` and `` `code` ``.
/// Fenced code blocks are handled separately by the callers.
class MarkdownLiteText extends StatelessWidget {
  const MarkdownLiteText(this.text, {super.key, this.selectable = true});

  final String text;
  final bool selectable;

  static final RegExp _inline = RegExp(
    r'(\*\*[^*\n]+\*\*|\*[^*\n]+\*|`[^`\n]+`)',
  );

  List<InlineSpan> _spans(String line, TextStyle base, ThemeData theme) {
    final spans = <InlineSpan>[];
    var cursor = 0;
    for (final m in _inline.allMatches(line)) {
      if (m.start > cursor) {
        spans.add(TextSpan(text: line.substring(cursor, m.start)));
      }
      final token = m.group(0)!;
      if (token.startsWith('**')) {
        spans.add(
          TextSpan(
            text: token.substring(2, token.length - 2),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        );
      } else if (token.startsWith('`')) {
        spans.add(
          TextSpan(
            text: token.substring(1, token.length - 1),
            style: TextStyle(
              fontFamily: 'monospace',
              backgroundColor:
                  theme.colorScheme.primary.withValues(alpha: 0.12),
            ),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: token.substring(1, token.length - 1),
            style: const TextStyle(fontStyle: FontStyle.italic),
          ),
        );
      }
      cursor = m.end;
    }
    if (cursor < line.length) spans.add(TextSpan(text: line.substring(cursor)));
    return spans;
  }

  Widget _rich(List<InlineSpan> spans, TextStyle? style) {
    final span = TextSpan(style: style, children: spans);
    return selectable ? SelectableText.rich(span) : Text.rich(span);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final body = theme.textTheme.bodyLarge?.copyWith(height: 1.6) ??
        const TextStyle(height: 1.6);
    final children = <Widget>[];
    final paragraph = <String>[];

    void flushParagraph() {
      if (paragraph.isEmpty) return;
      children.add(
        _rich(_spans(paragraph.join('\n'), body, theme), body),
      );
      paragraph.clear();
    }

    for (final raw in text.split('\n')) {
      final line = raw.trimRight();
      if (line.trim().isEmpty) {
        flushParagraph();
        continue;
      }
      if (line.startsWith('## ') || line.startsWith('# ')) {
        flushParagraph();
        final isH1 = line.startsWith('# ');
        final style = (isH1
                ? theme.textTheme.headlineSmall
                : theme.textTheme.titleLarge)
            ?.copyWith(fontWeight: FontWeight.w800);
        children.add(
          _rich(
            _spans(line.substring(isH1 ? 2 : 3), style ?? body, theme),
            style,
          ),
        );
      } else if (line.startsWith('- ') || line.startsWith('* ')) {
        flushParagraph();
        children.add(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4, right: 8),
                child: Text('•', style: body),
              ),
              Expanded(
                child: _rich(_spans(line.substring(2), body, theme), body),
              ),
            ],
          ),
        );
      } else {
        paragraph.add(line);
      }
    }
    flushParagraph();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          children[i],
        ],
      ],
    );
  }
}
