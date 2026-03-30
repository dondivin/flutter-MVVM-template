import 'dart:io';

import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/common/theme/adaptive_helpers.dart';
import 'package:fileshare/ui/views/files/file_detail_viewmodel.dart';

class FileDetailView extends StackedView<FileDetailViewModel> {
  final FileItem file;

  const FileDetailView({super.key, required this.file});

  @override
  FileDetailViewModel viewModelBuilder(BuildContext context) =>
      FileDetailViewModel(file: file);

  @override
  Widget builder(
      BuildContext context, FileDetailViewModel viewModel, Widget? child) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: adaptiveBackground(context),
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context, viewModel, theme),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    _buildPreview(context, viewModel, theme),
                    const SizedBox(height: 24),
                    _buildInfoCard(context, viewModel, theme),
                    const SizedBox(height: 24),
                    _buildActions(context, viewModel, theme),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(
      BuildContext context, FileDetailViewModel viewModel, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
      child: Row(
        children: [
          AdaptiveNeuButton(
            onPressed: () => viewModel.navigationService.back(),
            style: const NeumorphicStyle(depth: 3, boxShape: NeumorphicBoxShape.circle()),
            padding: const EdgeInsets.all(10),
            child: Icon(Icons.arrow_back_ios_new_rounded, color: theme.iconTheme.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'File Details',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview(
      BuildContext context, FileDetailViewModel viewModel, ThemeData theme) {
    final file = viewModel.file;

    return AdaptiveNeu(
      padding: const EdgeInsets.all(24),
      style: NeumorphicStyle(
        depth: -3,
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(16)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 200,
        child: Center(child: _previewContent(file, theme)),
      ),
    );
  }

  Widget _previewContent(FileItem file, ThemeData theme) {
    switch (file.category) {
      case FileCategory.image:
        final imgFile = File(file.path);
        if (imgFile.existsSync()) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(imgFile, fit: BoxFit.cover, width: double.infinity),
          );
        }
        return _iconPreview(Icons.image_rounded, Colors.blue, theme);
      case FileCategory.video:
        if (file.thumbnailPath != null &&
            File(file.thumbnailPath!).existsSync()) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Image.file(File(file.thumbnailPath!),
                    fit: BoxFit.cover, width: double.infinity),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.black45,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.play_arrow_rounded,
                      color: Colors.white, size: 32),
                ),
              ],
            ),
          );
        }
        return _iconPreview(Icons.videocam_rounded, Colors.deepOrange, theme);
      case FileCategory.audio:
        return _iconPreview(Icons.music_note_rounded, Colors.purple, theme);
      case FileCategory.document:
        return _iconPreview(
            Icons.description_rounded, Colors.teal, theme);
      case FileCategory.archive:
        return _iconPreview(Icons.archive_rounded, Colors.brown, theme);
      case FileCategory.other:
        return _iconPreview(Icons.insert_drive_file_rounded, Colors.grey, theme);
    }
  }

  Widget _iconPreview(IconData icon, Color color, ThemeData theme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 52, color: color),
        ),
        const SizedBox(height: 12),
        Text(
          file.name,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildInfoCard(
      BuildContext context, FileDetailViewModel viewModel, ThemeData theme) {
    final items = <_InfoRow>[
      _InfoRow(Icons.text_fields_rounded, 'Name', viewModel.file.name),
      _InfoRow(Icons.folder_open_rounded, 'Path', viewModel.file.path),
      _InfoRow(Icons.data_usage_rounded, 'Size', viewModel.formattedSize),
      _InfoRow(Icons.extension_rounded, 'Type',
          '.${viewModel.file.extension}  (${viewModel.file.category.label})'),
      _InfoRow(Icons.calendar_today_rounded, 'Modified',
          viewModel.formattedDate),
      _InfoRow(Icons.lock_outline_rounded, 'Permissions',
          viewModel.filePermissions),
    ];

    if (viewModel.file.formattedDuration != null) {
      items.insert(
        4,
        _InfoRow(Icons.timer_outlined, 'Duration',
            viewModel.file.formattedDuration!),
      );
    }

    return AdaptiveNeu(
      padding: const EdgeInsets.all(16),
      style: NeumorphicStyle(
        depth: 2,
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'File Information',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...items.map((row) => _infoRowWidget(row, theme)),
        ],
      ),
    );
  }

  Widget _infoRowWidget(_InfoRow row, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(row.icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          SizedBox(
            width: 80,
            child: Text(
              row.label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              row.value,
              style: theme.textTheme.bodyMedium,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(
      BuildContext context, FileDetailViewModel viewModel, ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: _actionButton(
            icon: Icons.open_in_new_rounded,
            label: 'Open',
            color: theme.colorScheme.primary,
            onTap: viewModel.openFile,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _actionButton(
            icon: Icons.share_rounded,
            label: 'Share',
            color: Colors.teal,
            onTap: viewModel.shareFile,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _actionButton(
            icon: Icons.delete_outline_rounded,
            label: 'Delete',
            color: Colors.redAccent,
            onTap: viewModel.deleteFile,
          ),
        ),
      ],
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return AdaptiveNeuButton(
      onPressed: onTap,
      style: NeumorphicStyle(
        depth: 4,
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(14)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow(this.icon, this.label, this.value);
}
