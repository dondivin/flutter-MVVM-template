import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/common/model/share_link_model.dart';
import 'package:fileshare/ui/common/theme/adaptive_helpers.dart';
import 'package:fileshare/ui/views/cloud_share/cloud_share_viewmodel.dart';
import 'package:flutter/services.dart';

class CloudShareView extends StackedView<CloudShareViewModel> {
  const CloudShareView({super.key});

  @override
  Widget builder(
      BuildContext context, CloudShareViewModel viewModel, Widget? child) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: adaptiveBackground(context),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, theme),
            if (viewModel.isUploading) _buildUploadProgress(context, viewModel, theme),
            Expanded(
              child: viewModel.isBusy
                  ? const Center(child: CircularProgressIndicator())
                  : viewModel.hasLinks
                      ? _buildLinkList(context, viewModel, theme)
                      : _buildEmptyState(context, viewModel, theme),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.cloud_upload_rounded,
              color: theme.colorScheme.primary,
              size: 26,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cloud Share',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Upload files and share download links',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.hintColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadProgress(
      BuildContext context, CloudShareViewModel viewModel, ThemeData theme) {
    final pct = (viewModel.uploadProgress * 100).toStringAsFixed(0);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: AdaptiveNeu(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    value: viewModel.uploadProgress > 0
                        ? viewModel.uploadProgress
                        : null,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Uploading... $pct%',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: viewModel.uploadProgress > 0
                    ? viewModel.uploadProgress
                    : null,
                minHeight: 6,
                backgroundColor:
                    theme.colorScheme.primary.withValues(alpha: 0.15),
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(
      BuildContext context, CloudShareViewModel viewModel, ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.cloud_off_rounded,
                size: 56,
                color: theme.hintColor,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No shared files yet',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Upload a file to generate a shareable download link anyone can use.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.hintColor,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            AdaptiveNeuButton(
              onPressed: viewModel.isUploading ? null : viewModel.pickAndUpload,
              style: NeumorphicStyle(
                depth: 4,
                intensity: 0.6,
                boxShape:
                    NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
                color: theme.colorScheme.primary,
              ),
              padding:
                  const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.upload_file_rounded, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Upload & Share',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLinkList(
      BuildContext context, CloudShareViewModel viewModel, ThemeData theme) {
    return RefreshIndicator(
      onRefresh: viewModel.refresh,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: Row(
              children: [
                Text(
                  '${viewModel.shareLinks.length} shared files',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.hintColor,
                  ),
                ),
                const Spacer(),
                AdaptiveNeuButton(
                  onPressed:
                      viewModel.isUploading ? null : viewModel.pickAndUpload,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded,
                          size: 18, color: theme.colorScheme.primary),
                      const SizedBox(width: 4),
                      Text(
                        'Upload',
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              itemCount: viewModel.shareLinks.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ShareLinkTile(
                    link: viewModel.shareLinks[index],
                    onCopy: () => _copyLink(
                        context, viewModel.shareLinks[index], theme),
                    onDelete: () =>
                        viewModel.deleteLink(viewModel.shareLinks[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _copyLink(BuildContext context, ShareLink link, ThemeData theme) {
    Clipboard.setData(ClipboardData(text: link.downloadUrl));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Link copied to clipboard'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        backgroundColor: theme.colorScheme.primary,
      ),
    );
  }

  @override
  CloudShareViewModel viewModelBuilder(BuildContext context) =>
      CloudShareViewModel();

  @override
  void onViewModelReady(CloudShareViewModel viewModel) =>
      viewModel.initialise();
}

class _ShareLinkTile extends StatelessWidget {
  final ShareLink link;
  final VoidCallback onCopy;
  final VoidCallback onDelete;

  const _ShareLinkTile({
    required this.link,
    required this.onCopy,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isExpired = link.isExpired;

    return AdaptiveNeu(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _fileTypeIcon(theme),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      link.fileName,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${link.formattedSize}  •  ${link.fileType.toUpperCase()}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.hintColor,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isExpired
                      ? Colors.red.withValues(alpha: 0.1)
                      : Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  link.formattedExpiry,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isExpired ? Colors.red : Colors.green.shade700,
                  ),
                ),
              ),
              if (link.downloadCount > 0) ...[
                const SizedBox(width: 8),
                Icon(Icons.download_rounded,
                    size: 14, color: theme.hintColor),
                const SizedBox(width: 2),
                Text(
                  '${link.downloadCount}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.hintColor,
                    fontSize: 11,
                  ),
                ),
              ],
              const Spacer(),
              if (!isExpired)
                _actionButton(
                  icon: Icons.copy_rounded,
                  tooltip: 'Copy link',
                  onTap: onCopy,
                  theme: theme,
                ),
              const SizedBox(width: 4),
              _actionButton(
                icon: Icons.delete_outline_rounded,
                tooltip: 'Delete',
                onTap: onDelete,
                theme: theme,
                color: Colors.red,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _fileTypeIcon(ThemeData theme) {
    IconData icon;
    Color color;
    switch (link.fileType.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'webp':
      case 'gif':
        icon = Icons.image_rounded;
        color = Colors.orange;
        break;
      case 'mp4':
      case 'mov':
      case 'avi':
      case 'mkv':
        icon = Icons.videocam_rounded;
        color = Colors.blue;
        break;
      case 'pdf':
        icon = Icons.picture_as_pdf_rounded;
        color = Colors.red;
        break;
      default:
        icon = Icons.insert_drive_file_rounded;
        color = theme.colorScheme.primary;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    required ThemeData theme,
    Color? color,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 20, color: color ?? theme.hintColor),
        ),
      ),
    );
  }
}
