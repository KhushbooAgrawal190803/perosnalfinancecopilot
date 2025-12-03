import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_copilot/presentation/theme/app_theme.dart';
import 'package:finance_copilot/application/providers/upload_provider.dart';
import 'package:finance_copilot/application/providers/transaction_provider.dart';

class UploadDialog extends ConsumerWidget {
  const UploadDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uploadState = ref.watch(uploadProvider);
    final uploadNotifier = ref.read(uploadProvider.notifier);

    return AlertDialog(
      backgroundColor: AppTheme.cardColor,
      title: const Text(
        'Upload Document',
        style: TextStyle(color: AppTheme.textPrimary),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (uploadState.isUploading)
            Column(
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  'Uploading... ${(uploadState.progress * 100).toInt()}%',
                  style: const TextStyle(color: AppTheme.textSecondary),
                ),
              ],
            )
          else
            Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.picture_as_pdf, color: AppTheme.accent),
                  title: const Text('Upload PDF Statement'),
                  onTap: () async {
                    final text = await uploadNotifier.uploadPdf();
                    if (text != null && context.mounted) {
                      // Import transactions from extracted text
                      await ref.read(transactionProvider.notifier).importTransactions(text);
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Transactions imported successfully!'),
                            backgroundColor: AppTheme.success,
                          ),
                        );
                      }
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.image, color: AppTheme.accent),
                  title: const Text('Upload Receipt Image'),
                  onTap: () async {
                    final text = await uploadNotifier.uploadImage();
                    if (text != null && context.mounted) {
                      // Import transactions from extracted text
                      await ref.read(transactionProvider.notifier).importTransactions(text);
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Transactions imported successfully!'),
                            backgroundColor: AppTheme.success,
                          ),
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          if (uploadState.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                uploadState.error!,
                style: const TextStyle(color: AppTheme.error),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            uploadNotifier.reset();
            Navigator.pop(context);
          },
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}

