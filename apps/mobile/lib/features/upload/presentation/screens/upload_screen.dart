import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/gradient_scaffold.dart';
import '../providers/upload_notifier.dart';

class UploadScreen extends ConsumerWidget {
  const UploadScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(uploadProvider);

    return GradientScaffold(
      headerContent: _Header(
        onBrowse: () => context.push('/products'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: switch (state) {
          UploadIdle() => _IdleView(
              onPickFile: (file) => ref.read(uploadProvider.notifier).upload(file),
            ),
          UploadUploading(:final uploadProgress) => _ProgressView(
              title: 'Uploading file…',
              subtitle: 'Transferring to server',
              progress: uploadProgress / 100,
              progressLabel: '$uploadProgress%',
            ),
          UploadProcessing(:final job) => _ProgressView(
              title: 'Processing CSV…',
              subtitle: job.totalRows != null
                  ? '${_fmt(job.processedRows)} / ${_fmt(job.totalRows!)} rows'
                  : 'Starting…',
              progress: job.progress / 100,
              progressLabel: '${job.progress}%',
            ),
          UploadDone(:final job) => _DoneView(
              importedRows: job.processedRows,
              skippedRows: job.skippedRows,
              onReset: () => ref.read(uploadProvider.notifier).reset(),
              onBrowse: () => context.push('/products'),
            ),
          UploadError(:final message) => _ErrorView(
              message: message,
              onRetry: () => ref.read(uploadProvider.notifier).reset(),
            ),
        },
      ),
    );
  }

  static String _fmt(int n) => n.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
      );
}

class _Header extends StatelessWidget {
  final VoidCallback onBrowse;

  const _Header({required this.onBrowse});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset('assets/images/logo.png', width: 24, height: 24),
              ),
              const SizedBox(width: 8),
              const Text(
                'Product Importer',
                style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: onBrowse,
                icon: const Icon(Icons.table_chart_outlined, size: 16),
                label: const Text('Browse'),
                style: TextButton.styleFrom(foregroundColor: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Import Products',
            style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: -0.5),
          ),
          const SizedBox(height: 4),
          const Text(
            'Upload a CSV to get started',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }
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
        const SizedBox(height: 8),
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
              gradient: LinearGradient(
                colors: [
                  colorScheme.primary.withValues(alpha: 0.06),
                  colorScheme.secondary.withValues(alpha: 0.06),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: colorScheme.primary.withValues(alpha: 0.25),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        colorScheme.primary.withValues(alpha: 0.15),
                        colorScheme.secondary.withValues(alpha: 0.15),
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.cloud_upload_outlined, size: 32, color: colorScheme.primary),
                ),
                const SizedBox(height: 16),
                Text(
                  'Tap to select a CSV file',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  'Semicolon-delimited • name, price, expiration',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        _InfoCard(
          icon: Icons.bolt_outlined,
          title: 'Handles 200k+ rows',
          subtitle: 'Stream-processed in the background via a job queue',
          color: colorScheme.primary,
        ),
        const SizedBox(height: 10),
        _InfoCard(
          icon: Icons.currency_exchange_outlined,
          title: '7 live exchange rates',
          subtitle: 'EUR, GBP, JPY, CAD, AUD, CHF, BRL fetched at upload time',
          color: colorScheme.secondary,
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _InfoCard({required this.icon, required this.title, required this.subtitle, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: color)),
                const SizedBox(height: 2),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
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

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 72,
            height: 72,
            child: CircularProgressIndicator(
              strokeWidth: 6,
              backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
            ),
          ),
          const SizedBox(height: 32),
          Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(subtitle, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant)),
          const SizedBox(height: 28),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            progressLabel,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _DoneView extends StatelessWidget {
  final int importedRows;
  final int skippedRows;
  final VoidCallback onReset;
  final VoidCallback onBrowse;

  const _DoneView({required this.importedRows, required this.skippedRows, required this.onReset, required this.onBrowse});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.green.shade200, width: 2),
            ),
            child: Icon(Icons.check_rounded, size: 48, color: Colors.green.shade600),
          ),
          const SizedBox(height: 24),
          Text('Import Complete!', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            '${_fmtNum(importedRows)} products imported',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          if (skippedRows > 0) ...[
            const SizedBox(height: 4),
            Text(
              '⚠ ${_fmtNum(skippedRows)} rows skipped (missing or invalid fields)',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.amber.shade700),
            ),
          ],
          const SizedBox(height: 36),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onBrowse,
              icon: const Icon(Icons.table_chart_outlined),
              label: const Text('Browse Products'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onReset,
              icon: const Icon(Icons.upload_file),
              label: const Text('Upload Another File'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _fmtNum(int n) => n.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
      );
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: colorScheme.errorContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.error_outline_rounded, size: 48, color: colorScheme.error),
          ),
          const SizedBox(height: 24),
          Text('Upload Failed', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 36),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ),
        ],
      ),
    );
  }
}
