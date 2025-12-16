import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Restored `ReportCreatePage` with image picking, location capture,
/// and a simple AI-analysis helper that calls OpenAI Chat Completions
/// if `OPENAI_API_KEY` is present in the environment (`.env`).
class ReportCreatePage extends StatefulWidget {
  const ReportCreatePage({super.key});

  @override
  State<ReportCreatePage> createState() => _ReportCreatePageState();
}

class _ReportCreatePageState extends State<ReportCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();

  XFile? _pickedImage;
  Position? _position;
  String? _aiAnalysis;
  bool _loading = false;

  final _categories = <String>[
    'Roads & Potholes',
    'Water & Sanitation',
    'Electricity',
    'Environment',
    'Other',
  ];
  String? _selectedCategory;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1600,
        imageQuality: 80,
      );
      if (file == null) return;
      setState(() => _pickedImage = file);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Image pick failed: $e')));
    }
  }

  Future<void> _getLocation() async {
    try {
      setState(() => _loading = true);
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );
      setState(() => _position = pos);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Location failed: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _analyzeImageWithAI() async {
    if (_pickedImage == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Pick an image first')));
      return;
    }

    final apiKey = dotenv.env['OPENAI_API_KEY'];
    final model = dotenv.env['OPENAI_MODEL'] ?? 'gpt-4o';

    if (apiKey == null || apiKey.isEmpty) {
      setState(
        () => _aiAnalysis = 'OPENAI_API_KEY not set in environment (.env)',
      );
      return;
    }

    try {
      setState(() {
        _loading = true;
        _aiAnalysis = null;
      });

      final bytes = await _pickedImage!.readAsBytes();
      final base64Image = base64Encode(bytes);

      final prompt =
          '''
You are an assistant that inspects an image (base64-encoded). Provide a concise JSON object with keys: "labels" (array of short labels), "confidence" (0-1), and "notes" (short text). The image is provided as: data:image/jpeg;base64,$base64Image
''';

      final uri = Uri.parse('https://api.openai.com/v1/chat/completions');
      final resp = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': model,
          'messages': [
            {
              'role': 'system',
              'content': 'You are a helpful image analysis assistant.',
            },
            {'role': 'user', 'content': prompt},
          ],
          'max_tokens': 300,
          'temperature': 0.0,
        }),
      );

      if (resp.statusCode != 200) {
        setState(() => _aiAnalysis = 'AI request failed: ${resp.statusCode}');
        return;
      }

      final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
      final choices = decoded['choices'] as List<dynamic>?;
      final content = choices != null && choices.isNotEmpty
          ? (choices[0]['message']?['content'] as String?) ?? ''
          : '';

      setState(() => _aiAnalysis = content.trim());
    } catch (e) {
      setState(() => _aiAnalysis = 'AI analysis error: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _submitReport() {
    if (!_formKey.currentState!.validate()) return;
    // Implement saving/uploading to Firestore/Storage as needed.
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Report submitted (stub)')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Report')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Enter a title' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionCtrl,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 4,
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Enter a description' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(labelText: 'Category'),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCategory = v),
                validator: (v) =>
                    (v ?? '').isEmpty ? 'Select a category' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Pick Image'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _getLocation,
                    icon: const Icon(Icons.my_location),
                    label: const Text('Get Location'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_pickedImage != null) ...[
                SizedBox(
                  height: 200,
                  child: Image.file(
                    File(_pickedImage!.path),
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _analyzeImageWithAI,
                  child: _loading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Analyze Image (AI)'),
                ),
              ],
              const SizedBox(height: 12),
              if (_position != null)
                Text(
                  'Location: ${_position!.latitude.toStringAsFixed(6)}, ${_position!.longitude.toStringAsFixed(6)}',
                ),
              const SizedBox(height: 12),
              if (_aiAnalysis != null) ...[
                const Text(
                  'AI Analysis',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(_aiAnalysis!),
                ),
                const SizedBox(height: 12),
              ],
              ElevatedButton(
                onPressed: _submitReport,
                child: const Text('Submit Report'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
