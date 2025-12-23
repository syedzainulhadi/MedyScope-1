import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../../services/groq_api.dart';
import '../../medicine_search/presentation/pages/alternatives_page.dart';
import '../../medicine_alternatives/presentation/pages/alternatives_result_page.dart';

class OCRScannerPage extends StatefulWidget {
  const OCRScannerPage({Key? key}) : super(key: key);

  @override
  State<OCRScannerPage> createState() => _OCRScannerPageState();
}

class _OCRScannerPageState extends State<OCRScannerPage> {
  File? _image;
  String _extractedText = '';
  String _aiAnalysis = '';
  List<String> _extractedMedicines = [];
  bool _isProcessing = false;
  bool _isAnalyzing = false;
  final ImagePicker _picker = ImagePicker();
  final TextRecognizer _textRecognizer =
      TextRecognizer(script: TextRecognitionScript.latin);

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        setState(() {
          _image = File(pickedFile.path);
          _extractedText = '';
          _aiAnalysis = '';
          _extractedMedicines = [];
        });
        await _processImage();
      }
    } catch (e) {
      _showSnackBar('Error picking image: $e', isError: true);
    }
  }

  Future<void> _processImage() async {
    if (_image == null) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final inputImage = InputImage.fromFile(_image!);
      final RecognizedText recognizedText =
          await _textRecognizer.processImage(inputImage);

      setState(() {
        _extractedText = recognizedText.text;
        _isProcessing = false;
      });

      if (_extractedText.isNotEmpty) {
        await _analyzeWithAI();
      } else {
        _showSnackBar('No text found in the image', isError: true);
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });
      _showSnackBar('Error processing image: $e', isError: true);
    }
  }

  Future<void> _analyzeWithAI() async {
    if (_extractedText.isEmpty) return;

    setState(() {
      _isAnalyzing = true;
    });

    try {
      // Get AI analysis
      final analysisPrompt = '''You are a medical prescription analyzer. 
Analyze the following prescription text and provide:
1. Summary of medicines prescribed
2. Possible conditions/illnesses being treated
3. General purpose of the prescription
4. Important notes or warnings (if any)

Keep the response concise and helpful.''';

      final analysisResponse = await GroqAPI.sendMessage(
        message: 'Analyze this prescription:\n\n$_extractedText',
        systemPrompt: analysisPrompt,
      );

      // Extract medicine names
      final medicinePrompt = '''Extract ONLY the medicine names from this prescription text.
Return a simple comma-separated list of medicine names, nothing else.
Example format: Medicine1, Medicine2, Medicine3

If no medicines found, return: No medicines found''';

      final medicinesResponse = await GroqAPI.sendMessage(
        message: 'Extract medicine names:\n\n$_extractedText',
        systemPrompt: medicinePrompt,
      );

      // Parse medicine names
      List<String> medicines = [];
      if (!medicinesResponse.toLowerCase().contains('no medicines found')) {
        medicines = medicinesResponse
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty && e.length > 2)
            .toList();
      }

      setState(() {
        _aiAnalysis = analysisResponse;
        _extractedMedicines = medicines;
        _isAnalyzing = false;
      });
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
      });
      _showSnackBar('Error analyzing prescription: $e', isError: true);
    }
  }

  Future<void> _downloadPDF() async {
    if (_extractedText.isEmpty) {
      _showSnackBar('No text to save', isError: true);
      return;
    }

    final status = await Permission.storage.request();
    if (!status.isGranted) {
      _showSnackBar('Storage permission denied', isError: true);
      return;
    }

    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return [
              pw.Header(
                level: 0,
                child: pw.Text(
                  'MedyScope - Prescription Scan',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text(
                'Extracted Text:',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                _extractedText,
                style: const pw.TextStyle(fontSize: 12),
              ),
              if (_aiAnalysis.isNotEmpty) ...[
                pw.SizedBox(height: 30),
                pw.Text(
                  'AI Analysis:',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  _aiAnalysis,
                  style: const pw.TextStyle(fontSize: 12),
                ),
              ],
              if (_extractedMedicines.isNotEmpty) ...[
                pw.SizedBox(height: 30),
                pw.Text(
                  'Extracted Medicines:',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  _extractedMedicines.join(', '),
                  style: const pw.TextStyle(fontSize: 12),
                ),
              ],
            ];
          },
        ),
      );

      final output = await getExternalStorageDirectory();
      final file = File(
          '${output!.path}/prescription_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await file.writeAsBytes(await pdf.save());

      _showSnackBar('PDF saved to: ${file.path}');
    } catch (e) {
      _showSnackBar('Error saving PDF: $e', isError: true);
    }
  }

  void _showMedicineOptions(String medicineName) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),
            
            // Medicine name
            Text(
              medicineName,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            const Text(
              'What would you like to do?',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 30),

            // Medicine Aggregator Button
            _OptionButton(
              icon: Icons.compare_arrows,
              title: 'Compare Prices',
              subtitle: 'Find this medicine across different platforms',
              color: Colors.orange,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AlternativesPage(medicineName: medicineName),
                  ),
                );
              },
            ),
            const SizedBox(height: 15),

            // Medicine Alternatives Button
            _OptionButton(
              icon: Icons.medical_services,
              title: 'Find Alternatives',
              subtitle: 'Discover cheaper alternatives with same composition',
              color: Colors.purple,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AlternativesResultPage(medicineName: medicineName),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Prescription Scanner'),
        backgroundColor: Colors.blue,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Selection
            if (_image == null)
              Column(
                children: [
                  const SizedBox(height: 40),
                  const Icon(
                    Icons.document_scanner,
                    size: 100,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Scan Your Prescription',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Take a photo or choose from gallery',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _pickImage(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('Camera'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _pickImage(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library),
                          label: const Text('Gallery'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[700],
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image Preview
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.file(
                      _image!,
                      width: double.infinity,
                      height: 250,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => setState(() {
                            _image = null;
                            _extractedText = '';
                            _aiAnalysis = '';
                            _extractedMedicines = [];
                          }),
                          icon: const Icon(Icons.refresh),
                          label: const Text('New Scan'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.blue,
                            side: const BorderSide(color: Colors.blue),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed:
                              _extractedText.isEmpty ? null : _downloadPDF,
                          icon: const Icon(Icons.download),
                          label: const Text('Save PDF'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),

                  // Processing Indicator
                  if (_isProcessing)
                    const Center(
                      child: Column(
                        children: [
                          CircularProgressIndicator(color: Colors.blue),
                          SizedBox(height: 15),
                          Text(
                            'Extracting text...',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),

                  // Extracted Text
                  if (_extractedText.isNotEmpty && !_isProcessing) ...[
                    const Text(
                      '📄 Extracted Text',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Text(
                        _extractedText,
                        style: const TextStyle(fontSize: 14, height: 1.5),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],

                  // AI Analysis
                  if (_isAnalyzing)
                    const Center(
                      child: Column(
                        children: [
                          CircularProgressIndicator(color: Colors.blue),
                          SizedBox(height: 15),
                          Text(
                            'Analyzing prescription...',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),

                  if (_aiAnalysis.isNotEmpty && !_isAnalyzing) ...[
                    const Text(
                      '🤖 AI Analysis',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.blue[200]!),
                      ),
                      child: Text(
                        _aiAnalysis,
                        style: const TextStyle(fontSize: 14, height: 1.5),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],

                  // Extracted Medicines
                  if (_extractedMedicines.isNotEmpty && !_isAnalyzing) ...[
                    const Text(
                      '💊 Extracted Medicines',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Tap on any medicine to compare prices or find alternatives',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 15),
                    ..._extractedMedicines.map((medicine) => _MedicineChip(
                          medicineName: medicine,
                          onTap: () => _showMedicineOptions(medicine),
                        )),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _textRecognizer.close();
    super.dispose();
  }
}

// Medicine Chip Widget
class _MedicineChip extends StatelessWidget {
  final String medicineName;
  final VoidCallback onTap;

  const _MedicineChip({
    required this.medicineName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.blue[200]!),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.medication,
                  color: Colors.blue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  medicineName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 18,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Option Button Widget for Bottom Sheet
class _OptionButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _OptionButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: color, size: 20),
          ],
        ),
      ),
    );
  }
}