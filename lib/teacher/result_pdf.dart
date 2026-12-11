import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

class StudentResultPdfPage {
  // ================= SCHOOL DETAILS =================

  static const String schoolName = "CBF PUBLIC SCHOOL";
  static const String affiliationNo = "1254";
  static const String schoolCode = "TPS9555";
  static const String udiseCode = "TPSUC95554";
  static const String address = "FARIDABAD, HARYANA-121008";
  static const String phone = "9555442060, 9818068950";
  static const String email = "technicalhelpindia9@gmail.com";
  static const String website = "techinnovationapp.in";
  static const List<List<String>> subjects = [
    [
      "HINDI",
      "25",
      "19",
      "25",
      "25",
      "50",
      "45",
      "--",
      "--",
      "--",
      "--",
      "50",
      "Ab",
      "89/150",
      "59",
      "C1",
    ],
    [
      "EVS",
      "25",
      "20",
      "25",
      "25",
      "50",
      "48",
      "--",
      "--",
      "--",
      "--",
      "50",
      "49",
      "142/150",
      "95",
      "A1",
    ],
    [
      "MATH",
      "25",
      "20",
      "25",
      "25",
      "50",
      "48",
      "--",
      "--",
      "--",
      "--",
      "50",
      "48",
      "141/150",
      "94",
      "A1",
    ],
    [
      "SCIENCE",
      "25",
      "24",
      "25",
      "25",
      "50",
      "48",
      "--",
      "--",
      "--",
      "--",
      "50",
      "45",
      "141/150",
      "94",
      "A1",
    ],
    [
      "SST",
      "25",
      "25",
      "25",
      "25",
      "50",
      "50",
      "--",
      "--",
      "--",
      "--",
      "--",
      "--",
      "100/100",
      "100",
      "A1",
    ],
  ];

  // ================= HELPERS =================

  static String safe(dynamic value, [String fallback = "N/A"]) {
    if (value == null || value.toString().trim().isEmpty) {
      return fallback;
    }
    return value.toString();
  }

  static double toDouble(dynamic value) {
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String formatNumber(double value) {
    return value == value.toInt()
        ? value.toInt().toString()
        : value.toStringAsFixed(2);
  }

  static String getGrade(double percentage) {
    if (percentage >= 91) return "A1";
    if (percentage >= 81) return "A2";
    if (percentage >= 71) return "B1";
    if (percentage >= 61) return "B2";
    if (percentage >= 51) return "C1";
    if (percentage >= 41) return "C2";
    if (percentage >= 33) return "D";
    if (percentage >= 21) return "E1";
    return "E2";
  }

  static pw.TextStyle textStyle({
    double size = 9,
    bool bold = false,
    PdfColor color = PdfColors.black,
  }) {
    return pw.TextStyle(
      fontSize: size,
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
      color: color,
    );
  }

  static pw.Widget infoRow(String label, dynamic value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 105,
            child: pw.Text(label, style: textStyle(bold: true, size: 9)),
          ),
          pw.Expanded(child: pw.Text(safe(value), style: textStyle(size: 9))),
        ],
      ),
    );
  }

  static pw.Widget sectionTitle(String title) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.symmetric(vertical: 5),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
      ),
      child: pw.Center(
        child: pw.Text(title, style: textStyle(size: 11, bold: true)),
      ),
    );
  }

  static pw.Widget tableCell(
    String value, {
    bool bold = false,
    PdfColor background = PdfColors.white,
    double size = 8,
  }) {
    return pw.Container(
      alignment: pw.Alignment.center,
      padding: const pw.EdgeInsets.symmetric(horizontal: 3, vertical: 5),
      color: background,
      child: pw.Text(
        value,
        textAlign: pw.TextAlign.center,
        style: textStyle(size: size, bold: bold),
      ),
    );
  }

  // ================= GENERATE PDF =================

  static Future<Uint8List> generatePdf(Map student) async {
    final pdf = pw.Document();
    final logoData = await rootBundle.load('assets/images/logo.png');
    final logoImage = pw.MemoryImage(logoData.buffer.asUint8List());
    final List marks = student['Marks'] is List ? student['Marks'] : [];

    double totalMarks = 0;
    double obtainedMarks = 0;

    for (final mark in marks) {
      if (mark is! Map) continue;

      totalMarks += toDouble(mark['TotalMark']);

      if (mark['IsPresent']?.toString().toLowerCase() == 'yes') {
        obtainedMarks += toDouble(mark['GetMark']);
      }
    }

    final double percentage = totalMarks > 0
        ? (obtainedMarks / totalMarks) * 100
        : 0;

    getGrade(percentage);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(18),
        build: (context) {
          return pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey700, width: 1.5),
            ),
            padding: const pw.EdgeInsets.all(8),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // ================= HEADER =================
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      "Affiliation No: $affiliationNo",
                      style: textStyle(
                        size: 9,
                        bold: true,
                        color: PdfColors.red,
                      ),
                    ),
                    pw.Text(
                      "School Code: $schoolCode",
                      style: textStyle(
                        size: 9,
                        bold: true,
                        color: PdfColors.red,
                      ),
                    ),
                    pw.Text(
                      "UDISE Code: $udiseCode",
                      style: textStyle(
                        size: 9,
                        bold: true,
                        color: PdfColors.red,
                      ),
                    ),
                  ],
                ),

                pw.SizedBox(height: 12),
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    // LEFT SIDE CIRCULAR LOGO
                    pw.SizedBox(
                      width: 65,
                      height: 65,
                      child: pw.ClipOval(
                        child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                      ),
                    ),
                    // CENTER SCHOOL DETAILS
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.center,
                        children: [
                          pw.Text(
                            schoolName,
                            textAlign: pw.TextAlign.center,
                            style: textStyle(size: 22, bold: true),
                          ),

                          pw.SizedBox(height: 4),

                          pw.Container(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 4,
                            ),
                            decoration: pw.BoxDecoration(
                              color: PdfColors.red,
                              borderRadius: pw.BorderRadius.circular(12),
                            ),
                            child: pw.Text(
                              "AFFILIATED TO CBSE, NEW DELHI",
                              style: textStyle(
                                size: 9,
                                bold: true,
                                color: PdfColors.white,
                              ),
                            ),
                          ),

                          pw.SizedBox(height: 5),

                          pw.Text(
                            "Add:- $address",
                            textAlign: pw.TextAlign.center,
                            style: textStyle(size: 11, bold: true),
                          ),

                          pw.Text(
                            "Phone No:- $phone",
                            textAlign: pw.TextAlign.center,
                            style: textStyle(size: 10, bold: true),
                          ),

                          pw.Text(
                            "E-mail:- $email | Website:- $website",
                            textAlign: pw.TextAlign.center,
                            style: textStyle(
                              size: 8,
                              bold: true,
                              color: PdfColors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),

                    pw.SizedBox(width: 65),
                  ],
                ),

                pw.SizedBox(height: 7),

                // ================= REPORT TITLE =================
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.symmetric(vertical: 8),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.indigo900,
                    borderRadius: pw.BorderRadius.circular(5),
                  ),
                  child: pw.Center(
                    child: pw.Text(
                      "FINAL REPORT CARD",
                      style: textStyle(
                        size: 15,
                        bold: true,
                        color: PdfColors.white,
                      ),
                    ),
                  ),
                ),

                pw.SizedBox(height: 9),

                // ================= STUDENT DETAILS =================
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Container(
                      width: 65,
                      height: 80,
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(
                          color: PdfColors.black,
                          width: 0.8,
                        ),
                      ),
                      child: pw.Center(
                        child: pw.Text(
                          "Photo",
                          style: pw.TextStyle(
                            fontSize: 9,
                            color: PdfColors.grey600,
                          ),
                        ),
                      ),
                    ),

                    pw.SizedBox(width: 9),
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          infoRow("Student's Name:", student['StudentName']),
                          infoRow("Father's Name:", student['FatherName']),
                          infoRow("Mother's Name:", student['MotherName']),
                          infoRow(
                            "Class - Section:",
                            student['ClassSection'] ??
                                student['Class'] ??
                                student['Section'],
                          ),
                        ],
                      ),
                    ),
                    pw.SizedBox(width: 12),
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          infoRow(
                            "Academic Session:",
                            student['AcademicSession'] ?? student['Session'],
                          ),
                          infoRow(
                            "Date Of Birth:",
                            student['DOB'] ?? student['DateOfBirth'],
                          ),
                          infoRow("Roll No:", student['RollNo']),
                          infoRow("Admission No:", student['AdmissionNo']),
                        ],
                      ),
                    ),
                  ],
                ),

                pw.SizedBox(height: 8),

                // ================= SUBJECT MARKS =================
                pw.Container(height: 3, color: PdfColors.red),

                // ================= SUBJECT MARKS TABLE =================
                pw.Table(
                  border: pw.TableBorder.all(
                    color: PdfColors.grey400,
                    width: 0.5,
                  ),
                  columnWidths: {
                    0: const pw.FlexColumnWidth(2.2),
                    for (int i = 1; i <= 12; i++)
                      i: const pw.FlexColumnWidth(0.75),
                    13: const pw.FlexColumnWidth(1.25),
                    14: const pw.FlexColumnWidth(0.9),
                    15: const pw.FlexColumnWidth(0.8),
                  },
                  children: [
                    // ================= MAIN HEADER =================
                    pw.TableRow(
                      children: [
                        tableCell(
                          "SUBJECT NAME",
                          bold: true,
                          background: PdfColors.yellow,
                          size: 7,
                        ),

                        for (final heading in [
                          "FA-1",
                          "",
                          "FA-2",
                          "",
                          "SA-01",
                          "",
                          "FA-03",
                          "",
                          "FA-04",
                          "",
                          "SA-02",
                          "",
                        ])
                          tableCell(
                            heading,
                            bold: true,
                            background: PdfColors.yellow,
                            size: 7,
                          ),

                        tableCell(
                          "TOTAL",
                          bold: true,
                          background: PdfColors.yellow,
                          size: 7,
                        ),
                        tableCell(
                          "% MARKS",
                          bold: true,
                          background: PdfColors.yellow,
                          size: 7,
                        ),
                        tableCell(
                          "GRADE",
                          bold: true,
                          background: PdfColors.yellow,
                          size: 7,
                        ),
                      ],
                    ),

                    // ================= MAX / OBT HEADER =================
                    pw.TableRow(
                      children: [
                        tableCell("", background: PdfColors.yellow),

                        for (int i = 0; i < 6; i++) ...[
                          tableCell(
                            "Max",
                            bold: true,
                            background: PdfColors.yellow,
                            size: 7,
                          ),
                          tableCell(
                            "Obt",
                            bold: true,
                            background: PdfColors.yellow,
                            size: 7,
                          ),
                        ],

                        tableCell("", background: PdfColors.yellow),
                        tableCell("", background: PdfColors.yellow),
                        tableCell("", background: PdfColors.yellow),
                      ],
                    ),

                    // ================= SUBJECT ROWS =================
                    ...subjects.map((subject) {
                      return pw.TableRow(
                        children: [
                          for (int i = 0; i < subject.length; i++)
                            tableCell(
                              subject[i],
                              bold: i == 0,
                              size: 7.5,
                              background: PdfColors.white,
                            ),
                        ],
                      );
                    }),

                    // ================= TOTAL ROW =================
                    pw.TableRow(
                      children: [
                        for (final value in [
                          "Total",
                          "125",
                          "108",
                          "125",
                          "124",
                          "250",
                          "239",
                          "0",
                          "0",
                          "0",
                          "0",
                          "200",
                          "142",
                          "613/700",
                          "88",
                          "A2",
                        ])
                          tableCell(
                            value,
                            bold: true,
                            background: PdfColors.yellow,
                            size: 7.5,
                          ),
                      ],
                    ),
                  ],
                ),

                pw.SizedBox(height: 3),

                // ================= RESULT STATUS =================
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.symmetric(vertical: 4),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey400, width: 0.5),
                  ),
                  child: pw.Center(
                    child: pw.Text(
                      "PASSED",
                      style: textStyle(size: 10, bold: true),
                    ),
                  ),
                ),

                pw.SizedBox(height: 7),

                // ================= GRADE RANGE =================
                pw.Table(
                  border: pw.TableBorder.all(
                    color: PdfColors.grey400,
                    width: 0.5,
                  ),
                  children: [
                    pw.TableRow(
                      children: [
                        for (final value in [
                          "RANGE(%)",
                          "91-100",
                          "81-90",
                          "71-80",
                          "61-70",
                          "51-60",
                          "41-50",
                          "33-40",
                          "21-32",
                          "0-20",
                        ])
                          tableCell(
                            value,
                            bold: true,
                            background: PdfColors.yellow,
                            size: 7,
                          ),
                      ],
                    ),

                    pw.TableRow(
                      children: [
                        for (final value in [
                          "GRADE",
                          "A1",
                          "A2",
                          "B1",
                          "B2",
                          "C1",
                          "C2",
                          "D",
                          "E1",
                          "E2",
                        ])
                          tableCell(value, bold: true, size: 8),
                      ],
                    ),
                  ],
                ),

                pw.SizedBox(height: 7),
                // ================= REMARK =================
                pw.Row(
                  children: [
                    pw.Text("REMARK: ", style: textStyle(bold: true)),
                    pw.Expanded(
                      child: pw.Text(
                        safe(
                          student['Remark'],
                          "Your achievement is truly exceptional. Congratulations!",
                        ),
                        style: textStyle(size: 8),
                      ),
                    ),
                  ],
                ),

                pw.SizedBox(height: 8),

                // ================= SKILL GRADE =================
                sectionTitle("Skill Grade"),

                tableCell(
                  "COMMUNICATION",
                  bold: true,
                  background: PdfColors.grey200,
                ),
                tableCell(
                  safe(student['CommunicationGrade'], "A+"),
                  bold: true,
                ),

                pw.SizedBox(height: 6),

                // ================= LIFE SKILLS =================
                pw.Row(
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        children: [
                          sectionTitle("Life Skills"),
                          pw.Row(
                            children: [
                              pw.Expanded(
                                child: tableCell(
                                  "BEHAVIOR",
                                  bold: true,
                                  background: PdfColors.grey300,
                                ),
                              ),
                              pw.Expanded(
                                child: tableCell(
                                  "DISCIPLINE",
                                  bold: true,
                                  background: PdfColors.grey300,
                                ),
                              ),
                            ],
                          ),
                          pw.Row(
                            children: [
                              pw.Expanded(
                                child: tableCell(
                                  safe(student['BehaviorGrade'], "A+"),
                                ),
                              ),
                              pw.Expanded(
                                child: tableCell(
                                  safe(student['DisciplineGrade'], "A+"),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    pw.SizedBox(width: 5),
                    pw.Expanded(
                      child: pw.Column(
                        children: [
                          sectionTitle("Attitude & Values"),
                          pw.Row(
                            children: [
                              pw.Expanded(
                                child: tableCell(
                                  "LEARNING",
                                  bold: true,
                                  background: PdfColors.grey300,
                                ),
                              ),
                              pw.Expanded(
                                child: tableCell(
                                  "ETHICAL QUALITIES",
                                  bold: true,
                                  background: PdfColors.grey300,
                                  size: 7,
                                ),
                              ),
                            ],
                          ),
                          pw.Row(
                            children: [
                              pw.Expanded(
                                child: tableCell(
                                  safe(student['LearningGrade'], "A"),
                                ),
                              ),
                              pw.Expanded(
                                child: tableCell(
                                  safe(student['EthicalGrade'], "A"),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                pw.SizedBox(height: 6),

                // ================= ATTENDANCE =================
                sectionTitle("Attendance"),

                pw.Table(
                  border: pw.TableBorder.all(
                    color: PdfColors.grey400,
                    width: 0.5,
                  ),
                  children: [
                    pw.TableRow(
                      children: [
                        tableCell(
                          "First Semester",
                          bold: true,
                          background: PdfColors.grey300,
                        ),
                        tableCell(
                          "Second Semester",
                          bold: true,
                          background: PdfColors.grey300,
                        ),
                      ],
                    ),
                    pw.TableRow(
                      children: [
                        tableCell(
                          "Working Days: ${safe(student['FirstWorkingDays'], '--')}\n"
                          "Present Days: ${safe(student['FirstPresentDays'], '--')}",
                        ),
                        tableCell(
                          "Working Days: ${safe(student['SecondWorkingDays'], '--')}\n"
                          "Present Days: ${safe(student['SecondPresentDays'], '--')}",
                        ),
                      ],
                    ),
                  ],
                ),

                pw.Spacer(),

                // ================= SIGNATURES =================
                pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 45, bottom: 5),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                    children: [
                      signature("Teacher"),
                      signature("Parents/Guardian"),
                      signature("Principal"),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    return Uint8List.fromList(await pdf.save());
  }

  static pw.Widget signature(String title) {
    return pw.SizedBox(
      width: 115,
      child: pw.Column(
        children: [
          pw.Container(height: 1, color: PdfColors.black),
          pw.SizedBox(height: 4),
          pw.Text(title, style: textStyle(size: 10, bold: true)),
        ],
      ),
    );
  }

  // ================= PDF PREVIEW / DOWNLOAD =================

  static Future<void> previewPdf(Map student) async {
    final bytes = await generatePdf(student);

    await Printing.layoutPdf(
      onLayout: (format) async => bytes,
      format: PdfPageFormat.a4,
    );
  }

  // ================= SHARE PDF =================

  static Future<void> sharePdf(Map student) async {
    try {
      debugPrint("Generating PDF for sharing...");

      final bytes = await generatePdf(student);

      // Temporary directory
      final directory = await getTemporaryDirectory();

      // Ensure directory exists
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      // Safe filename
      final rollNo = safe(
        student['RollNo'],
        "Student",
      ).replaceAll(RegExp(r'[^\w-]'), '_');

      final fileName = 'Result_$rollNo.pdf';

      final file = File('${directory.path}/$fileName');

      // Save PDF
      await file.writeAsBytes(bytes, flush: true);

      debugPrint("PDF Saved Successfully: ${file.path}");

      // Share PDF
      final result = await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/pdf')],
          text: 'Student Result Card',
          subject: 'Student Result',
        ),
      );

      debugPrint("Share Status: ${result.status}");
    } catch (e, stack) {
      debugPrint("PDF SHARE ERROR: $e");
      debugPrint("$stack");
      rethrow;
    }
  }
}
