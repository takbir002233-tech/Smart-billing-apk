import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:smart_billing_flutter/models/models.dart';
import 'package:smart_billing_flutter/services/storage_service.dart';

class PdfService {
  static Future<void> printReceipt(ElectricModel item, String month) async {
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5.landscape,
        margin: const pw.EdgeInsets.all(12),
        build: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.red900, width: 2),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Top Prayer
                pw.Center(
                  child: pw.Text(
                    StorageService.settings.receiptBismillah,
                    style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
                  ),
                ),
                pw.SizedBox(height: 2),

                // Header Row with Copy Badge
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: pw.BoxDecoration(
                        color: PdfColors.orange700,
                        borderRadius: pw.BorderRadius.circular(3),
                      ),
                      child: pw.Text(
                        StorageService.settings.receiptCopyBadge,
                        style: const pw.TextStyle(color: PdfColors.white, fontSize: 9),
                      ),
                    ),
                    pw.Text(
                      "${StorageService.settings.houseName} এর বিদ্যুৎ বিল রশিদ",
                      style: pw.TextStyle(
                        color: PdfColors.red800,
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(width: 40),
                  ],
                ),

                pw.Center(
                  child: pw.Text(
                    "মোবাইলঃ ${StorageService.settings.phoneNumbers}",
                    style: const pw.TextStyle(fontSize: 9, color: PdfColors.blue900),
                  ),
                ),
                pw.Divider(thickness: 0.5, color: PdfColors.grey400),

                // Date Row
                pw.Align(
                  alignment: pw.Alignment.centerRight,
                  child: pw.Text("তারিখঃ ${item.date}", style: const pw.TextStyle(fontSize: 10)),
                ),
                pw.SizedBox(height: 4),

                // Info Row 1
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text("নামঃ ${item.tenantName}", style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                    pw.Text("রুম নংঃ ${item.roomNo}", style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                    pw.Text("মাসঃ ${StorageService.formatBnMonthYear(month)}", style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
                pw.SizedBox(height: 4),

                // Info Row 2
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text("বর্তমান রিডিংঃ ${StorageService.toBn(item.currReading)}", style: const pw.TextStyle(fontSize: 10)),
                    pw.Text("সাবেক রিডিংঃ ${StorageService.toBn(item.prevReading)}", style: const pw.TextStyle(fontSize: 10)),
                    pw.Text("ব্যবহৃত রিডিংঃ ${StorageService.toBn(item.usedUnits)} ইউনিট", style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  ],
                ),
                pw.SizedBox(height: 6),

                // Total Bill Box
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      "সর্বমোট বিলঃ ৳${StorageService.toBnInt(item.totalBill)}",
                      style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900),
                    ),
                    pw.Text(
                      "১০% জরিমানাসহ মোটঃ ৳${StorageService.toBnInt(item.totalBill * 1.10)}",
                      style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.red900),
                    ),
                  ],
                ),
                pw.SizedBox(height: 6),

                // Notice Box
                pw.Container(
                  padding: const pw.EdgeInsets.all(5),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.red50,
                    border: pw.Border.all(color: PdfColors.red700, width: 0.8),
                  ),
                  child: pw.Text(
                    StorageService.settings.receiptNotice,
                    style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.red900),
                  ),
                ),
                pw.Spacer(),

                // Signatures
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Column(
                      children: [
                        pw.Container(width: 80, height: 0.5, color: PdfColors.grey700),
                        pw.SizedBox(height: 2),
                        pw.Text(StorageService.settings.signLeft, style: const pw.TextStyle(fontSize: 8)),
                      ],
                    ),
                    pw.Text(
                      StorageService.settings.receiptQuote,
                      style: pw.TextStyle(fontSize: 8, fontStyle: pw.FontStyle.italic, color: PdfColors.red900),
                    ),
                    pw.Column(
                      children: [
                        pw.Container(width: 80, height: 0.5, color: PdfColors.grey700),
                        pw.SizedBox(height: 2),
                        pw.Text(StorageService.settings.signRight, style: const pw.TextStyle(fontSize: 8)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'Electric_Bill_Room_${item.roomNo}_$month.pdf',
    );
  }

  static void shareWhatsApp(ElectricModel item, String month) {
    final monthBn = StorageService.formatBnMonthYear(month);
    final text = """🏢 *${StorageService.settings.houseName}*
🧾 *বিদ্যুৎ বিল রশিদ (ভাড়াটিয়া কপি)*
━━━━━━━━━━━━━━━━━━━
👤 *নাম:* ${item.tenantName}
🚪 *রুম নং:* ${item.roomNo}
📅 *বিল মাস:* $monthBn
━━━━━━━━━━━━━━━━━━━
🔹 *বর্তমান রিডিং:* ${StorageService.toBn(item.currReading)}
🔹 *সাবেক রিডিং:* ${StorageService.toBn(item.prevReading)}
⚡ *ব্যবহৃত রিডিং:* ${StorageService.toBn(item.usedUnits)} ইউনিট (@ ৳${StorageService.toBn(item.unitRate)})
━━━━━━━━━━━━━━━━━━━
💰 *সর্বমোট বিল:* ৳${StorageService.toBnInt(item.totalBill)}
⚠️ *১০ তারিখের পর ১০% জরিমানাসহ:* ৳${StorageService.toBnInt(item.totalBill * 1.10)}
━━━━━━━━━━━━━━━━━━━
📌 *বিল পরিশোধের শেষ তারিখ ১০ তারিখ।*

ধন্যবাদ।""";

    Share.share(text);
  }
}
