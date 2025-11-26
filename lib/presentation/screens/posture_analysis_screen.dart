import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../state/blocs/posture_bloc/posture_bloc.dart';

class PostureAnalysisScreen extends StatelessWidget {
  PostureAnalysisScreen({super.key});

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickAndAnalyze(BuildContext context) async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    if (!context.mounted) return;

    context.read<PostureBloc>().add(AnalyzePostureEvent(bytes));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Posture Analysis'),
        centerTitle: true,
      ),
      body: BlocConsumer<PostureBloc, PostureState>(
        listener: (context, state) {
          if (state is PostureError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${state.message}'),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 3),
              ),
            );
          } else if (state is PostureLoaded) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Analysis completed successfully!'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 2),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is PostureLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Analyzing posture...'),
                ],
              ),
            );
          }

          if (state is PostureLoaded) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Result Card
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          Icon(
                            _getPostureIcon(state.posture.classification),
                            size: 64,
                            color: _getPostureColor(state.posture.classification),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _getPostureTitle(state.posture.classification),
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Confidence: ${(state.posture.confidence * 100).toStringAsFixed(1)}%',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: Colors.grey[600],
                                ),
                          ),
                          const SizedBox(height: 16),
                          LinearProgressIndicator(
                            value: state.posture.confidence,
                            backgroundColor: Colors.grey[300],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _getPostureColor(state.posture.classification),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Keypoints Info
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Detected Keypoints',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${state.posture.keypoints.length} keypoints detected',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Action Buttons
                  ElevatedButton.icon(
                    onPressed: () => _pickAndAnalyze(context),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Analyze Again'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Back to Home'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          // Initial/Ready State
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.camera_alt,
                  size: 80,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 24),
                Text(
                  'Ready to Analyze',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap the button below to start posture analysis',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: () => _pickAndAnalyze(context),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Start Analysis'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  IconData _getPostureIcon(String classification) {
    switch (classification.toLowerCase()) {
      case 'good':
        return Icons.check_circle;
      case 'forward_head':
        return Icons.arrow_forward;
      case 'rounded_shoulders':
        return Icons.arrow_downward;
      case 'slouching':
        return Icons.arrow_downward;
      default:
        return Icons.help_outline;
    }
  }

  Color _getPostureColor(String classification) {
    switch (classification.toLowerCase()) {
      case 'good':
        return Colors.green;
      case 'forward_head':
      case 'rounded_shoulders':
      case 'slouching':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _getPostureTitle(String classification) {
    switch (classification.toLowerCase()) {
      case 'good':
        return 'Good Posture';
      case 'forward_head':
        return 'Forward Head Posture';
      case 'rounded_shoulders':
        return 'Rounded Shoulders';
      case 'slouching':
        return 'Slouching Detected';
      default:
        return 'Unknown Posture';
    }
  }
}
