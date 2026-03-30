import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/base_viewmodel.dart';
import 'package:fileshare/ui/common/model/transfer_task_model.dart';
import 'package:fileshare/ui/services/transfer_service.dart';

class TransferHistoryViewModel extends AppBaseViewModel {
  final _transferService = locator<TransferService>();

  List<TransferTask> get history => _transferService.transferHistory;

  bool get isEmpty => history.isEmpty;

  @override
  List<ListenableServiceMixin> get listenableServices =>
      [connectivityService, _transferService];

  Map<String, List<TransferTask>> get groupedHistory {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final weekAgo = today.subtract(const Duration(days: 7));

    final groups = <String, List<TransferTask>>{};

    for (final task in history) {
      final date = task.startedAt;
      final dayStart = DateTime(date.year, date.month, date.day);

      String label;
      if (dayStart.isAtSameMomentAs(today) || dayStart.isAfter(today)) {
        label = 'Today';
      } else if (dayStart.isAtSameMomentAs(yesterday) ||
          dayStart.isAfter(yesterday)) {
        label = 'Yesterday';
      } else if (dayStart.isAfter(weekAgo)) {
        label = 'This Week';
      } else {
        label = 'Older';
      }

      groups.putIfAbsent(label, () => []).add(task);
    }

    return groups;
  }

  void clearHistory() {
    _transferService.clearHistory();
    notifyListeners();
  }
}
