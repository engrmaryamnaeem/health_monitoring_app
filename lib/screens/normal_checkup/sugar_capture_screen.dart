import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/health_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/common_widgets.dart';
import '../../core/utils/health_status.dart';

/// Blood sugar capture screen — mirrors BpCaptureScreen's flow:
/// pick image -> OCR -> review/edit -> confirm -> save. Manual fallback
/// always available. (SRS UC-04 / FR-5 / FR-6)
class SugarCaptureScreen extends StatefulWidget {
  const SugarCaptureScreen({super.key});

  @override
  State<SugarCaptureScreen> createState() => _SugarCaptureScreenState();
}

enum _Stage { chooseSource, scanning, review, manual }

class _SugarCaptureScreenState extends State<SugarCaptureScreen> {
  final _picker = ImagePicker();
  _Stage _stage = _Stage.chooseSource;

  File? _imageFile;
  bool _ocrSucceeded = false;
  String? _ocrError;

  final _valueController = TextEditingController();

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 85);
    if (picked == null) return;

    setState(() {
      _imageFile = File(picked.path);
      _stage = _Stage.scanning;
      _ocrError = null;
    });

    final result =
        await context.read<HealthProvider>().scanBloodSugarImage(_imageFile!);

    if (!mounted) return;

    if (result.success) {
      _valueController.text = result.value.toString();
      setState(() {
        _ocrSucceeded = true;
        _stage = _Stage.review;
      });
    } else {
      setState(() {
        _ocrSucceeded = false;
        _ocrError = 'Unable to detect the reading. Please capture a clearer '
            'image, or enter the reading manually.';
        _stage = _Stage.chooseSource;
      });
    }
  }

  void _goManual() {
    _valueController.clear();
    setState(() {
      _ocrSucceeded = false;
      _imageFile = null;
      _stage = _Stage.manual;
    });
  }

  Future<void> _confirmAndSave() async {
    final value = int.tryParse(_valueController.text.trim());
    if (value == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid glucose value')),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final health = context.read<HealthProvider>();
    final userId = auth.currentUser?.userId;
    if (userId == null) return;

    final abnormal = health.isAbnormal(sugar: value);

    final success = await health.saveBloodSugar(
      userId: userId,
      value: value,
      wasOcr: _ocrSucceeded,
    );

    if (!mounted) return;

    if (success) {
      final status = sugarStatus(value);
      await showHealthStatusDialog(context, status);
      if (!mounted) return;
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Blood sugar reading saved')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(health.errorMessage ?? 'Could not save reading')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final health = context.watch<HealthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Blood Sugar')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(child: _buildStage(health)),
      ),
    );
  }

  Widget _buildStage(HealthProvider health) {
    switch (_stage) {
      case _Stage.chooseSource:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_ocrError != null) ...[
              ErrorBanner(message: _ocrError!),
              const SizedBox(height: 16),
            ],
            const Icon(Icons.water_drop_outlined,
                size: 64, color: AppColors.primary),
            const SizedBox(height: 16),
            const Text(
              'Capture your glucometer display',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Make sure the display is well lit and the number is clearly visible.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            CustomButton(
              label: 'Open Camera',
              icon: Icons.camera_alt_outlined,
              onPressed: () => _pickImage(ImageSource.camera),
            ),
            const SizedBox(height: 12),
            CustomButton(
              label: 'Choose from Gallery',
              icon: Icons.photo_library_outlined,
              outlined: true,
              onPressed: () => _pickImage(ImageSource.gallery),
            ),
            const SizedBox(height: 12),
            CustomButton(
              label: 'Enter Manually Instead',
              icon: Icons.edit_outlined,
              outlined: true,
              onPressed: _goManual,
            ),
          ],
        );

      case _Stage.scanning:
        return SizedBox(
          height: 300,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_imageFile != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(_imageFile!, height: 160),
                ),
              const SizedBox(height: 20),
              const LoadingIndicator(message: 'Reading the display…'),
            ],
          ),
        );

      case _Stage.review:
      case _Stage.manual:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_imageFile != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(_imageFile!,
                    height: 150, width: double.infinity, fit: BoxFit.cover),
              ),
              const SizedBox(height: 16),
            ],
            if (_ocrSucceeded) ...[
              const DisclaimerBanner(text: AppConstants.ocrDisclaimer),
              const SizedBox(height: 16),
            ],
            Text(
              _ocrSucceeded
                  ? 'Review Detected Reading'
                  : 'Enter Reading Manually',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _valueController,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Blood Sugar (mg/dL)'),
            ),
            const SizedBox(height: 24),
            if (health.errorMessage != null) ...[
              ErrorBanner(message: health.errorMessage!),
              const SizedBox(height: 16),
            ],
            CustomButton(
              label: 'Confirm & Save',
              icon: Icons.check_circle_outline,
              isLoading: health.isSaving,
              onPressed: _confirmAndSave,
            ),
            const SizedBox(height: 10),
            CustomButton(
              label: 'Retake / Start Over',
              outlined: true,
              onPressed: () => setState(() {
                _imageFile = null;
                _ocrSucceeded = false;
                _stage = _Stage.chooseSource;
              }),
            ),
          ],
        );
    }
  }
}
