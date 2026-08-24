import 'package:flutter_test/flutter_test.dart';
import 'package:labees_dashboard/core/helpers/constants.dart';
import 'package:labees_dashboard/features/returns/data/models/issue_detail_model.dart';
import 'package:labees_dashboard/features/returns/data/models/issue_list_item_model.dart';

void main() {
  test('issue list parses product and immutable order date', () {
    final issue = IssueListItemModel.fromJson({
      'id': 'issue-1',
      'ticketNumber': 'TKT-260714-ABC123',
      'type': 'damaged_item',
      'status': 'submitted',
      'orderId': 'order-1',
      'trackingId': 'ORD-260714-ABC123',
      'productName': 'Abaya',
      'orderCreatedAt': '2026-07-10T08:00:00.000Z',
      'customer': {'id': 'customer-1', 'fullName': 'Customer'},
      'createdAt': '2026-07-14T10:00:00.000Z',
    });

    expect(issue.productName, 'Abaya');
    expect(issue.orderCreatedAt.toUtc(), DateTime.utc(2026, 7, 10, 8));
    expect(issue.type, IssueType.damagedItem);
  });

  test('item issue detail parses snapshot price and requested resolution', () {
    final issue = IssueDetailModel.fromJson({
      'id': 'issue-1',
      'ticketNumber': 'TKT-260714-ABC123',
      'type': 'wrong_item',
      'status': 'under_review',
      'resolution': 'exchange',
      'orderItem': {
        'name': 'Abaya',
        'imagePath': 'https://cdn.example.com/abaya.jpg',
        'variantDetails': {'size': 'M', 'color': 'Black'},
      },
      'orderCreatedAt': '2026-07-10T08:00:00.000Z',
      'priceAtPurchase': 145.5,
      'attachmentUrls': <String>[],
      'createdAt': '2026-07-14T10:00:00.000Z',
    });

    expect(issue.orderItem?.name, 'Abaya');
    expect(issue.priceAtPurchase, 145.5);
    expect(issue.resolution, 'exchange');
  });

  test(
    'late-order detail supports an order-level issue without product data',
    () {
      final issue = IssueDetailModel.fromJson({
        'id': 'issue-2',
        'ticketNumber': 'TKT-260714-DEF456',
        'type': 'late_order',
        'status': 'submitted',
        'orderCreatedAt': '2026-07-01T08:00:00.000Z',
        'attachmentUrls': <String>[],
        'createdAt': '2026-07-14T10:00:00.000Z',
      });

      expect(issue.orderItem, isNull);
      expect(issue.priceAtPurchase, isNull);
      expect(issue.type, IssueType.lateOrder);
    },
  );
}
