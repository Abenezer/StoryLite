import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/database/database.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/session_provider.dart';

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
    final nameController = TextEditingController();
    final pinController = TextEditingController();
    final pinConfirmController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Operator'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(hintText: 'Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: pinController,
              decoration: const InputDecoration(hintText: 'PIN (4+ digits)'),
              obscureText: true,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: pinConfirmController,
              decoration: const InputDecoration(hintText: 'Confirm PIN'),
              obscureText: true,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (result == true && nameController.text.trim().isNotEmpty && pinController.text.trim().isNotEmpty) {
      if (pinController.text.trim() != pinConfirmController.text.trim()) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('PINs do not match')),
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Operator'),
        content: const Text('Are you sure?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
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

    return Column(
      children: [
        if (_owner != null) ...[
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Owner', style: Theme.of(context).textTheme.titleSmall),
          ),
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.admin_panel_settings)),
            title: Text(_owner!.name),
            subtitle: const Text('Owner'),
          ),
          const Divider(),
        ],
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Operators', style: Theme.of(context).textTheme.titleSmall),
              TextButton.icon(
                onPressed: _addOperator,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add'),
              ),
            ],
          ),
        ),
        if (_operators.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('No operators yet'),
          )
        else
          ..._operators.map((op) => ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(op.name),
                subtitle: const Text('Operator'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _deleteOperator(op.id),
                ),
              )),
      ],
    );
  }
}
