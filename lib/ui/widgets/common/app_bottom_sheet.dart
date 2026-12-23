import 'package:material_ui/material_ui.dart';

/// Bottom sheet padrão do app (rolável e acima do teclado).
Future<void> showAppBottomSheet(BuildContext context, Widget child) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(sheetContext).bottom + 20),
      child: SingleChildScrollView(child: child),
    ),
  );
}
