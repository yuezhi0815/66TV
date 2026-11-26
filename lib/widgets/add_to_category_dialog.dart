import 'package:flauncher/providers/apps_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/widgets/localized_category_name.dart';

import '../models/app.dart';
import '../models/category.dart';
import 'package:flauncher/widgets/side_panel_dialog.dart';

class AddToCategoryDialog extends StatelessWidget {
  final App selectedApplication;

  AddToCategoryDialog(this.selectedApplication);

  bool _contains(Category category, String packageName) =>
      category.applications.any((a) => a.packageName == packageName);

  @override
  Widget build(BuildContext context) => Selector<AppsService, List<Category>>(
        selector: (_, appsService) => appsService.categories,
        builder: (context, categories, _) {
          AppLocalizations localizations = AppLocalizations.of(context)!;

          return SidePanelDialog(
            width: 300,
            isRightSide: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  localizations.withEllipsisAddTo,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final alreadyIn = _contains(category, selectedApplication.packageName);
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        margin: EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          onTap: () async {
                            final appsService = context.read<AppsService>();
                            if (alreadyIn) {
                              await appsService.removeFromCategory(selectedApplication, category);
                            } else {
                              await appsService.addToCategory(selectedApplication, category);
                            }
                          },
                          title: Text(localizedCategoryName(category.name, AppLocalizations.of(context)!)),
                          trailing: Icon(
                            alreadyIn ? Icons.check_box : Icons.check_box_outline_blank,
                            color: alreadyIn ? const Color(0xFFF7B500) : Colors.white38,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      );
}
