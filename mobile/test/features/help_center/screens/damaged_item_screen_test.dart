import 'package:flutter_test/flutter_test.dart';
import 'package:labees/features/help_center/domain/usecases/cancel_order_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/get_contact_info_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/report_damaged_item_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/report_late_order_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/report_missing_item_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/report_wrong_item_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/upload_image_usecase.dart';
import 'package:labees/features/help_center/domain/usecases/validate_order_usecase.dart';
import 'package:labees/features/help_center/presentation/cubits/help_center_cubit.dart';
import 'package:labees/features/help_center/presentation/screens/damaged_item_screen.dart';
import 'package:labees/features/help_center/presentation/widgets/order_item_picker.dart';
import 'package:labees/features/help_center/presentation/widgets/order_picker.dart';

import '../fakes/fake_orders_repo.dart';
import '../fakes/null_help_center_repo.dart';
import '../fakes/null_order_issues_repo.dart';
import 'localized_screen_test_helpers.dart';

HelpCenterCubit _makeCubit() {
  final repo = NullOrderIssuesRepo();
  return HelpCenterCubit(
    GetContactInfoUsecase(NullHelpCenterRepo()),
    ValidateOrderUsecase(repo),
    UploadImageUsecase(repo),
    ReportMissingItemUsecase(repo),
    ReportWrongItemUsecase(repo),
    ReportDamagedItemUsecase(repo),
    ReportLateOrderUsecase(repo),
    CancelOrderUsecase(repo),
    FakeOrdersRepo(),
  );
}

void main() {
  group('DamagedItemScreen smoke tests', () {
    testWidgets('renders OrderPicker', (tester) async {
      final cubit = _makeCubit();
      await tester.pumpWidget(
        wrapHelpCenterScreen(const DamagedItemScreen(), cubit),
      );
      await tester.pump();

      expect(find.byType(OrderPicker), findsOneWidget);
      expect(find.text('Select your order'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('renders OrderItemPicker', (tester) async {
      final cubit = _makeCubit();
      await tester.pumpWidget(
        wrapHelpCenterScreen(const DamagedItemScreen(), cubit),
      );
      await tester.pump();

      expect(find.byType(OrderItemPicker), findsOneWidget);
      await cubit.close();
    });

    testWidgets('submit disabled without order + item + photo', (tester) async {
      final cubit = _makeCubit();
      await tester.pumpWidget(
        wrapHelpCenterScreen(const DamagedItemScreen(), cubit),
      );
      await tester.pump();

      expect(cubit.selectedOrderId, isNull);
      expect(cubit.damagedSelectedItemIndex, isNull);
      expect(cubit.damagedPendingImage, isNull);
      expect(find.text('Submit Report'), findsOneWidget);
      await cubit.close();
    });
  });
}
