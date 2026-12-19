import 'package:material_ui/material_ui.dart';

/// How long a deletion can be undone.
const undoWindow = Duration(seconds: 5);

/// "Deleted · Undo" for [undoWindow]. The deletion is already saved; Undo
/// brings it back.
void showUndoSnackBar(
  ScaffoldMessengerState messenger, {
  required String message,
  required String undoLabel,
  required VoidCallback onUndo,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: undoWindow,
        // A snack bar with an action stays until closed unless told not to.
        persist: false,
        action: SnackBarAction(label: undoLabel, onPressed: onUndo),
      ),
    );
}

/// A plain message, replacing any shown one.
void showMessage(ScaffoldMessengerState messenger, String message) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
