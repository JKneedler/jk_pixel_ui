import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'qv_button.dart';
import 'qv_draggable_sheet.dart';
import 'qv_text_styles.dart';
import '../style/qv_pixel_glyph.dart';
import '../style/qv_pixel_style_scope.dart';

/// The square close button in a sheet's header. Soft Bubble: a raised
/// button in the page colour (it sits on the sheet's raised surface) with
/// the pixel X glyph.
class QvSheetCloseButton extends StatelessWidget {
  const QvSheetCloseButton({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bubble = QvPixelStyleScope.of(context)?.bubbleLayout ?? false;
    return QvButton(
      width: size,
      height: size,
      buttonColor: bubble ? ButtonColor.surface : ButtonColor.surfaceContainer,
      onTap: () => Navigator.of(context).pop(),
      child: bubble
          ? Center(
              child: QvPixelGlyph(
                type: QvPixelGlyphType.close,
                size: 14,
                color: colorScheme.onSurface,
              ),
            )
          : Icon(
              Symbols.close,
              weight: 700,
              size: 18,
              color: colorScheme.onSurface,
            ),
    );
  }
}

/// The top row of a content-sized sheet: an optional [leading] image, the
/// title, and the close button. Every sheet closes with this button; only
/// confirmations (Cancel / Confirm) and forms have their own.
class QvSheetHeader extends StatelessWidget {
  const QvSheetHeader({super.key, required this.title, this.leading});

  final String title;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 10)],
          Expanded(
            child: Text(title,
                style: QvType.title
                    .copyWith(color: Theme.of(context).colorScheme.onSurface)),
          ),
          const QvSheetCloseButton(),
        ],
      ),
    );
  }
}

/// A modal-sheet shell for quick in-context actions — a title, a close
/// button, no icon. [body] is expected to manage its own bounded layout
/// (Expanded children, its own scrollables) — see
/// QvDraggableSheet.scrollableBody's own doc comment for why this always
/// passes false.
///
/// This widget only renders the shell — how it gets pushed onto the screen
/// (a bottom sheet, a nav-aware modal route, whatever navigation shape the
/// consuming app uses) is the app's own concern. Add a small app-side
/// helper wrapping QvPickerSheet in whatever `show...` call your app's own
/// navigation stack expects (Questvale's is `showQvPickerSheetModal` in
/// lib/cubits/home/, which wraps its own showNavAwareModalSheet).
class QvPickerSheet extends StatelessWidget {
  const QvPickerSheet({super.key, required this.title, required this.body});

  final String title;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return QvDraggableSheet(
      header: _PickerHeader(title: title),
      headerHeight: _PickerHeader.totalHeight,
      scrollableBody: false,
      body: body,
    );
  }
}

class _PickerHeader extends StatelessWidget {
  const _PickerHeader({required this.title});

  final String title;

  static const double _height = 44;
  static const double _bottomSpacing = 10;

  /// Total rendered height — QvDraggableSheet renders this as a fixed
  /// overlay above the body, so it needs to know how much room to reserve.
  static const double totalHeight = _height + _bottomSpacing;

  @override
  Widget build(BuildContext context) {
    ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bubble = QvPixelStyleScope.of(context)?.bubbleLayout ?? false;
    return Padding(
      padding: const EdgeInsets.only(bottom: _bottomSpacing),
      child: SizedBox(
        height: _height,
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: (bubble ? QvType.title : QvTextStyles.emphasis)
                    .copyWith(color: colorScheme.onSurface),
              ),
            ),
            const SizedBox(width: 12),
            QvSheetCloseButton(size: _height),
          ],
        ),
      ),
    );
  }
}
