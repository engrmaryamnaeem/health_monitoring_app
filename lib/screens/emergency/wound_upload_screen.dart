import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/wound_provider.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/custom_button.dart';
import 'wound_result_screen.dart';

/// Flow (matches SRS UC-06 / UC-07 exactly):
/// Upload/Capture -> Preview -> Confirm -> Upload to Storage ->
/// Send for AI assessment -> navigate to result screen.
class WoundUploadScreen extends StatefulWidget {
  const WoundUploadScreen({super.key});

  @override
  State<WoundUploadScreen> createState() => _WoundUploadScreenState();
}

class _WoundUploadScreenState extends State<WoundUploadScreen> {
  final _picker = ImagePicker();
  File? _imageFile;

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 85);
    if (picked == null) return;
    setState(() => _imageFile = File(picked.path));
  }

  Future<void> _confirmAndSubmit() async {
    if (_imageFile == null) return;

    final auth = context.read<AuthProvider>();
    final wound = context.read<WoundProvider>();
    final userId = auth.currentUser?.userId;
    if (userId == null) return;

    final result = await wound.submitWoundImage(
      imageFile: _imageFile!,
      userId: userId,
    );

    if (!mounted) return;

    if (result != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => WoundResultScreen(assessment: result)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(wound.errorMessage ?? 'Assessment failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final wound = context.watch<WoundProvider>();
    final busy = wound.isUploading || wound.isAnalyzing;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Wound Image'),
        backgroundColor: AppColors.emergency,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_imageFile == null) ...[
                const Icon(Icons.add_a_photo_outlined,
                    size: 64, color: AppColors.emergency),
                const SizedBox(height: 16),
                const Text(
                  'Capture or select a wound photo',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'For best results, use good lighting and get close enough '
                  'that the wound fills most of the frame.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),
                CustomButton(
                  label: 'Open Camera',
                  icon: Icons.camera_alt_outlined,
                  color: AppColors.emergency,
                  onPressed: () => _pickImage(ImageSource.camera),
                ),
                const SizedBox(height: 12),
                CustomButton(
                  label: 'Choose from Gallery',
                  icon: Icons.photo_library_outlined,
                  outlined: true,
                  onPressed: () => _pickImage(ImageSource.gallery),
                ),
              ] else ...[
                const Text('Preview',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(_imageFile!, height: 260, width: double.infinity, fit: BoxFit.cover),
                ),
                const SizedBox(height: 20),
                if (busy) ...[
                  LoadingIndicator(
                    message: wound.isUploading
                        ? 'Uploading image…'
                        : 'AI is analyzing the image…',
                  ),
                ] else ...[
                  if (wound.errorMessage != null) ...[
                    ErrorBanner(message: wound.errorMessage!),
                    const SizedBox(height: 16),
                  ],
                  CustomButton(
                    label: 'Confirm & Assess',
                    icon: Icons.check_circle_outline,
                    color: AppColors.emergency,
                    onPressed: _confirmAndSubmit,
                  ),
                  const SizedBox(height: 10),
                  CustomButton(
                    label: 'Retake',
                    outlined: true,
                    onPressed: () => setState(() => _imageFile = null),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
