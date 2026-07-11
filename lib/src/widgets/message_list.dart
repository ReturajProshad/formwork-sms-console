import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/sms_providers.dart';
import '../models/sms_message.dart';

class MessageList extends ConsumerStatefulWidget {
  const MessageList({super.key});

  @override
  ConsumerState<MessageList> createState() => _MessageListState();
}

class _MessageListState extends ConsumerState<MessageList> {
  final List<SmsMessage> _allMessages = [];
  String? _nextCursor;
  bool _isLoadingMore = false;
  bool _hasInitialLoad = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _initialLoad();
  }

  void _initialLoad() {
    if (_hasInitialLoad) return;
    _hasInitialLoad = true;
    _nextCursor = null;
    _allMessages.clear();
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || _nextCursor == null && _allMessages.isNotEmpty) return;

    setState(() => _isLoadingMore = true);

    try {
      final tenantId = ref.read(currentTenantProvider).id;
      final repo = ref.read(smsRepositoryProvider(tenantId));
      final page = await repo.getMessages(cursor: _nextCursor, limit: 50);

      if (!mounted) return;

      setState(() {
        _allMessages.addAll(page.items);
        _nextCursor = page.nextCursor;
        _isLoadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(messagesProvider, (prev, next) {
      next.whenOrNull(
        data: (page) {
          if (mounted) {
            setState(() {
              _allMessages.clear();
              _allMessages.addAll(page.items);
              _nextCursor = page.nextCursor;
            });
          }
        },
      );
    });

    final messagesAsync = ref.watch(messagesProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Message History', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Expanded(
              child: messagesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => _ErrorState(
                  message: _errorMessage(error),
                  onRetry: () => ref.invalidate(messagesProvider),
                ),
                data: (_) {
                  if (_allMessages.isEmpty) {
                    return _EmptyState();
                  }

                  return NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification is ScrollEndNotification &&
                          notification.metrics.pixels >=
                              notification.metrics.maxScrollExtent - 100) {
                        _loadMore();
                      }
                      return false;
                    },
                    child: ListView.separated(
                      itemCount: _allMessages.length + (_nextCursor != null ? 1 : 0),
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        if (index == _allMessages.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                          );
                        }

                        final message = _allMessages[index];
                        return _MessageItem(message: message);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _errorMessage(Object error) {
    if (error is Exception && error.toString().contains('timed out')) {
      return 'Network error. Check your connection.';
    }
    return 'Could not load messages.';
  }
}

class _MessageItem extends StatelessWidget {
  final SmsMessage message;

  const _MessageItem({required this.message});

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (message.status) {
      'DELIVERED' => Colors.green,
      'SENT' => Colors.blue,
      'ACCEPTED' => Colors.orange,
      'FAILED' => Colors.red,
      _ => Colors.grey,
    };

    return Semantics(
      label: 'Message to ${message.recipient}, status ${message.status}, cost ${message.cost.toDisplayString()}',
      child: ListTile(
        dense: true,
        leading: Icon(Icons.circle, size: 10, color: statusColor),
        title: Text(message.recipient, style: Theme.of(context).textTheme.bodyLarge),
        subtitle: Text(
          _formatTime(message.sentAt),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        trailing: Text(
          message.cost.toDisplayString(),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox, size: 48, color: Theme.of(context).disabledColor),
            const SizedBox(height: 12),
            Text(
              'No messages yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Send your first SMS using the form above.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, color: Theme.of(context).colorScheme.error, size: 32),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Semantics(
              button: true,
              label: 'Retry loading messages',
              child: OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
