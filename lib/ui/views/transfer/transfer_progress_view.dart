import 'dart:math' as math;

import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/common/components/tween_animation_wrapper.dart';
import 'package:fileshare/ui/common/theme/adaptive_helpers.dart';
import 'package:fileshare/ui/views/transfer/transfer_progress_viewmodel.dart';

class TransferProgressView extends StackedView<TransferProgressViewModel> {
  const TransferProgressView({super.key});

  @override
  Widget builder(BuildContext context, TransferProgressViewModel viewModel,
      Widget? child) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: adaptiveBackground(context),
      appBar: AppBar(
        backgroundColor: adaptiveBackground(context),
        elevation: 0,
        leading: viewModel.isFinished
            ? IconButton(
                icon:
                    Icon(Icons.arrow_back_ios_new_rounded, color: theme.iconTheme.color),
                onPressed: viewModel.done,
              )
            : const SizedBox.shrink(),
        title: Text(
          viewModel.isFinished ? 'Transfer Complete' : 'Transferring...',
          style: theme.textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: viewModel.activeTransfer == null
            ? _buildNoTransfer(theme)
            : viewModel.isFinished
                ? _buildCompletionState(context, viewModel, theme)
                : _buildProgressState(context, viewModel, theme),
      ),
    );
  }

  Widget _buildNoTransfer(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.swap_horiz_rounded,
              size: 64, color: theme.hintColor.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          Text('No active transfer',
              style: theme.textTheme.bodyLarge
                  ?.copyWith(color: theme.hintColor)),
        ],
      ),
    );
  }

  Widget _buildProgressState(BuildContext context,
      TransferProgressViewModel viewModel, ThemeData theme) {
    final task = viewModel.activeTransfer!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 20),
          TweenAnimatedWrapper(
            delay: const Duration(milliseconds: 100),
            child: _CircularProgress(
              progress: viewModel.progress,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 24),
          TweenAnimatedWrapper(
            delay: const Duration(milliseconds: 200),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _StatChip(
                    label: 'Speed', value: viewModel.speed, theme: theme),
                const SizedBox(width: 24),
                _StatChip(label: 'ETA', value: viewModel.eta, theme: theme),
              ],
            ),
          ),
          const SizedBox(height: 20),
          TweenAnimatedWrapper(
            delay: const Duration(milliseconds: 250),
            child: Column(
              children: [
                Text(
                  viewModel.currentFileName,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  viewModel.fileProgress,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.hintColor),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TweenAnimatedWrapper(
            delay: const Duration(milliseconds: 300),
            child: Text(
              '${task.formattedBytesTransferred} / ${task.formattedTotalBytes}',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.hintColor, fontSize: 12),
            ),
          ),
          const SizedBox(height: 20),
          if (task.files.isNotEmpty)
            TweenAnimatedWrapper(
              delay: const Duration(milliseconds: 350),
              child: _buildFileList(viewModel, theme),
            ),
          const SizedBox(height: 32),
          TweenAnimatedWrapper(
            delay: const Duration(milliseconds: 400),
            child: AdaptiveNeuButton(
              onPressed: viewModel.cancelTransfer,
              style: NeumorphicStyle(
                depth: 3,
                boxShape:
                    NeumorphicBoxShape.roundRect(BorderRadius.circular(14)),
              ),
              padding:
                  const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.close_rounded,
                      color: Colors.red.shade400, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Cancel',
                    style: TextStyle(
                        color: Colors.red.shade400,
                        fontWeight: FontWeight.w600,
                        fontSize: 15),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionState(BuildContext context,
      TransferProgressViewModel viewModel, ThemeData theme) {
    final isSuccess = viewModel.isCompleted;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimatedWrapper(
              delay: const Duration(milliseconds: 100),
              child: _CompletionIcon(isSuccess: isSuccess),
            ),
            const SizedBox(height: 28),
            TweenAnimatedWrapper(
              delay: const Duration(milliseconds: 200),
              child: Text(
                isSuccess
                    ? 'Transfer Complete!'
                    : viewModel.isCancelled
                        ? 'Transfer Cancelled'
                        : 'Transfer Failed',
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            if (viewModel.errorMessage != null) ...[
              const SizedBox(height: 8),
              TweenAnimatedWrapper(
                delay: const Duration(milliseconds: 250),
                child: Text(
                  viewModel.errorMessage!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: Colors.red.shade400),
                ),
              ),
            ],
            if (isSuccess && viewModel.activeTransfer != null) ...[
              const SizedBox(height: 8),
              TweenAnimatedWrapper(
                delay: const Duration(milliseconds: 250),
                child: Text(
                  '${viewModel.activeTransfer!.files.length} files · ${viewModel.activeTransfer!.formattedTotalBytes}',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.hintColor),
                ),
              ),
            ],
            const SizedBox(height: 36),
            TweenAnimatedWrapper(
              delay: const Duration(milliseconds: 350),
              child: AdaptiveNeuButton(
                onPressed: viewModel.done,
                style: NeumorphicStyle(
                  depth: 4,
                  intensity: 0.65,
                  color: theme.colorScheme.primary,
                  boxShape: NeumorphicBoxShape.roundRect(
                      BorderRadius.circular(14)),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
                child: const Text(
                  'Done',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileList(
      TransferProgressViewModel viewModel, ThemeData theme) {
    final task = viewModel.activeTransfer!;
    return AdaptiveNeu(
      style: NeumorphicStyle(
        depth: -2,
        intensity: 0.5,
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(14)),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < task.files.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Icon(
                    i < task.currentFileIndex
                        ? Icons.check_circle_rounded
                        : i == task.currentFileIndex
                            ? Icons.sync_rounded
                            : Icons.radio_button_unchecked_rounded,
                    size: 18,
                    color: i < task.currentFileIndex
                        ? const Color(0xFF4CAF50)
                        : i == task.currentFileIndex
                            ? theme.colorScheme.primary
                            : theme.hintColor.withValues(alpha: 0.4),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      task.files[i].name,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: i <= task.currentFileIndex
                            ? null
                            : theme.hintColor,
                        fontWeight: i == task.currentFileIndex
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    task.files[i].formattedSize,
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: theme.hintColor),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  TransferProgressViewModel viewModelBuilder(BuildContext context) =>
      TransferProgressViewModel();
}

// ─── Circular Progress ───────────────────────────────────────────────────────

class _CircularProgress extends StatelessWidget {
  final double progress;
  final Color color;

  const _CircularProgress({required this.progress, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      height: 180,
      child: CustomPaint(
        painter: _CircularProgressPainter(
          progress: progress,
          color: color,
          backgroundColor: color.withValues(alpha: 0.1),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${(progress * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color backgroundColor;

  _CircularProgressPainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 8;
    const strokeWidth = 10.0;

    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, bgPaint);

    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CircularProgressPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// ─── Stat Chip ───────────────────────────────────────────────────────────────

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final ThemeData theme;

  const _StatChip(
      {required this.label, required this.value, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(label,
            style:
                theme.textTheme.bodySmall?.copyWith(color: theme.hintColor)),
      ],
    );
  }
}

// ─── Completion Icon ─────────────────────────────────────────────────────────

class _CompletionIcon extends StatefulWidget {
  final bool isSuccess;
  const _CompletionIcon({required this.isSuccess});

  @override
  State<_CompletionIcon> createState() => _CompletionIconState();
}

class _CompletionIconState extends State<_CompletionIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: widget.isSuccess
              ? const Color(0xFF4CAF50).withValues(alpha: 0.12)
              : Colors.red.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(
          widget.isSuccess ? Icons.check_rounded : Icons.close_rounded,
          size: 52,
          color: widget.isSuccess ? const Color(0xFF4CAF50) : Colors.red,
        ),
      ),
    );
  }
}
