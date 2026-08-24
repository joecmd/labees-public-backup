import { deliveryService } from '@/delivery';
import {
  DeliveryAddress,
  DeliveryProviderError,
} from '@/delivery/delivery.service';
import { BrandModel } from '@/entities/brand.entity';
import { OrderDelivery, OrderModel } from '@/entities/order.entity';
import { UserModel } from '@/entities/user.entity';
import {
  isValidSystemStatusTransition,
  isValidVendorStatusTransition,
  OrderStatus,
  OrderStatusNotificationCopy,
  OrderStatusType,
} from '@/shared/constants/orders';
import { notificationService } from '@/notifications/notification.service';
import { NotificationCtaTargetType } from '@/entities/notification.entity';
import { OrderTrackingResponse } from './order.models';

class OrderService {
  /**
   * Notify the order's customer of a status change (in-app + FCM push).
   * Best-effort: createNotification is internally fail-safe, and we swallow any
   * error here so a notification never blocks the status transition.
   */
  private async notifyCustomerStatus(
    customerId: string,
    orderId: string,
    newStatus: OrderStatusType
  ): Promise<void> {
    try {
      const copy = OrderStatusNotificationCopy[newStatus];
      if (!copy) return;
      void notificationService
        .createNotification({
          userId: customerId,
          title: copy.label,
          body: copy.subtitle,
          cta: {
            label: 'View order',
            targetType: NotificationCtaTargetType.ORDER,
            targetId: orderId,
          },
          data: { type: 'order_status', orderId, status: newStatus },
        })
        .catch(() => undefined);
    } catch {
      // ignore — notification must never break the order flow
    }
  }

  /**
   * Get customer's orders with pagination and optional status filter
   */
  async getCustomerOrders(
    customerId: string,
    options: { page: number; limit: number; status?: OrderStatusType }
  ) {
    const { page, limit, status } = options;
    const skip = (page - 1) * limit;

    const query: Record<string, unknown> = { customer: customerId };
    if (status) query.status = status;

    const [orders, total] = await Promise.all([
      OrderModel.find(query)
        .populate('brand', 'name')
        .sort({ createdAt: -1 })
        .skip(skip)
        .limit(limit),
      OrderModel.countDocuments(query),
    ]);

    return {
      orders,
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  /**
   * Get single order by ID (for customer)
   */
  async getCustomerOrder(customerId: string, orderId: string) {
    const order = await OrderModel.findOne({
      _id: orderId,
      customer: customerId,
    }).populate('brand', 'name');

    return order;
  }

  async getCustomerOrderTracking(
    customerId: string,
    orderId: string
  ): Promise<OrderTrackingResponse | null> {
    const order = await OrderModel.findOne({
      _id: orderId,
      customer: customerId,
    });
    if (!order) return null;
    return this.toTrackingResponse(order);
  }

  /**
   * Get brand's orders with pagination, optional status filter, search, and sort
   */
  async getBrandOrders(
    brandId: string,
    options: {
      page: number;
      limit: number;
      status?: OrderStatusType;
      search?: string;
      sort?: string;
    }
  ) {
    const { page, limit, status, search, sort } = options;
    const skip = (page - 1) * limit;

    const query: Record<string, unknown> = { brand: brandId };
    if (status) query.status = status;

    if (search) {
      const regex = new RegExp(search, 'i');
      const matchedCustomers = await UserModel.find({ fullName: regex })
        .select({ _id: 1 })
        .lean<Array<{ _id: import('mongoose').Types.ObjectId }>>();
      const customerIds = matchedCustomers.map(c => c._id);
      query.$or = [
        { trackingId: regex },
        ...(customerIds.length ? [{ customer: { $in: customerIds } }] : []),
      ];
    }

    const sortPayload: Record<string, 1 | -1> = { createdAt: -1 };
    if (sort) {
      const [field, direction] = sort.split('_');
      sortPayload[field] = direction === 'asc' ? 1 : -1;
    }

    const [orders, total] = await Promise.all([
      OrderModel.find(query)
        .populate('brand', 'name')
        .populate('customer', 'fullName email phoneNumber')
        .sort(sortPayload)
        .skip(skip)
        .limit(limit),
      OrderModel.countDocuments(query),
    ]);

    return {
      orders,
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  /**
   * Get single order by ID (for brand admin)
   */
  async getBrandOrder(brandId: string, orderId: string) {
    const order = await OrderModel.findOne({
      _id: orderId,
      brand: brandId,
    })
      .populate('brand', 'name')
      .populate('customer', 'fullName email phoneNumber');

    return order;
  }

  /**
   * Update order status (for brand admin)
   */
  async updateOrderStatus(
    brandId: string,
    orderId: string,
    newStatus: OrderStatusType
  ) {
    if (newStatus === OrderStatus.OUT_FOR_DELIVERY) {
      return this.readyForDelivery(brandId, orderId);
    }

    const order = await OrderModel.findOne({ _id: orderId, brand: brandId });

    if (!order) {
      throw Object.assign(new Error('Order not found'), { statusCode: 404 });
    }

    const currentStatus = order.status;

    if (!isValidVendorStatusTransition(currentStatus, newStatus)) {
      throw Object.assign(
        new Error(
          `Invalid status transition from '${currentStatus}' to '${newStatus}' for vendor`
        ),
        { statusCode: 400, code: 'INVALID_STATUS_TRANSITION' }
      );
    }

    order.status = newStatus;
    await order.save();

    // Tell the customer their order advanced (in-app + push).
    await this.notifyCustomerStatus(
      String(order.customer),
      order.id,
      newStatus
    );

    return {
      orderId: order.id,
      previousStatus: currentStatus,
      newStatus: order.status,
    };
  }

  /**
   * Vendor's "Ready for Delivery" action. Claim the delivery before making the
   * external call, then transition to OUT_FOR_DELIVERY only after a successful
   * booking. This makes double-clicks retry-safe and never creates a ghost
   * out-for-delivery order.
   */
  async readyForDelivery(brandId: string, orderId: string) {
    const order = await OrderModel.findOne({ _id: orderId, brand: brandId });
    if (!order) {
      throw Object.assign(new Error('Order not found'), { statusCode: 404 });
    }

    if (
      order.status === OrderStatus.OUT_FOR_DELIVERY &&
      order.delivery?.bookingStatus === 'booked'
    ) {
      return {
        orderId: order.id,
        previousStatus: OrderStatus.OUT_FOR_DELIVERY,
        newStatus: OrderStatus.OUT_FOR_DELIVERY,
        delivery: this.deliverySummary(order.delivery),
      };
    }

    if (order.status !== OrderStatus.PREPARING) {
      throw Object.assign(
        new Error('Only preparing orders can be sent for delivery'),
        { statusCode: 400, code: 'INVALID_STATUS_TRANSITION' }
      );
    }

    const brand = await BrandModel.findById(brandId).lean();
    if (!brand) {
      throw Object.assign(new Error('Brand not found'), { statusCode: 404 });
    }

    const pickup = this.buildPickupAddress(brand);
    const dropoff = this.buildDropoffAddress(order.shippingAddress);
    const senderPhone = brand.contact?.phone?.trim();
    if (!senderPhone) {
      throw Object.assign(
        new Error('Set a store contact phone before requesting a driver'),
        { statusCode: 409, code: 'DELIVERY_PICKUP_PHONE_MISSING' }
      );
    }

    const senderName =
      brand.name.en?.name || brand.name.ar?.name || 'Labees vendor';
    const customer = await UserModel.findById(order.customer)
      .select({ email: 1 })
      .lean<{ email?: string } | null>();
    const clientStopId = order.id;
    const attemptAt = new Date();
    const claimed = await OrderModel.findOneAndUpdate(
      {
        _id: orderId,
        brand: brandId,
        status: OrderStatus.PREPARING,
        $or: [
          { delivery: { $exists: false } },
          // A definite rejection can be retried. An uncertain network result
          // may already have created a ShipBee job, so never auto-retry it and
          // risk dispatching two drivers.
          { 'delivery.bookingStatus': 'failed' },
        ],
      },
      {
        $set: {
          delivery: {
            provider: deliveryService.provider,
            bookingStatus: 'booking',
            clientStopId,
            pickup,
            bookingAttemptedAt: attemptAt,
          },
        },
      },
      { new: true }
    );

    if (!claimed) {
      const current = await OrderModel.findOne({
        _id: orderId,
        brand: brandId,
      });
      if (
        current?.status === OrderStatus.OUT_FOR_DELIVERY &&
        current.delivery?.bookingStatus === 'booked'
      ) {
        return {
          orderId: current.id,
          previousStatus: OrderStatus.OUT_FOR_DELIVERY,
          newStatus: OrderStatus.OUT_FOR_DELIVERY,
          delivery: this.deliverySummary(current.delivery),
        };
      }
      throw Object.assign(
        new Error('A delivery booking is already being processed'),
        { statusCode: 409, code: 'DELIVERY_BOOKING_IN_PROGRESS' }
      );
    }

    try {
      const booking = await deliveryService.book({
        orderId: claimed.id,
        trackingId: claimed.trackingId,
        clientStopId,
        pickup,
        dropoff,
        sender: {
          name: senderName,
          phone: senderPhone,
          email: brand.contact?.email,
        },
        receiver: {
          name: claimed.shippingAddress.fullName,
          phone: claimed.shippingAddress.phone,
          email: customer?.email,
        },
        items: claimed.items.map(item => {
          const variant = item.productSnapshot.variantDetails;
          const options = [variant?.size, variant?.color]
            .filter(Boolean)
            .join(' / ');
          return {
            name: options
              ? `${item.productSnapshot.name} (${options})`
              : item.productSnapshot.name,
            quantity: item.quantity,
            price: item.priceAtPurchase,
          };
        }),
      });

      claimed.delivery = {
        ...(claimed.delivery as OrderDelivery),
        provider: booking.provider,
        bookingStatus: 'booked',
        providerOrderId: booking.providerOrderId,
        providerOrderNo: booking.providerOrderNo,
        providerStatus: booking.providerStatus,
        bookedAt: booking.bookedAt,
        expectedDeliveryAt: booking.expectedDeliveryAt,
        driver: booking.driver,
        lastError: undefined,
      };
      claimed.status = OrderStatus.OUT_FOR_DELIVERY;
      await claimed.save();

      await this.notifyCustomerStatus(
        String(claimed.customer),
        claimed.id,
        OrderStatus.OUT_FOR_DELIVERY
      );

      return {
        orderId: claimed.id,
        previousStatus: OrderStatus.PREPARING,
        newStatus: claimed.status,
        delivery: this.deliverySummary(claimed.delivery),
      };
    } catch (error) {
      const providerError =
        error instanceof DeliveryProviderError
          ? error
          : new DeliveryProviderError(
              error instanceof Error ? error.message : 'Unknown delivery error',
              'DELIVERY_BOOKING_ERROR'
            );
      claimed.delivery = {
        ...(claimed.delivery as OrderDelivery),
        bookingStatus: providerError.ambiguous ? 'uncertain' : 'failed',
        lastError: providerError.message,
      };
      await claimed.save();
      throw Object.assign(
        new Error(
          providerError.ambiguous
            ? 'Delivery booking could not be confirmed. Please wait before retrying.'
            : 'Could not request a ShipBee driver. Please try again.'
        ),
        {
          statusCode: 502,
          code: providerError.ambiguous
            ? 'DELIVERY_BOOKING_UNCERTAIN'
            : 'DELIVERY_BOOKING_FAILED',
        }
      );
    }
  }

  /**
   * Vendor ACCEPTS a pending order -> moves it to PREPARING.
   */
  async acceptOrder(brandId: string, orderId: string) {
    return this.updateOrderStatus(brandId, orderId, OrderStatus.PREPARING);
  }

  /**
   * Vendor DECLINES a pending order -> CANCELLED, recording the reason.
   */
  async declineOrder(
    brandId: string,
    orderId: string,
    reason?: string,
    comments?: string
  ) {
    const order = await OrderModel.findOne({ _id: orderId, brand: brandId });

    if (!order) {
      throw Object.assign(new Error('Order not found'), { statusCode: 404 });
    }

    if (!isValidVendorStatusTransition(order.status, OrderStatus.CANCELLED)) {
      throw Object.assign(
        new Error(
          `Cannot decline an order in status '${order.status}'. Only pending orders can be declined.`
        ),
        { statusCode: 400, code: 'INVALID_STATUS_TRANSITION' }
      );
    }

    const previousStatus = order.status;
    order.status = OrderStatus.CANCELLED;
    order.cancellationReason = reason ?? 'declined_by_vendor';
    if (comments) order.cancellationComments = comments;
    await order.save();

    return {
      orderId: order.id,
      previousStatus,
      newStatus: order.status,
    };
  }

  /**
   * System-driven status transition (ShipBee poller / mock driver).
   * NOT reachable from the vendor endpoint — used to auto-advance
   * OUT_FOR_DELIVERY -> DELIVERED etc. Looked up by order id only (no brand scope)
   * since the system acts globally across all brands' active orders.
   */
  async applySystemStatusTransition(
    orderId: string,
    newStatus: OrderStatusType
  ) {
    const order = await OrderModel.findById(orderId);

    if (!order) {
      throw Object.assign(new Error('Order not found'), { statusCode: 404 });
    }

    const currentStatus = order.status;

    if (!isValidSystemStatusTransition(currentStatus, newStatus)) {
      throw Object.assign(
        new Error(
          `Invalid system status transition from '${currentStatus}' to '${newStatus}'`
        ),
        { statusCode: 400, code: 'INVALID_STATUS_TRANSITION' }
      );
    }

    order.status = newStatus;
    await order.save();

    // System-driven advance (e.g. mock/ShipBee -> delivered): notify customer.
    await this.notifyCustomerStatus(
      String(order.customer),
      order.id,
      newStatus
    );

    return {
      orderId: order.id,
      previousStatus: currentStatus,
      newStatus: order.status,
    };
  }

  /**
   * Called by the in-process monitor. Provider failures are retained as raw
   * delivery state because Labees has no matching failed-delivery order status.
   */
  async refreshDeliveryStatus(orderId: string): Promise<void> {
    const order = await OrderModel.findById(orderId);
    if (
      !order ||
      order.status !== OrderStatus.OUT_FOR_DELIVERY ||
      order.delivery?.bookingStatus !== 'booked'
    ) {
      return;
    }

    const delivery = order.delivery;
    const update = await deliveryService.getStatus({
      clientStopId: delivery.clientStopId,
      providerOrderId: delivery.providerOrderId,
      bookedAt: delivery.bookedAt,
      expectedDeliveryAt: delivery.expectedDeliveryAt,
      pickup: delivery.pickup,
      dropoff: this.buildDropoffAddress(order.shippingAddress),
    });

    delivery.providerStatus = update.providerStatus;
    delivery.lastPolledAt = new Date();
    if (update.driver) delivery.driver = update.driver;
    await order.save();

    if (update.delivered && order.status === OrderStatus.OUT_FOR_DELIVERY) {
      await this.applySystemStatusTransition(order.id, OrderStatus.DELIVERED);
    }
  }

  private buildPickupAddress(brand: {
    location?: {
      address?: string;
      city?: string;
      country?: string;
      coordinates?: { lat: number; lng: number };
    };
  }): DeliveryAddress {
    const coordinates = brand.location?.coordinates;
    const street = brand.location?.address?.trim();
    if (!coordinates || !street) {
      throw Object.assign(
        new Error(
          'Set a store pickup pin and address before requesting a driver'
        ),
        { statusCode: 409, code: 'DELIVERY_PICKUP_LOCATION_MISSING' }
      );
    }
    return {
      country: this.normalizeCountry(brand.location?.country),
      city: brand.location?.city?.trim() || 'Doha',
      street,
      coordinates,
    };
  }

  private buildDropoffAddress(address: {
    country: string;
    city: string;
    street: string;
    coordinates?: { lat: number; lng: number };
    buildingNumber?: string;
    floor?: string;
    apartmentNumber?: string;
    zone?: string;
    landmarks?: string;
    district?: string;
    label?: string;
  }): DeliveryAddress {
    if (!address.coordinates) {
      throw Object.assign(
        new Error('The customer delivery address needs a map pin'),
        { statusCode: 409, code: 'DELIVERY_DROPOFF_LOCATION_MISSING' }
      );
    }
    return {
      country: this.normalizeCountry(address.country),
      city: address.city,
      street: address.street,
      buildingNumber: address.buildingNumber,
      floor: address.floor,
      apartmentNumber: address.apartmentNumber,
      zone: address.zone,
      landmarks: address.landmarks,
      district: address.district,
      label: address.label,
      coordinates: address.coordinates,
    };
  }

  private normalizeCountry(country?: string): string {
    return country?.trim().toUpperCase() === 'QA'
      ? 'Qatar'
      : country?.trim() || 'Qatar';
  }

  private deliverySummary(delivery?: OrderDelivery) {
    if (!delivery) return undefined;
    return {
      provider: delivery.provider,
      bookingStatus: delivery.bookingStatus,
      providerStatus: delivery.providerStatus,
    };
  }

  private toTrackingResponse(order: {
    id: string;
    trackingId: string;
    status: OrderStatusType;
    statusHistory: Array<{ status: OrderStatusType; timestamp: Date }>;
    shippingAddress: {
      street: string;
      city: string;
      country: string;
      coordinates?: { lat: number; lng: number };
    };
    delivery?: OrderDelivery;
  }): OrderTrackingResponse {
    const delivery = order.delivery;
    return {
      orderId: order.id,
      trackingId: order.trackingId,
      status: order.status,
      timeline: (order.statusHistory || []).map(entry => ({
        status: entry.status,
        timestamp: entry.timestamp.toISOString(),
      })),
      delivery: delivery
        ? {
            provider: delivery.provider,
            bookingStatus: delivery.bookingStatus,
            providerStatus: delivery.providerStatus,
            pickup: delivery.pickup
              ? {
                  coordinates: delivery.pickup.coordinates,
                  address: [
                    delivery.pickup.street,
                    delivery.pickup.city,
                    delivery.pickup.country,
                  ]
                    .filter(Boolean)
                    .join(', '),
                }
              : undefined,
            dropoff: order.shippingAddress.coordinates
              ? { coordinates: order.shippingAddress.coordinates }
              : undefined,
            driver: delivery.driver
              ? {
                  ...delivery.driver,
                  locationUpdatedAt:
                    delivery.driver.locationUpdatedAt?.toISOString(),
                }
              : undefined,
            expectedDeliveryAt: delivery.expectedDeliveryAt?.toISOString(),
            lastError: delivery.lastError,
          }
        : undefined,
    };
  }
}

export const orderService = new OrderService();
