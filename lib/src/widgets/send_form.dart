import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rj_form_engine/rj_form_engine.dart';
import '../providers/sms_providers.dart';
import '../repositories/sms_repository.dart';

final _fields = [
  FieldMeta.text(
    key: 'phone',
    label: 'Phone number',
    hint: '+4915112345678',
    required: true,
    validators: [
      (value) {
        final v = value as String?;
        if (v == null || v.trim().isEmpty) return 'Enter a phone number';
        if (!v.trim().startsWith('+')) {
          return 'Must be in E.164 format (e.g. +49...)';
        }
        return null;
      },
    ],
  ),
  FieldMeta.textArea(
    key: 'body',
    label: 'Message',
    hint: 'Type your message...',
    required: true,
    config: const TextConfig(maxLines: 3),
  ),
];

class SendForm extends ConsumerStatefulWidget {
  const SendForm({super.key});

  @override
  ConsumerState<SendForm> createState() => _SendFormState();
}

class _SendFormState extends ConsumerState<SendForm> {
  final _controller = FormController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_controller.validate(_fields)) return;

    final phone = _controller.values['phone'] as String?;
    final body = _controller.values['body'] as String?;
    if (phone == null || body == null) return;

    ref.read(sendSmsStateProvider.notifier).setLoading();

    try {
      final tenantId = ref.read(currentTenantProvider).id;
      final repo = ref.read(smsRepositoryProvider(tenantId));
      final result = await repo.sendSms(
        to: phone.trim(),
        body: body.trim(),
        referenceId: DateTime.now().millisecondsSinceEpoch.toString(),
      );

      if (!mounted) return;

      ref.read(sendSmsStateProvider.notifier).setData(result);
      ref.invalidate(costBreakdownProvider);
      ref.invalidate(messagesProvider);
      _controller.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Sent via ${result.provider} — ${result.cost.toDisplayString()}',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      final message = switch (e) {
        RateLimitException r =>
          'Rate limited. Try again in ${r.retryAfterSeconds}s.',
        UpstreamFailureException() =>
          'Provider temporarily unavailable. Try again.',
        NetworkException n => n.message,
        UnauthorizedException() => 'Session expired. Please re-authenticate.',
        ValidationException v => v.message,
        _ => 'Something went wrong. Try again.',
      };

      ref.read(sendSmsStateProvider.notifier).setError(e, StackTrace.current);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final sendState = ref.watch(sendSmsStateProvider);
    final isLoading = sendState.isLoading;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Send SMS', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),

            RjForm(
              fields: _fields,
              controller: _controller,
              hideSubmitButton: true,
            ),
            const SizedBox(height: 16),
            Semantics(
              button: true,
              label: 'Send SMS message',
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : _send,
                icon: isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send),
                label: Text(isLoading ? 'Sending...' : 'Send'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
