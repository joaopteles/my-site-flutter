import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/open_link.dart';

/// Botão que abre um link externo.
///
/// Na web abre em nova aba; no app, mostra um diálogo com o link
/// para copiar (sem dependências externas).
class LinkButton extends StatelessWidget {
  const LinkButton({
    required this.label,
    required this.url,
    required this.icon,
    this.filled = false,
    super.key,
  });

  final String label;
  final String url;
  final IconData icon;
  final bool filled;

  Future<void> _onPressed(BuildContext context) async {
    if (openLink(url)) {
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(label),
          content: SelectableText(url),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Fechar'),
            ),
            FilledButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: url));
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('Link copiado')));
                }
              },
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('Copiar link'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (filled) {
      return FilledButton.icon(
        onPressed: () => _onPressed(context),
        icon: Icon(icon, size: 19),
        label: Text(label),
      );
    }
    return OutlinedButton.icon(
      onPressed: () => _onPressed(context),
      icon: Icon(icon, size: 19),
      label: Text(label),
    );
  }
}
