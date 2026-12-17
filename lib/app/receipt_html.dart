import 'dart:convert';

import '../data/models/models.dart';
import 'format.dart';

/// The receipt as a standalone HTML document, 80 mm wide.
///
/// It is printed from its own document (see printing.dart), so the app chrome
/// is never on the page and the print dialog only ever sees the receipt.
String receiptHtml(Order order, {String fontUrl = ''}) {
  final StringBuffer lines = StringBuffer();
  for (final OrderLine line in order.lines) {
    lines.writeln('<div class="line">');
    lines.writeln('<div class="name">${_esc(line.description)}</div>');
    lines.writeln(
      '<div class="row"><span>${line.quantity} × '
      '${_esc(Fmt.money(line.unitPrice))}</span>'
      '<span>${_esc(Fmt.money(line.total))}</span></div>',
    );
    if (line.lensSpecSummary.isNotEmpty) {
      lines.writeln(
        '<div class="spec">${_esc(line.lensSpecSummary)}</div>',
      );
    }
    lines.writeln('</div>');
  }

  final Prescription? prescription = order.prescription;
  String prescriptionHtml = '';
  if (prescription != null && !prescription.isEmpty) {
    String cell(EyePrescription eye, String column) {
      switch (column) {
        case 'SPH':
          return eye.sph == null ? '—' : '${eye.sph}';
        case 'CYL':
          return eye.cyl == null ? '—' : '${eye.cyl}';
        case 'AXIS':
          return eye.axis == null ? '—' : '${eye.axis}';
        case 'ADD':
          return eye.add == null ? '—' : '${eye.add}';
        case 'PD':
          return eye.pd == null ? '—' : '${eye.pd}';
      }
      return '—';
    }

    const List<String> columns = <String>['SPH', 'CYL', 'AXIS', 'ADD', 'PD'];
    prescriptionHtml = '<div class="divider"></div>'
        '<div class="title">الروشتة</div>'
        '<table class="rx"><thead><tr><th>العين</th>'
        '${columns.map((String c) => '<th>$c</th>').join()}'
        '</tr></thead><tbody>'
        '<tr><td>يمين</td>${columns.map((String c) => '<td>${cell(prescription.right, c)}</td>').join()}</tr>'
        '<tr><td>شمال</td>${columns.map((String c) => '<td>${cell(prescription.left, c)}</td>').join()}</tr>'
        '</tbody></table>';
  }

  final String fontFace = fontUrl.isEmpty
      ? ''
      : "@font-face { font-family: 'ReceiptArabic'; src: url('$fontUrl') format('truetype'); font-weight: 400; }";

  return '''<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8">
<title>إيصال أوردر #${order.orderNo}</title>
<style>
  $fontFace
  @page { size: 80mm auto; margin: 0; }
  * { box-sizing: border-box; }
  html, body { margin: 0; padding: 0; background: #ffffff; color: #000000; }
  body {
    width: 80mm;
    padding: 4mm 3mm 6mm;
    font-family: ${fontUrl.isEmpty ? "'Tahoma', 'Arial'" : "'ReceiptArabic', 'Tahoma', 'Arial'"};
    font-size: 11px;
    line-height: 1.6;
    -webkit-print-color-adjust: exact;
  }
  .center { text-align: center; }
  .shop { font-size: 17px; font-weight: 700; letter-spacing: .5px; }
  .tagline { font-size: 9px; }
  .divider { border-top: 1px solid #000; margin: 6px 0; }
  .title { font-weight: 700; font-size: 11px; margin-bottom: 2px; }
  .row { display: flex; justify-content: space-between; gap: 6px; }
  .line { margin-bottom: 3px; }
  .name { font-weight: 700; }
  .spec { font-size: 9px; }
  .muted { font-size: 9px; }
  .total { font-size: 14px; font-weight: 700; }
  table.rx { width: 100%; border-collapse: collapse; font-size: 9px; }
  table.rx th, table.rx td { border: 1px solid #000; padding: 1px 2px; text-align: center; }
  .footer { margin-top: 6px; font-size: 10px; }
</style>
</head>
<body>
  <div class="center">
    <div class="shop">بصار</div>
    <div class="tagline">نظام إدارة متاجر النظارات</div>
  </div>
  <div class="divider"></div>
  <div class="row"><span>أوردر #${order.orderNo}</span><span>${_esc(Fmt.dateTime(order.createdAt))}</span></div>
  <div class="row"><span>العميل</span><span>${_esc(order.customerName)}</span></div>
  ${order.customerPhone.isEmpty ? '' : '<div class="row"><span>الموبايل</span><span>${_esc(order.customerPhone)}</span></div>'}
  <div class="divider"></div>
  $lines
  $prescriptionHtml
  <div class="divider"></div>
  <div class="row"><span>الإجمالي</span><span class="total">${_esc(Fmt.money(order.total))}</span></div>
  <div class="row"><span>المدفوع</span><span>${_esc(Fmt.money(order.amountPaid))}</span></div>
  <div class="row"><span>الباقي</span><span>${_esc(Fmt.money(order.remaining))}</span></div>
  <div class="divider"></div>
  <div class="row muted"><span>الموظف</span><span>${_esc(order.createdByName)}</span></div>
  <div class="footer center">شكرًا لزيارتكم — بصار</div>
</body>
</html>''';
}

String _esc(String value) => const HtmlEscape().convert(value);
