import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/database/database.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/catch_otp_service.dart';
import '../../../core/services/session_provider.dart';
import '../../../l10n/app_localizations.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  List<UserData> _operators = [];
  UserData? _owner;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    final db = context.read<AppDatabase>();
    final authService = AuthService(db);

    final owner = await authService.getOwner();
    final operators = await authService.getOperators();

    if (mounted) {
      setState(() { _owner = owner; _operators = operators; _loading = false; });
    }
  }

  Future<void> _addOperator() async {
    final l10n = AppLocalizations.of(context);
    final nameController = TextEditingController();
    final pinController = TextEditingController();
    final pinConfirmController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.addOperator),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(hintText: l10n.name),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: pinController,
              decoration: InputDecoration(hintText: l10n.pinWithDigits),
              obscureText: true,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: pinConfirmController,
              decoration: InputDecoration(hintText: l10n.confirmPin),
              obscureText: true,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.add),
          ),
        ],
      ),
    );

    if (result == true && nameController.text.trim().isNotEmpty && pinController.text.trim().isNotEmpty) {
      if (pinController.text.trim() != pinConfirmController.text.trim()) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.pinsDoNotMatch)),
          );
        }
        return;
      }

      final db = context.read<AppDatabase>();
      final authService = AuthService(db);
      await authService.createUser(
        name: nameController.text.trim(),
        pin: pinController.text.trim(),
        role: 'operator',
        actingUserId: context.read<SessionProvider>().userId ?? '',
      );
      _loadUsers();
    }
  }

  Future<void> _deleteOperator(String id) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteOperator),
        content: Text(l10n.areYouSure),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final db = context.read<AppDatabase>();
      final authService = AuthService(db);
      await authService.deleteUser(id,
          actingUserId: context.read<SessionProvider>().userId ?? '');
      _loadUsers();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        if (_owner != null) ...[
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(l10n.owner, style: Theme.of(context).textTheme.titleSmall),
          ),
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.admin_panel_settings)),
            title: Text(_owner!.name),
            subtitle: Text(
              _owner!.phone != null
                  ? '${l10n.owner} · ${formatEthiopianPhone(_owner!.phone!)}'
                  : l10n.owner,
            ),
          ),
          const Divider(),
        ],
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.operators, style: Theme.of(context).textTheme.titleSmall),
              TextButton.icon(
                onPressed: _addOperator,
                icon: const Icon(Icons.add, size: 18),
                label: Text(l10n.add),
              ),
            ],
          ),
        ),
        if (_operators.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(l10n.noOperatorsYet),
          )
        else
          ..._operators.map((op) => ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(op.name),
                subtitle: Text(l10n.operator),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _deleteOperator(op.id),
                ),
              )),
      ],
    );
  }
}
