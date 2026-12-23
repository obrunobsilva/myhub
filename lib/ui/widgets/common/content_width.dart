import 'package:material_ui/material_ui.dart';

/// Limita a largura do conteúdo e o centraliza. Em celulares não muda nada;
/// em tablets, janelas largas e desktop evita listas e cards esticados.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child, this.maxWidth = 640});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      );
}
