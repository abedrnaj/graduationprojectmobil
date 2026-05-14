import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/stone.dart';
import '../localization/app_translations.dart';

class PdfService {
  static Future<void> generateStonePdf(Stone stone, {String languageCode = 'en'}) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(AppTranslations.translate('pdf_title', languageCode), style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text('${AppTranslations.translate('name_label', languageCode)}: ${stone.name}', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.Text('${AppTranslations.translate('category_label', languageCode)}: ${stone.category}', style: const pw.TextStyle(fontSize: 16)),
              pw.SizedBox(height: 20),
              _buildDetailRow(AppTranslations.translate('color_label', languageCode), stone.color),
              _buildDetailRow(AppTranslations.translate('origin_label', languageCode), stone.origin),
              _buildDetailRow(AppTranslations.translate('usage_label', languageCode), stone.usage),
              _buildDetailRow(AppTranslations.translate('price_per_meter', languageCode), '\$${stone.pricePerMeter.toStringAsFixed(2)}'),
              pw.SizedBox(height: 20),
              pw.Text('${AppTranslations.translate('description_label', languageCode)}:', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.Paragraph(text: stone.description, style: const pw.TextStyle(fontSize: 14)),
              pw.Spacer(),
              pw.Divider(),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(AppTranslations.translate('pdf_footer', languageCode), style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: '${stone.name}_Details.pdf',
    );
  }

  static pw.Widget _buildDetailRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        children: [
          pw.Text('$label: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text(value),
        ],
      ),
    );
  }
}
