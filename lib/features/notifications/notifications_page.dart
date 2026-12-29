import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  late Future<List<Map<String, dynamic>>> _future;
  final Set<String> _busy = <String>{};
  bool _markingAll = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Map<String, dynamic>>> _load() =>
      ref.read(apiRepositoryProvider).list('/notifications/inbox');

  Future<void> _markRead(Map<String, dynamic> item) async {
    final id = fieldValue(item, ['id'], fallback: '');
    if (id.isEmpty || id == '—' || _busy.contains(id)) return;

    setState(() => _busy.add(id));
    try {
      await ref.read(apiRepositoryProvider).dio.patch('/notifications/inbox/$id/read');
      if (!mounted) return;
      setState(() => _future = _load());
    } catch (error) {
      _message('Could not mark notification as read: $error');
    } finally {
      if (mounted) setState(() => _busy.remove(id));
    }
  }

  Future<void> _markAllRead() async {
    if (_markingAll) return;
    setState(() => _markingAll = true);
    try {
      await ref.read(apiRepositoryProvider).post('/notifications/inbox/read-all');
      if (!mounted) return;
      setState(() => _future = _load());
      _message('All notifications marked as read.');
    } catch (error) {
      _message('Could not update notifications: $error');
    } finally {
      if (mounted) setState(() => _markingAll = false);
    }
  }

  Future<void> _archive(Map<String, dynamic> item) async {
    final id = fieldValue(item, ['id'], fallback: '');
    if (id.isEmpty || id == '—' || _busy.contains(id)) return;

    setState(() => _busy.add(id));
    try {
      await ref.read(apiRepositoryProvider).post('/notifications/inbox/$id/archive');
      if (!mounted) return;
      setState(() => _future = _load());
    } catch (error) {
      _message('Could not archive notification: $error');
    } finally {
      if (mounted) setState(() => _busy.remove(id));
    }
  }

  void _message(String value) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
    future: _future,
    builder: (context, snapshot) {
      final items = snapshot.data ?? const <Map<String, dynamic>>[];
      final unread = items.where((item) => item['readAt'] == null).length;

      return RefreshIndicator(
        onRefresh: () async => setState(() => _future = _load()),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                const Expanded(
                  child: SectionTitle(
                    'Notifications',
                    subtitle: 'Operational alerts, approvals and company announcements.',
                  ),
                ),
                if (unread > 0)
                  TextButton(
                    onPressed: _markingAll ? null : _markAllRead,
                    child: _markingAll
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Mark all read'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (snapshot.connectionState == ConnectionState.waiting)
              const Center(child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ))
            else if (snapshot.hasError)
              GlassCard(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Notifications are unavailable.'),
                  const SizedBox(height: 6),
                  Text(
                    '${snapshot.error}',
                    style: const TextStyle(color: AppColors.muted, fontSize: 11),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _future = _load()),
                    child: const Text('Retry'),
                  ),
                ],
              ))
            else if (items.isEmpty)
              const GlassCard(child: Text(
                'You are all caught up.',
                style: TextStyle(color: AppColors.muted),
              ))
            else
              ...items.map((item) {
                final id = fieldValue(item, ['id'], fallback: '');
                final isRead = item['readAt'] != null;
                final isBusy = _busy.contains(id);
                final createdAt = fieldValue(item, ['createdAt'], fallback: '');
                return Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Expanded(child: Text(
                            fieldValue(item, ['title']),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          )),
                          Text(
                            isRead ? 'Read' : 'Unread',
                            style: TextStyle(
                              color: isRead ? AppColors.muted : AppColors.cyan,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ]),
                        const SizedBox(height: 6),
                        Text(
                          fieldValue(item, ['body']),
                          style: const TextStyle(color: AppColors.muted, fontSize: 12),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          fieldValue(item, ['category'], fallback: 'General') +
                              (createdAt.isEmpty ? '' : ' · $createdAt'),
                          style: const TextStyle(color: AppColors.muted, fontSize: 10),
                        ),
                        if (!isRead || isBusy)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: isBusy || isRead ? null : () => _markRead(item),
                              child: isBusy
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Text('Mark as read'),
                            ),
                          )
                        else
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: isBusy ? null : () => _archive(item),
                              child: isBusy ? const Text('Updating…') : const Text('Archive'),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      );
    },
  );
}
