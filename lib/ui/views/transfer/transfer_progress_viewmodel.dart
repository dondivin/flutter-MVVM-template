import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/base_viewmodel.dart';
import 'package:fileshare/ui/common/model/transfer_task_model.dart';
import 'package:fileshare/ui/services/transfer_service.dart';

class TransferProgressViewModel extends AppBaseViewModel {
  final _transferService = locator<TransferService>();

  TransferTask? get activeTransfer => _transferService.activeTransfer;

  double get progress => activeTransfer?.progress ?? 0;
  String get speed => activeTransfer?.formattedSpeed ?? '--';
  String get eta => activeTransfer?.formattedEta ?? '--';

  String get currentFileName {
    final task = activeTransfer;
    if (task == null || task.files.isEmpty) return '';
    final idx = task.currentFileIndex.clamp(0, task.files.length - 1);
    return task.files[idx].name;
  }

  String get fileProgress {
    final task = activeTransfer;
    if (task == null || task.files.isEmpty) return '';
    final current = (task.currentFileIndex + 1).clamp(1, task.files.length);
    return 'File $current of ${task.files.length}';
  }

  bool get isCompleted =>
      activeTransfer?.status == TransferStatus.completed;

  bool get isFailed =>
      activeTransfer?.status == TransferStatus.failed;

  bool get isCancelled =>
      activeTransfer?.status == TransferStatus.cancelled;

  bool get isFinished => isCompleted || isFailed || isCancelled;

  String? get errorMessage => activeTransfer?.errorMessage;

  @override
  List<ListenableServiceMixin> get listenableServices =>
      [connectivityService, _transferService];

  Future<void> cancelTransfer() async {
    await _transferService.cancelTransfer();
  }

  void done() {
    navigationService.back();
  }
}
