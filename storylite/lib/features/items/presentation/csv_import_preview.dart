import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/database/database.dart';
import '../../../core/services/session_provider.dart';
import '../../../core/services/vault_service.dart';
import '../../../l10n/app_localizations.dart';
import '../application/csv_import_parser.dart';
import '../application/csv_import_service.dart';

/// Dry-run preview shown before an imported CSV is committed. Classifies each
/// row as create/update, lists any validation errors by row number, and only
/// applies the import when the owner confirms.
class CsvImportPreviewScreen extends StatefulWidget {
  final CsvParseResult parseResult;

  const CsvImportPreviewScreen({super.key, required this.parseResult});

  @override
  State<CsvImportPreviewScreen> createState() =>
      _CsvImportPreviewScreenState();
}

class _CsvImportPreviewScreenState extends State<CsvImportPreviewScreen> {
  List<CsvImportPlanRow>? _plan;
  bool _committing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPlan();
  }

  Future<void> _loadPlan() async {
    final db = context.read<AppDatabase>();
    final plan = await CsvImportService(db)
        .buildPlan(widget.parseResult.items);
    if (mounted) setState(() => _plan = plan);
  }

  Future<void> _confirm() async {
    final plan = _plan;
    if (plan == null || plan.isEmpty || _committing) return;

    setState(() {
      _committing = true;
      _error = null;
    });

    try {
      final db = context.read<AppDatabase>();
      final createdBy = context.read<SessionProvider>().userId ?? '';
      final summary = await CsvImportService(
        db,
        vaultService: VaultService(db),
      ).commit(plan, createdBy: createdBy);
      if (!mounted) return;
      Navigator.of(context).pop(summary);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _committing = false;
        _error = '${AppLocalizations.of(context).importFailed}\n$e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final plan = _plan;
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        if (_error != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _error!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),
          ),
        Expanded(
          child: plan == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  children: [
                    _SummaryHeader(plan: plan, errors: widget.parseResult.errors),
                    if (widget.parseResult.errors.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          l10n.rowsSkipped(
                              widget.parseResult.errors.length),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    for (final error in widget.parseResult.errors)
                      ListTile(
                        dense: true,
                        leading: const Icon(Icons.error_outline,
                            color: Colors.red),
                        title: Text(l10n.rowError(
                            error.rowNumber,
                            csvImportReasonLabel(l10n, error.reason))),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        l10n.itemsToImport(plan.length),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    for (final entry in plan)
                      ListTile(
                        dense: true,
                        leading: Icon(
                          entry.action == CsvImportAction.create
                              ? Icons.add_circle_outline
                              : Icons.sync,
                          color: entry.action == CsvImportAction.create
                              ? Colors.green
                              : Colors.orange,
                        ),
                        title: Text(entry.row.name),
                        subtitle: Text(
                          'Row ${entry.row.rowNumber} · '
                          '${entry.action == CsvImportAction.create ? l10n.newItemLabel : l10n.updateExisting}'
                          '${entry.row.category != null ? ' · ${entry.row.category}' : ''}',
                        ),
                      ),
                  ],
                ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed:
                        _committing ? null : () => Navigator.of(context).pop(),
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: plan == null || plan.isEmpty || _committing
                        ? null
                        : _confirm,
                    icon: _committing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.upload),
                    label: Text(
                      _committing ? l10n.importing : l10n.importCount(plan?.length ?? 0),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  final List<CsvImportPlanRow> plan;
  final List<CsvImportError> errors;

  const _SummaryHeader({required this.plan, required this.errors});

  @override
  Widget build(BuildContext context) {
    final created = plan.where((p) => p.action == CsvImportAction.create).length;
    final updated = plan.length - created;
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Wrap(
        spacing: 24,
        runSpacing: 8,
        children: [
          Text(l10n.createdCount(created),
              style: Theme.of(context).textTheme.titleMedium),
          Text(l10n.updatedCount(updated),
              style: Theme.of(context).textTheme.titleMedium),
          Text(l10n.skippedCount(errors.length),
              style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}
