import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:labees_dashboard/core/themes/app_text_styles.dart';
import 'package:labees_dashboard/core/widgets/app_notifications.dart';
import 'package:labees_dashboard/core/widgets/app_text_button.dart';
import 'package:labees_dashboard/features/notifications/data/models/broadcast_request_model.dart';
import 'package:labees_dashboard/features/notifications/presentation/cubits/push_cubit.dart';
import 'package:labees_dashboard/features/notifications/presentation/cubits/push_state.dart';
import 'package:labees_dashboard/features/banners/data/models/banner_target_option_model.dart';
import 'package:labees_dashboard/features/banners/data/repos/banners_repo_impl.dart';
import 'package:labees_dashboard/core/widgets/app_text_form_field.dart';

class PushComposerScreen extends StatelessWidget {
  static const String routePath = '/admin/push';

  const PushComposerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: GetIt.instance<PushCubit>(),
      child: const _PushView(),
    );
  }
}

class _PushView extends StatefulWidget {
  const _PushView();

  @override
  State<_PushView> createState() => _PushViewState();
}

class _PushViewState extends State<_PushView> {
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  String _targetType = 'none';
  String? _selectedTargetId;
  List<BannerTargetOption> _targetOptions = const [];
  bool _loadingTargets = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  void _confirmSend() {
    if (_titleCtrl.text.trim().isEmpty || _bodyCtrl.text.trim().isEmpty) {
      AppNotifications.showError(context, 'Title and message are required');
      return;
    }
    if (_targetType != 'none' && _selectedTargetId == null) {
      AppNotifications.showError(context, 'Select what the notification opens');
      return;
    }
    final cubit = context.read<PushCubit>();
    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: const Text('Send to all users?'),
        content: const Text(
          'This sends a push notification to every user with the app installed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dCtx);
              cubit.send(
                BroadcastRequestModel(
                  title: _titleCtrl.text.trim(),
                  body: _bodyCtrl.text.trim(),
                  targetType: _targetType,
                  targetId: _targetType == 'none' ? null : _selectedTargetId,
                ),
              );
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<PushCubit, PushState>(
        listener: (ctx, state) {
          if (state is PushSent) {
            AppNotifications.showSuccess(ctx, 'Notification sent to all users');
            _titleCtrl.clear();
            _bodyCtrl.clear();
            _selectedTargetId = null;
            setState(() => _targetType = 'none');
            ctx.read<PushCubit>().reset();
          } else if (state is PushError) {
            AppNotifications.showError(ctx, state.message);
          }
        },
        builder: (context, state) {
          final sending = state is PushSending;
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Push Notifications',
                  style: TextStyles.cairo22DarkBlueBold,
                ),
                Gap(6.h),
                Text(
                  'Compose an announcement and broadcast it to all app users.',
                  style: TextStyles.cairo14greyBlueRegular,
                ),
                Gap(24.h),
                SizedBox(
                  width: 520.w,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _titleCtrl,
                        maxLength: 120,
                        decoration: const InputDecoration(
                          labelText: 'Title',
                          hintText: 'e.g. New Collection Just Dropped',
                        ),
                      ),
                      Gap(8.h),
                      TextField(
                        controller: _bodyCtrl,
                        maxLength: 500,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Message',
                          hintText: 'e.g. Check out the latest arrivals!',
                        ),
                      ),
                      Gap(12.h),
                      DropdownButtonFormField<String>(
                        initialValue: _targetType,
                        decoration: const InputDecoration(
                          labelText: 'Tap opens',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'none',
                            child: Text('Just open the app'),
                          ),
                          DropdownMenuItem(
                            value: 'brand',
                            child: Text('A store / brand'),
                          ),
                          DropdownMenuItem(
                            value: 'product',
                            child: Text('A product'),
                          ),
                          DropdownMenuItem(
                            value: 'category',
                            child: Text('A category / collection'),
                          ),
                        ],
                        onChanged: (v) => _changeTargetType(v ?? 'none'),
                      ),
                      if (_targetType != 'none') ...[
                        Gap(12.h),
                        Autocomplete<BannerTargetOption>(
                          key: ValueKey(_targetType),
                          displayStringForOption: (option) => option.name,
                          optionsBuilder: (value) {
                            final query = value.text.trim().toLowerCase();
                            if (query.isEmpty) return _targetOptions;
                            return _targetOptions.where(
                              (option) =>
                                  option.name.toLowerCase().contains(query),
                            );
                          },
                          onSelected: (option) =>
                              setState(() => _selectedTargetId = option.id),
                          fieldViewBuilder:
                              (context, controller, focusNode, onSubmit) =>
                                  AppTextFormField(
                                    controller: controller,
                                    focusNode: focusNode,
                                    readOnly: _loadingTargets,
                                    hintText: _loadingTargets
                                        ? 'Loading ${_targetLabel()}…'
                                        : 'Search ${_targetLabel()} by name',
                                    preffixIcon: Icons.search,
                                    validator: (_) => null,
                                    onChanged: (_) => setState(
                                      () => _selectedTargetId = null,
                                    ),
                                  ),
                        ),
                      ],
                      Gap(24.h),
                      AppTextButton(
                        text: sending ? 'Sending…' : 'Send to all users',
                        isLoading: sending,
                        onPressed: sending ? null : _confirmSend,
                        textStyle: TextStyles.cairo14WhiteBold,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _targetLabel() {
    switch (_targetType) {
      case 'brand':
        return 'Store / Brand';
      case 'product':
        return 'Product';
      case 'category':
        return 'Category';
      default:
        return 'Target ID';
    }
  }

  Future<void> _changeTargetType(String value) async {
    setState(() {
      _targetType = value;
      _selectedTargetId = null;
      _targetOptions = const [];
      _loadingTargets = value != 'none';
    });
    if (value == 'none') return;

    final repo = GetIt.instance<BannersRepoImpl>();
    final result = switch (value) {
      'brand' => await repo.fetchBrandOptions(),
      'product' => await repo.fetchProductOptions(),
      'category' => await repo.fetchCategoryOptions(),
      _ => null,
    };
    if (!mounted) return;
    if (result == null) {
      setState(() => _loadingTargets = false);
      return;
    }
    result.fold(
      (error) => AppNotifications.showError(
        context,
        error.apiErrorModel.errorMessage ?? 'Failed to load targets',
      ),
      (options) => setState(() => _targetOptions = options),
    );
    setState(() => _loadingTargets = false);
  }
}
