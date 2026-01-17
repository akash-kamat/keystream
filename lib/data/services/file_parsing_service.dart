import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:docx_to_text/docx_to_text.dart';

class FileParsingService {
  /// Picks a file (PDF or DOCX) and returns its text content.
  /// Returns null if user cancels.
  /// Throws exception if parsing fails.
  Future<String?> pickAndParseFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
      );

      if (result == null || result.files.isEmpty) {
        return null;
      }

      final file = File(result.files.single.path!);
      final extension = result.files.single.extension?.toLowerCase();

      if (extension == 'pdf') {
        return await _parsePdf(file);
      } else if (extension == 'docx' || extension == 'doc') {
        return await _parseDocx(file);
      } else {
        throw Exception('Unsupported file format: $extension');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Parses a file from a given path. Returns null if unsupported or missing.
  Future<String?> parseFileFromPath(String path) async {
    final file = File(path);
    if (!await file.exists()) return null;

    final extension = path.split('.').last.toLowerCase();

    if (extension == 'pdf') {
      return _parsePdf(file);
    } else if (extension == 'docx' || extension == 'doc') {
      return _parseDocx(file);
    } else if (extension == 'txt' || extension == 'md') {
      try {
        final text = await file.readAsString();
        return text.trim();
      } catch (e) {
        throw Exception('Failed to read text file: $e');
      }
    }

    return null;
  }

  Future<String> _parsePdf(File file) async {
    PdfDocument? document;
    try {
      final bytes = await file.readAsBytes();
      document = PdfDocument(inputBytes: bytes);
      String text = PdfTextExtractor(document).extractText();
      return text.trim();
    } catch (e) {
      throw Exception('Failed to parse PDF: $e');
    } finally {
      document?.dispose();
    }
  }

  Future<String> _parseDocx(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final text = docxToText(bytes);
      return text.trim();
    } catch (e) {
      throw Exception('Failed to parse DOCX: $e');
    }
  }
}
