import 'dart:html' as html;

/// Prints a standalone HTML document through the browser's print dialog.
///
/// The document goes into a hidden iframe sized to 80 mm, so the page the
/// printer sees is the receipt alone, with the @page rule from receipt_html.
Future<bool> printHtmlDocument(String document) async {
  final html.IFrameElement frame = html.IFrameElement()
    ..setAttribute('data-receipt', '1')
    ..setAttribute('aria-hidden', 'true')
    ..style.position = 'fixed'
    ..style.right = '0'
    ..style.bottom = '0'
    ..style.width = '80mm'
    ..style.height = '0'
    ..style.border = '0'
    ..srcdoc = document;
  html.document.body?.append(frame);
  await frame.onLoad.first;
  final html.WindowBase? base = frame.contentWindow;
  if (base is! html.Window) {
    frame.remove();
    return false;
  }
  frame.focus();
  base.print();
  // The dialog is modal to the user, not to us; the frame is removed on the
  // next frame so the app underneath is untouched either way.
  Future<void>.delayed(const Duration(seconds: 1), frame.remove);
  return true;
}
