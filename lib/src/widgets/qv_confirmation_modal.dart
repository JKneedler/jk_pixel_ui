import 'package:flutter/material.dart';
import 'qv_button.dart';
import 'qv_metal_corner_border.dart';
import 'qv_background.dart';
import 'qv_text_styles.dart';
import '../style/qv_pixel_glyph.dart';
import '../style/qv_pixel_style_scope.dart';

/// Generic destructive-action confirmation dialog, matching
/// QuestFleeConfirmationModal's look but parameterized for reuse (e.g. the
/// Settings page's admin actions).
class QvConfirmationModal extends StatelessWidget {
  final String title;
  final String description;
  final String confirmLabel;
  final Future<void> Function() onConfirm;

  /// Draws the confirm button as a destructive (red) action. Only used by
  /// the bubble layout's sheet.
  final bool destructive;

  const QvConfirmationModal({
    super.key,
    required this.title,
    required this.description,
    required this.confirmLabel,
    required this.onConfirm,
    this.destructive = false,
  });

  static Future<void> showModal(
    BuildContext context, {
    required String title,
    required String description,
    required String confirmLabel,
    required Future<void> Function() onConfirm,
    bool destructive = false,
  }) {
    // Bubble layout: a bottom sheet with Cancel and Confirm side by side,
    // within thumb reach, instead of a centred dialog with a corner "x".
    if (QvPixelStyleScope.peek(context)?.bubbleLayout ?? false) {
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
    return showDialog<void>(
      context: context,
      builder: (context) => QvConfirmationModal(
        title: title,
        description: description,
        confirmLabel: confirmLabel,
        onConfirm: onConfirm,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bubble = QvPixelStyleScope.of(context)?.bubbleLayout ?? false;
    return Center(
      child: SizedBox(
        width: 360,
        height: 280,
        child: QvMetalCornerBorder(
          // Bubble: dialogs sit on the raised container colour, like sheets.
          color: bubble ? colorScheme.surfaceContainer : null,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                      child: SizedBox(
                    height: 54,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        title,
                        style: bubble
                            ? QvTextStyles.heading
                                .copyWith(color: colorScheme.onSurface)
                            : QvTextStyles.heading,
                      ),
                    ),
                  )),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    behavior: HitTestBehavior.opaque,
                    child: bubble
                        ? SizedBox(
                            width: 32,
                            height: 54,
                            child: Center(
                              child: QvPixelGlyph(
                                type: QvPixelGlyphType.close,
                                size: 16,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          )
                        : SizedBox(
                            width: 20,
                            height: 40,
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: Text(
                                'x',
                                style: QvTextStyles.display
                                    .copyWith(fontWeight: FontWeight.w500),
                              ),
                            ),
                          ),
                  ),
                ],
              ),
              Container(
                height: 2,
                width: MediaQuery.of(context).size.width * 0.7,
                color: colorScheme.secondary,
              ),
              SizedBox(height: 10),
              Expanded(
                child: Text(
                  description,
                  style:
                      QvTextStyles.note.copyWith(color: colorScheme.onSurface),
                  textAlign: TextAlign.center,
                ),
              ),
              QvButton(
                onTap: () async {
                  Navigator.pop(context);
                  await onConfirm();
                },
                width: 200,
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                buttonColor: ButtonColor.primary,
                child: Center(
                  child: Text(
                    confirmLabel,
                    style: bubble
                        ? QvTextStyles.subtitle
                            .copyWith(color: colorScheme.onPrimary)
                        : QvTextStyles.overlay
                            .copyWith(color: colorScheme.secondary),
                  ),
                ),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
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
