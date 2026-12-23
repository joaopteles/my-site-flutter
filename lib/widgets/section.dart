import 'package:flutter/material.dart';

/// Seção da página com título, subtítulo opcional e largura máxima
/// confortável para leitura em telas grandes.
class Section extends StatelessWidget {
  const Section({
    required this.title,
    required this.child,
    this.eyebrow,
    super.key,
  });

  final String title;
  final String? eyebrow;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (eyebrow != null) ...<Widget>[
                Text(
                  eyebrow!.toUpperCase(),
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.2,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Text(title, style: theme.textTheme.headlineMedium),
              const SizedBox(height: 28),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
