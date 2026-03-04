import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/upload_notifier.dart';

class UploadScreen extends ConsumerWidget {
  const UploadScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(uploadNotifierProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: const Text('Product Importer'),
        centerTitle: false,
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/products'),
            icon: const Icon(Icons.table_chart_outlined),
            label: const Text('Browse'),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: switch (state) {
            _Idle() => _IdleView(
                onPickFile: (file) => ref.read(uploadNotifierProvider.notifier).upload(file),
              ),
            _Uploading(:final uploadProgress) => _ProgressView(
                title: 'Uploading file…',
                subtitle: 'Transferring to server',
                progress: uploadProgress / 100,
                progressLabel: '$uploadProgress%',
              ),
            _Processing(:final job) => _ProgressView(
                title: 'Processing CSV…',
                subtitle: job.totalRows != null
                    ? '${_fmt(job.processedRows)} / ${_fmt(job.totalRows!)} rows'
                    : 'Starting…',
                progress: job.progress / 100,
                progressLabel: '${job.progress}%',
              ),
            _Done(:final job) => _DoneView(
                totalRows: job.totalRows ?? 0,
                onReset: () => ref.read(uploadNotifierProvider.notifier).reset(),
                onBrowse: () => context.push('/products'),
              ),
            _Error(:final message) => _ErrorView(
                message: message,
                onRetry: () => ref.read(uploadNotifierProvider.notifier).reset(),
              ),
          },
        ),
      ),
    );
  }

  String _fmt(int n) => n.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
      );
}

class _IdleView extends StatelessWidget {
  final void Function(File) onPickFile;

  const _IdleView({required this.onPickFile});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Import Products', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text(
          'Upload a semicolon-delimited CSV with name, price, and expiration columns.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 32),
        GestureDetector(
          onTap: () async {
            final result = await FilePicker.platform.pickFiles(
              type: FileType.custom,
              allowedExtensions: ['csv'],
            );
            if (result != null && result.files.single.path != null) {
              onPickFile(File(result.files.single.path!));
            }
          },
          child: Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              border: Border.all(color: colorScheme.primary.withValues(alpha: 0.4), width: 2, style: BorderStyle.solid),
              borderRadius: BorderRadius.circular(20),
              color: colorScheme.primary.withValues(alpha: 0.04),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cloud_upload_outlined, size: 48, color: colorScheme.primary),
                const SizedBox(height: 12),
                Text('Tap to select a CSV file', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('Only .csv files are accepted', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ProgressView extends StatelessWidget {
  final String title;
  final String subtitle;
  final double progress;
  final String progressLabel;

  const _ProgressView({
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.progressLabel,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 32),
        Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(subtitle, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
        const SizedBox(height: 24),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(value: progress.clamp(0.0, 1.0), minHeight: 8),
        ),
        const SizedBox(height: 8),
        Text(progressLabel, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: colorScheme.primary)),
      ],
    );
  }
}

class _DoneView extends StatelessWidget {
  final int totalRows;
  final VoidCallback onReset;
  final VoidCallback onBrowse;

  const _DoneView({required this.totalRows, required this.onReset, required this.onBrowse});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.check_circle_rounded, size: 72, color: Colors.green.shade500),
        const SizedBox(height: 20),
        Text('Import Complete!', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(
          '${totalRows.toString()} products imported successfully',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 32),
        FilledButton.icon(
          onPressed: onBrowse,
          icon: const Icon(Icons.table_chart_outlined),
          label: const Text('Browse Products'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onReset,
          icon: const Icon(Icons.upload_file),
          label: const Text('Upload Another File'),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.error_outline_rounded, size: 72, color: Theme.of(context).colorScheme.error),
        const SizedBox(height: 20),
        Text('Upload Failed', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: 32),
        FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Try Again'),
        ),
      ],
    );
  }
}
