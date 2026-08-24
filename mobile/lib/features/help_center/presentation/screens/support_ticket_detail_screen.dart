import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/features/help_center/presentation/cubits/support_tickets_cubit.dart';

@RoutePage()
class SupportTicketDetailScreen extends StatefulWidget
    implements AutoRouteWrapper {
  const SupportTicketDetailScreen({super.key, required this.ticketId});
  final String ticketId;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (_) => getIt<SupportTicketsCubit>()..open(ticketId),
    child: this,
  );

  @override
  State<SupportTicketDetailScreen> createState() =>
      _SupportTicketDetailScreenState();
}

class _SupportTicketDetailScreenState extends State<SupportTicketDetailScreen> {
  final _reply = TextEditingController();

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.tr(LocaleKeys.help_center_support_conversation)),
    ),
    body: BlocBuilder<SupportTicketsCubit, SupportTicketsState>(
      builder: (context, state) {
        final ticket = state.selected;
        if (ticket == null) {
          if (state.error != null) {
            return Center(
              child: FilledButton(
                onPressed: () =>
                    context.read<SupportTicketsCubit>().open(widget.ticketId),
                child: Text(context.tr(LocaleKeys.common_retry)),
              ),
            );
          }
          return const Center(child: CircularProgressIndicator());
        }
        final closed = ticket.status == 'closed' || ticket.status == 'resolved';
        return Column(
          children: [
            ListTile(
              title: Text(ticket.subject),
              subtitle: Text(
                '${ticket.ticketNumber} · ${ticket.status.replaceAll('_', ' ')}',
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (ticket.messages.isEmpty &&
                      (ticket.description?.isNotEmpty ?? false))
                    _bubble(ticket.description!, true),
                  ...ticket.messages.map(
                    (message) => _bubble(
                      message.message,
                      message.senderType == 'customer',
                    ),
                  ),
                ],
              ),
            ),
            if (!closed)
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _reply,
                          decoration: InputDecoration(
                            hintText: context.tr(
                              LocaleKeys.help_center_write_reply,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: () async {
                          final message = _reply.text.trim();
                          if (message.isEmpty) return;
                          if (await context.read<SupportTicketsCubit>().reply(
                            widget.ticketId,
                            message,
                          )) {
                            _reply.clear();
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );

  Widget _bubble(String text, bool mine) => Align(
    alignment: mine
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart,
    child: Card(
      child: Padding(padding: const EdgeInsets.all(12), child: Text(text)),
    ),
  );
}
