import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

class PDFService {
  static Future<void> generateBookingReceipt({
    required String patientName,
    required String address,
    required String whatsappNumber,
    required String location,
    required String branch,
    required String treatmentDate,
    required String treatmentTime,
    required List<Map<String, dynamic>> treatments,
    required double totalAmount,
    required double discountAmount,
    required double advanceAmount,
    required double balanceAmount,
    required String paymentMethod,
  }) async {
    final pdf = pw.Document();

    // Load assets
    final logoBytes = await rootBundle.load('assets/logo-main.png');
    final logo = pw.MemoryImage(logoBytes.buffer.asUint8List());

    final backgroundBytes = await rootBundle.load('assets/background-pdf.png');
    final backgroundImage = pw.MemoryImage(
      backgroundBytes.buffer.asUint8List(),
    );

    // Current date and time
    final now = DateTime.now();
    final bookedOn = DateFormat('dd/MM/yyyy | hh:mm a').format(now);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return pw.Stack(
            children: [
              // Background watermark
              pw.Positioned(
                left: 50,
                top: 150,
                child: pw.Opacity(
                  opacity: 0.05,
                  child: pw.Image(backgroundImage, width: 400, height: 400),
                ),
              ),

              // Main content
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Header
                  _buildHeader(logo),

                  pw.SizedBox(height: 30),

                  // Patient Details Section
                  _buildPatientDetails(
                    patientName: patientName,
                    address: address,
                    whatsappNumber: whatsappNumber,
                    bookedOn: bookedOn,
                    treatmentDate: treatmentDate,
                    treatmentTime: treatmentTime,
                  ),

                  pw.SizedBox(height: 30),

                  // Treatments Table
                  _buildTreatmentsTable(treatments),

                  pw.SizedBox(height: 30),

                  // Totals Summary
                  _buildTotalsSummary(
                    totalAmount: totalAmount,
                    discountAmount: discountAmount,
                    advanceAmount: advanceAmount,
                    balanceAmount: balanceAmount,
                  ),

                  // pw.Spacer(),
                  pw.SizedBox(height: 50),

                  // Thank you message and signature
                  _buildFooterMessage(),

                  pw.SizedBox(height: 20),
                  pw.Spacer(),

                  // Disclaimer
                  _buildDisclaimer(),
                ],
              ),
            ],
          );
        },
      ),
    );

    // Save and share PDF
    await _savePDF(pdf, patientName);
  }

  static pw.Widget _buildHeader(pw.MemoryImage logo) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Logo
        pw.Container(
          width: 60,
          height: 60,
          decoration: pw.BoxDecoration(
            shape: pw.BoxShape.circle,
            border: pw.Border.all(color: PdfColors.green, width: 2),
          ),
          child: pw.ClipOval(child: pw.Image(logo, fit: pw.BoxFit.cover)),
        ),

        // Clinic Info
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(
              'KUMARAKOM',
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.black,
              ),
            ),
            pw.SizedBox(height: 5),
            pw.Text(
              'Cheepunkal P.O. Kumarakom, Kottayam,\nKerala - 686563',
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
              textAlign: pw.TextAlign.right,
            ),
            pw.SizedBox(height: 3),
            pw.Text(
              'Email: info@kumarakom.com',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
            ),
            pw.Text(
              'Mobile: +91 9876543210, +91 9876543211',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
            ),
            pw.Text(
              'GST: 32AABCU9603R1ZW',
              style: pw.TextStyle(
                fontSize: 8,
                color: PdfColors.grey500,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildPatientDetails({
    required String patientName,
    required String address,
    required String whatsappNumber,
    required String bookedOn,
    required String treatmentDate,
    required String treatmentTime,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Separator line
        pw.Container(
          height: 1,
          color: PdfColors.grey300,
          margin: const pw.EdgeInsets.only(bottom: 15),
        ),

        // Patient Details Title
        pw.Text(
          'Patient Details',
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.green,
          ),
        ),

        pw.SizedBox(height: 15),

        // Two column layout
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Left column
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  _buildDetailRow('Name', patientName),
                  pw.SizedBox(height: 8),
                  _buildDetailRow('Address', address),
                  pw.SizedBox(height: 8),
                  _buildDetailRow('WhatsApp Number', whatsappNumber),
                ],
              ),
            ),

            pw.SizedBox(width: 40),

            // Right column
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  _buildDetailRow('Booked On', bookedOn),
                  pw.SizedBox(height: 8),
                  _buildDetailRow('Treatment Date', treatmentDate),
                  pw.SizedBox(height: 8),
                  _buildDetailRow('Treatment Time', treatmentTime),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildDetailRow(String label, String value) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 100,
          child: pw.Text(
            '$label:',
            style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700),
          ),
        ),
        pw.Expanded(
          child: pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.black,
            ),
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildTreatmentsTable(
    List<Map<String, dynamic>> treatments,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Dotted separator
        pw.Container(
          height: 1,
          decoration: const pw.BoxDecoration(
            border: pw.Border(
              top: pw.BorderSide(
                color: PdfColors.grey400,
                width: 1,
                style: pw.BorderStyle.dashed,
              ),
            ),
          ),
          margin: const pw.EdgeInsets.only(bottom: 20),
        ),

        // Table
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
          columnWidths: {
            0: const pw.FlexColumnWidth(3),
            1: const pw.FlexColumnWidth(1.5),
            2: const pw.FlexColumnWidth(1),
            3: const pw.FlexColumnWidth(1),
            4: const pw.FlexColumnWidth(1.5),
          },
          children: [
            // Header
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.grey100),
              children: [
                _buildTableHeader('Treatment'),
                _buildTableHeader('Price'),
                _buildTableHeader('Male'),
                _buildTableHeader('Female'),
                _buildTableHeader('Total'),
              ],
            ),

            // Treatment rows
            ...treatments.map(
              (treatment) => pw.TableRow(
                children: [
                  _buildTableCell(treatment['name'] ?? ''),
                  _buildTableCell('Rs.${treatment['price'] ?? 230}'),
                  _buildTableCell('${treatment['male'] ?? 0}'),
                  _buildTableCell('${treatment['female'] ?? 0}'),
                  _buildTableCell(
                    'Rs.${treatment['total'] ?? 0}',
                    isTotal: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildTableHeader(String text) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 12,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.green,
        ),
      ),
    );
  }

  static pw.Widget _buildTableCell(String text, {bool isTotal = false}) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 11,
          fontWeight: isTotal ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: PdfColors.black,
        ),
        textAlign: isTotal ? pw.TextAlign.right : pw.TextAlign.left,
      ),
    );
  }

  static pw.Widget _buildTotalsSummary({
    required double totalAmount,
    required double discountAmount,
    required double advanceAmount,
    required double balanceAmount,
  }) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Container(
          width: 200,
          padding: const pw.EdgeInsets.all(15),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey300),
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              _buildTotalRow('Total Amount', totalAmount, isBold: true),
              pw.SizedBox(height: 5),
              _buildTotalRow('Discount', discountAmount),
              pw.SizedBox(height: 5),
              _buildTotalRow('Advance', advanceAmount),
              pw.SizedBox(height: 8),
              pw.Container(height: 1, color: PdfColors.grey300),
              pw.SizedBox(height: 8),
              _buildTotalRow(
                'Balance',
                balanceAmount,
                isBold: true,
                isBalance: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildTotalRow(
    String label,
    double amount, {
    bool isBold = false,
    bool isBalance = false,
  }) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: 11,
            fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
            color: PdfColors.black,
          ),
        ),
        pw.Text(
          'Rs.${NumberFormat('#,##,###').format(amount)}',
          style: pw.TextStyle(
            fontSize: 11,
            fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
            color: PdfColors.black,
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildFooterMessage() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.end,
          children: [
            pw.Text(
              'Thank you for choosing us',
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.green,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 5),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.end,
          children: [
            pw.Text(
              'We are committed to providing you with the best care and service.\nYour trust in us is greatly appreciated.',
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
              textAlign: pw.TextAlign.center,
            ),
          ],
        ),
        pw.SizedBox(height: 15),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.end,
          children: [
            pw.Text(
              'Authorized Signature',
              style: pw.TextStyle(
                fontSize: 10,
                fontStyle: pw.FontStyle.italic,
                color: PdfColors.grey600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildDisclaimer() {
    return pw.Column(
      children: [
        pw.Container(
          height: 1,
          decoration: const pw.BoxDecoration(
            border: pw.Border(
              top: pw.BorderSide(
                color: PdfColors.grey400,
                width: 1,
                style: pw.BorderStyle.dashed,
              ),
            ),
          ),
          margin: const pw.EdgeInsets.only(bottom: 10),
        ),
        pw.Center(
          child: pw.Text(
            'Booking amount is non-refundable, and it\'s important to arrive on the allotted time for your treatment.',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey500),
            textAlign: pw.TextAlign.center,
          ),
        ),
      ],
    );
  }

  static Future<void> _savePDF(pw.Document pdf, String patientName) async {
    try {
      final fileName =
          'booking_receipt_${patientName.replaceAll(' ', '_')}_${DateFormat('ddMMyyyy_HHmmss').format(DateTime.now())}.pdf';

      // Use printing package to save and share PDF
      await Printing.sharePdf(bytes: await pdf.save(), filename: fileName);
    } catch (e) {
      throw Exception('Failed to generate PDF: $e');
    }
  }
}
