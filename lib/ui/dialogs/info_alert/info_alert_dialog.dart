import 'package:flutter/material.dart';
import 'package:template_project/ui/common/app_colors.dart';
import 'package:template_project/ui/common/components/app_gradient.dart';
import 'package:template_project/ui/common/ui_helpers.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

import 'info_alert_dialog_model.dart';

class InfoAlertDialog extends StackedView<InfoAlertDialogModel> {
  final DialogRequest request;
  final Function(DialogResponse) completer;

  const InfoAlertDialog({
    Key? key,
    required this.request,
    required this.completer,
  }) : super(key: key);

  @override
  Widget builder(
    BuildContext context,
    InfoAlertDialogModel viewModel,
    Widget? child,
  ) {
    final Widget? extraContent = request.data is Map<String, dynamic>
        ? request.data['content'] as Widget?
        : null;

    final String? type =
        (request.data as Map<String, dynamic>?)?['type'] as String?;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (request.title != null)
                          Text(
                            request.title!,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        if (request.description != null) ...[
                          verticalSpaceTiny,
                          Text(
                            request.description!,
                            style: const TextStyle(
                              fontSize: 14,
                              color: kcMediumGrey,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    width: 60,
                    height: 60,
                    decoration: AppGradients.primaryGradientBox(context)
                        .copyWith(shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: type == 'success'
                        ? const Icon(Icons.verified,
                            size: 36, color: Colors.white)
                        : const Icon(Icons.info_outline,
                            size: 36, color: Colors.white),
                  ),
                ],
              ),
              if (extraContent != null) ...[
                verticalSpaceMedium,
                extraContent,
              ],
              verticalSpaceMedium,
              InkWell(
                onTap: () => completer(DialogResponse(confirmed: true)),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  height: 50,
                  width: double.infinity,
                  alignment: Alignment.center,
                  decoration: AppGradients.primaryGradientBox(context)
                      .copyWith(borderRadius: BorderRadius.circular(10)),
                  child: const Text(
                    'OK',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  InfoAlertDialogModel viewModelBuilder(BuildContext context) =>
      InfoAlertDialogModel();
}
