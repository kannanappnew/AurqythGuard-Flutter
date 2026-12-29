import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import 'manager_route_access.dart';

/// Fail-closed presentation gate for manager-only mobile routes.
/// The backend remains authoritative and validates every protected API.
class ManagerRouteGate extends ConsumerWidget {
  const ManagerRouteGate({
    super.key,
    required this.routePath,
    required this.child,
  });

  final String routePath;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permissions = ref.watch(managerPermissionCodesProvider);
    return permissions.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.cyan)),
      ),
      error: (_, __) => const _ManagerAccessDenied(),
      data: (codes) => hasManagerRouteAccess(routePath, codes)
          ? child
          : const _ManagerAccessDenied(),
    );
  }
}

class _ManagerAccessDenied extends StatelessWidget {
  const _ManagerAccessDenied();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, color: AppColors.amber, size: 42),
            const SizedBox(height: 14),
            const Text(
              'Manager access required',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Your account does not have the permissions required for this workspace. Contact your organisation administrator if you believe this is incorrect.',
              style: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => context.go('/home'),
              icon: const Icon(Icons.home_outlined),
              label: const Text('Back to home'),
            ),
          ],
        ),
      ),
    ),
  );
}
