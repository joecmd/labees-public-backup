import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:labees/core/di/dependency_injection.dart';
import 'package:labees/core/helpers/shared_pref_helper.dart';
import 'package:labees/core/localization/locale_keys.g.dart';
import 'package:labees/core/services/auth_intent_service.dart';
import 'package:labees/core/widgets/guest_gate.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:labees/features/help_center/presentation/cubits/support_tickets_cubit.dart';

@RoutePage()
class SupportTicketsScreen extends StatelessWidget implements AutoRouteWrapper {
  const SupportTicketsScreen({super.key});
  static const path = '/support-tickets';

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (_) => getIt<SupportTicketsCubit>()..load(),
    child: this,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.tr(LocaleKeys.help_center_support_requests)),
    ),
    floatingActionButton: AnimatedBuilder(
      animation: AuthIntentService.instance,
      builder: (context, _) => FutureBuilder<bool>(
        key: ValueKey(AuthIntentService.instance.revision),
        future: SharedPrefHelper.isLoggedIn(),
        builder: (context, snapshot) => snapshot.data == true
            ? FloatingActionButton.extended(
                onPressed: () => _create(context),
                icon: const Icon(Icons.add),
                label: Text(context.tr(LocaleKeys.help_center_new_request)),
              )
            : const SizedBox.shrink(),
      ),
    ),
    body: GuestGate(
      message: context.tr(LocaleKeys.help_center_sign_in_required),
      subtitle: context.tr(LocaleKeys.help_center_sign_in_required_desc),
      onAuthenticated: context.read<SupportTicketsCubit>().load,
      child: BlocBuilder<SupportTicketsCubit, SupportTicketsState>(
        builder: (context, state) {
          if (state.loading && state.tickets.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.error != null && state.tickets.isEmpty) {
            return Center(
              child: Text(context.tr(LocaleKeys.help_center_support_error)),
            );
          }
          if (state.tickets.isEmpty) {
            return Center(
              child: Text(context.tr(LocaleKeys.help_center_no_requests)),
            );
          }
          return RefreshIndicator(
            onRefresh: context.read<SupportTicketsCubit>().load,
            child: ListView.separated(
              itemCount: state.tickets.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final ticket = state.tickets[index];
                return ListTile(
                  title: Text(ticket.subject),
                  subtitle: Text(
                    '${ticket.ticketNumber} · ${ticket.status.replaceAll('_', ' ')}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.router.push(
                    SupportTicketDetailRoute(ticketId: ticket.id),
                  ),
                );
              },
            ),
          );
        },
      ),
    ),
  );

  Future<void> _create(BuildContext context) async {
    final screenContext = context;
    final subject = TextEditingController();
    final description = TextEditingController();
    final formKey = GlobalKey<FormState>();
    String type = 'general_inquiry';
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(context.tr(LocaleKeys.help_center_new_request)),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: type,
                    items: [
                      DropdownMenuItem(
                        value: 'general_inquiry',
                        child: Text(
                          context.tr(LocaleKeys.help_center_general_question),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'technical_issue',
                        child: Text(
                          context.tr(LocaleKeys.help_center_technical_issue),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'account_issue',
                        child: Text(
                          context.tr(LocaleKeys.help_center_account_issue),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'payment_issue',
                        child: Text(
                          context.tr(LocaleKeys.help_center_payment_issue),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'delivery_issue',
                        child: Text(
                          context.tr(LocaleKeys.help_center_delivery_issue),
                        ),
                      ),
                    ],
                    onChanged: (value) => setState(() => type = value!),
                  ),
                  TextFormField(
                    controller: subject,
                    decoration: InputDecoration(
                      labelText: context.tr(LocaleKeys.help_center_subject),
                    ),
                    validator: (value) => (value?.trim().length ?? 0) < 3
                        ? context.tr(LocaleKeys.help_center_subject_validation)
                        : null,
                  ),
                  TextFormField(
                    controller: description,
                    minLines: 3,
                    maxLines: 6,
                    decoration: InputDecoration(
                      labelText: context.tr(
                        LocaleKeys.help_center_how_can_we_help,
                      ),
                    ),
                    validator: (value) => (value?.trim().length ?? 0) < 10
                        ? context.tr(
                            LocaleKeys.help_center_description_validation,
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: Navigator.of(dialogContext).pop,
              child: Text(context.tr(LocaleKeys.common_cancel)),
            ),
            FilledButton(
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final id = await screenContext
                    .read<SupportTicketsCubit>()
                    .create(
                      type: type,
                      subject: subject.text.trim(),
                      description: description.text.trim(),
                    );
                if (id != null && dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                  if (screenContext.mounted) {
                    screenContext.router.push(
                      SupportTicketDetailRoute(ticketId: id),
                    );
                  }
                }
              },
              child: Text(context.tr(LocaleKeys.help_center_send)),
            ),
          ],
        ),
      ),
    );
    subject.dispose();
    description.dispose();
  }
}
