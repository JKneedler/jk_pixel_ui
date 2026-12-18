import 'package:flutter/material.dart';
import 'qv_button.dart';
import 'qv_background.dart';
import 'qv_text_styles.dart';

/// Confirmation for an action: a bottom sheet with Cancel and Confirm side
/// by side, within thumb reach.
class QvConfirmationModal {
  QvConfirmationModal._();

  /// [destructive] draws the confirm button as a red action.
  static Future<void> showModal(
    BuildContext context, {
    required String title,
    required String description,
    required String confirmLabel,
    required Future<void> Function() onConfirm,
    bool destructive = false,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (context) => _ConfirmationSheet(
        title: title,
        description: description,
        confirmLabel: confirmLabel,
        onConfirm: onConfirm,
        destructive: destructive,
      ),
    );
  }
}

class _ConfirmationSheet extends StatelessWidget {
  final String title;
  final String description;
  final String confirmLabel;
  final Future<void> Function() onConfirm;
  final bool destructive;

  const _ConfirmationSheet({
    required this.title,
    required this.description,
    required this.confirmLabel,
    required this.onConfirm,
    required this.destructive,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return QvBackground(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: QvType.title.copyWith(color: colorScheme.onSurface),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              style: QvType.body.copyWith(
                height: 1.25,
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: QvButton(
                    height: 52,
                    buttonColor: ButtonColor.surface,
                    onTap: () => Navigator.pop(context),
                    child: Center(
                      child: Text(
                        'Cancel',
                        style:
                            QvType.body.copyWith(color: colorScheme.onSurface),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QvButton(
                    height: 52,
                    buttonColor:
                        destructive ? ButtonColor.fireRed : ButtonColor.primary,
                    onTap: () async {
                      Navigator.pop(context);
                      await onConfirm();
                    },
                    child: Center(
                      child: Text(
                        confirmLabel,
                        style: QvType.body.copyWith(
                            color: destructive
                                ? Colors.white
                                : colorScheme.onPrimary),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
