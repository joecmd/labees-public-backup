import { logInfo } from '@/lib/logger';

export type DeliveryCoordinates = { lat: number; lng: number };

export type DeliveryAddress = {
  country: string;
  city: string;
  street: string;
  buildingNumber?: string;
  floor?: string;
  apartmentNumber?: string;
  zone?: string;
  landmarks?: string;
  district?: string;
  label?: string;
  coordinates: DeliveryCoordinates;
};

export type DeliveryDriver = {
  name?: string;
  phone?: string;
  profilePicture?: string;
  location?: DeliveryCoordinates;
  locationUpdatedAt?: Date;
};

export type DeliveryBookingRequest = {
  orderId: string;
  trackingId: string;
  clientStopId: string;
  pickup: DeliveryAddress;
  dropoff: DeliveryAddress;
  sender: { name: string; phone: string; email?: string };
  receiver: { name: string; phone: string; email?: string };
  items: Array<{ name: string; quantity: number; price: number }>;
};

export type DeliveryBooking = {
  provider: 'mock' | 'shipbee';
  providerOrderId?: string;
  providerOrderNo?: number;
  providerStatus: string;
  bookedAt: Date;
  expectedDeliveryAt?: Date;
  driver?: DeliveryDriver;
};

export type DeliveryStatusContext = {
  clientStopId: string;
  providerOrderId?: string;
  bookedAt?: Date;
  expectedDeliveryAt?: Date;
  pickup?: DeliveryAddress;
  dropoff?: DeliveryAddress;
};

export type DeliveryStatusUpdate = {
  providerStatus: string;
  delivered: boolean;
  failed: boolean;
  driver?: DeliveryDriver;
};

export class DeliveryProviderError extends Error {
  constructor(
    message: string,
    readonly code: string,
    readonly ambiguous: boolean = false
  ) {
    super(message);
    this.name = 'DeliveryProviderError';
  }
}

/**
 * Delivery integration seam. Booking is deliberately asynchronous: an order
 * remains PREPARING until the provider accepts the booking.
 */
export interface DeliveryService {
  readonly provider: 'mock' | 'shipbee';
  book(input: DeliveryBookingRequest): Promise<DeliveryBooking>;
  getStatus(context: DeliveryStatusContext): Promise<DeliveryStatusUpdate>;
}

const DEFAULT_MOCK_DRIVER: DeliveryDriver = {
  name: 'ShipBee demo driver',
  phone: '+974 5000 0000',
};

/**
 * Deterministic mock provider. Position is calculated from persisted booking
 * timestamps, so it survives a server restart and needs no per-order timer.
 */
export class MockDeliveryService implements DeliveryService {
  readonly provider = 'mock' as const;

  constructor(
    private readonly delayMs: number,
    private readonly now: () => Date = () => new Date()
  ) {}

  async book(input: DeliveryBookingRequest): Promise<DeliveryBooking> {
    const bookedAt = this.now();
    const expectedDeliveryAt = new Date(bookedAt.getTime() + this.delayMs);
    logInfo('[MockDelivery] booked delivery', {
      orderId: input.orderId,
      clientStopId: input.clientStopId,
      delayMs: this.delayMs,
    });

    return {
      provider: this.provider,
      providerOrderId: 'mock-' + input.orderId,
      providerStatus: 'Assigned',
      bookedAt,
      expectedDeliveryAt,
      driver: {
        ...DEFAULT_MOCK_DRIVER,
        location: input.pickup.coordinates,
        locationUpdatedAt: bookedAt,
      },
    };
  }

  async getStatus(
    context: DeliveryStatusContext
  ): Promise<DeliveryStatusUpdate> {
    if (
      !context.bookedAt ||
      !context.expectedDeliveryAt ||
      !context.pickup ||
      !context.dropoff
    ) {
      throw new DeliveryProviderError(
        'Mock delivery has no persisted route',
        'MOCK_ROUTE_MISSING'
      );
    }

    const start = context.bookedAt.getTime();
    const finish = context.expectedDeliveryAt.getTime();
    const elapsed = this.now().getTime() - start;
    const progress =
      finish <= start
        ? 1
        : Math.max(0, Math.min(1, elapsed / (finish - start)));
    const pickup = context.pickup.coordinates;
    const dropoff = context.dropoff.coordinates;
    const location = {
      lat: pickup.lat + (dropoff.lat - pickup.lat) * progress,
      lng: pickup.lng + (dropoff.lng - pickup.lng) * progress,
    };
    const delivered = progress >= 1;

    return {
      providerStatus: delivered
        ? 'Completed'
        : progress < 0.15
          ? 'Assigned'
          : 'Active',
      delivered,
      failed: false,
      driver: {
        ...DEFAULT_MOCK_DRIVER,
        location,
        locationUpdatedAt: this.now(),
      },
    };
  }
}

type ShipBeeOrderResponse = {
  success?: boolean;
  data?: { id?: string; orderNo?: number; status?: string };
  message?: string;
};

type ShipBeeStatusResponse = {
  success?: boolean;
  data?: {
    orderId?: string;
    status?: string;
    driver?: {
      name?: string;
      phoneNumber?: string;
      profilePicture?: string;
      currentLocation?: DeliveryCoordinates;
    } | null;
  };
  message?: string;
};

/**
 * ShipBee's staging/production client. It mirrors its multipart bracket field
 * format, keeps the key server-side, and uses the Labees order id as the
 * deterministic client stop id for status reconciliation.
 */
export class ShipBeeDeliveryService implements DeliveryService {
  readonly provider = 'shipbee' as const;

  constructor(
    private readonly apiKey: string,
    private readonly baseUrl: string,
    private readonly now: () => Date = () => new Date()
  ) {}

  async book(input: DeliveryBookingRequest): Promise<DeliveryBooking> {
    const form = new FormData();
    form.append('serviceSubcategory', 'Personal - Quick');
    form.append('type', 'SINGLE_STOP');
    form.append(
      'vehicleType',
      process.env.SHIPBEE_VEHICLE_TYPE?.trim() || 'Motorcycle'
    );
    form.append(
      'pickUpDate',
      new Date(
        this.now().getTime() + this.resolvePickupLeadMinutes() * 60_000
      ).toISOString()
    );
    form.append('senderName', input.sender.name);
    form.append('senderPhoneNumber', input.sender.phone);
    if (input.sender.email) form.append('senderEmail', input.sender.email);
    form.append('payer', process.env.SHIPBEE_PAYER?.trim() || 'SENDER');
    form.append(
      'paymentMethod',
      process.env.SHIPBEE_PAYMENT_METHOD?.trim() || 'MONTHLY_BILL'
    );

    this.appendAddress(form, 'fromAddress', input.pickup);
    const stop = 'stops[0]';
    this.appendAddress(form, stop + '[toAddress]', input.dropoff);
    form.append(stop + '[receiverName]', input.receiver.name);
    form.append(stop + '[receiverPhoneNumber]', input.receiver.phone);
    if (input.receiver.email) {
      form.append(stop + '[receiverEmail]', input.receiver.email);
    }
    form.append(
      stop + '[itemType]',
      process.env.SHIPBEE_ITEM_TYPE?.trim() || 'Clothing & Accessories'
    );
    form.append(stop + '[sequence]', '1');
    form.append(stop + '[clientStopId]', input.clientStopId);
    form.append(
      stop + '[itemDescription]',
      (
        input.trackingId +
        ': ' +
        input.items.map(item => item.name + ' x' + item.quantity).join(', ')
      ).slice(0, 500)
    );
    form.append(stop + '[items]', JSON.stringify(input.items));
    // ShipBee exposes stop comments in its operations dashboard. Keep the
    // human-readable Labees tracking id there while clientStopId remains the
    // immutable local database id used for reconciliation.
    form.append(stop + '[comments]', 'Labees order ' + input.trackingId);
    // Labees collects the product payment itself. Do not set a positive goods
    // value or delivery fee, as ShipBee would then require stop-level collection.
    form.append(stop + '[totalPrice]', '0');
    form.append(stop + '[deliveryFee]', '0');

    const payload = await this.request<ShipBeeOrderResponse>('/api/orders', {
      method: 'POST',
      body: form,
    });
    const data = payload.data;
    if (!payload.success || !data?.id) {
      throw new DeliveryProviderError(
        payload.message || 'ShipBee did not return a booking id',
        'SHIPBEE_BOOKING_REJECTED'
      );
    }

    return {
      provider: this.provider,
      providerOrderId: data.id,
      providerOrderNo: data.orderNo,
      providerStatus: data.status || 'Confirmed',
      bookedAt: this.now(),
    };
  }

  async getStatus(
    context: DeliveryStatusContext
  ): Promise<DeliveryStatusUpdate> {
    // ShipBee's current Swagger contract defines orderId here as the
    // integration client's stop id, not the provider's order document id.
    const encoded = encodeURIComponent(context.clientStopId);
    const payload = await this.request<ShipBeeStatusResponse>(
      '/api/orders/view-order-status?orderId=' + encoded
    );
    const data = payload.data;
    if (!payload.success || !data?.status) {
      throw new DeliveryProviderError(
        payload.message || 'ShipBee did not return a delivery status',
        'SHIPBEE_STATUS_UNAVAILABLE'
      );
    }

    const normalized = data.status.trim().toLowerCase();
    const delivered = normalized === 'completed' || normalized === 'delivered';
    const failed = ['failed', 'canceled', 'cancelled'].includes(normalized);
    const driver = data.driver
      ? {
          name: data.driver.name,
          phone: data.driver.phoneNumber,
          profilePicture: data.driver.profilePicture,
          location: data.driver.currentLocation,
          locationUpdatedAt: this.now(),
        }
      : undefined;

    return {
      providerStatus: data.status,
      delivered,
      failed,
      driver,
    };
  }

  private appendAddress(
    form: FormData,
    prefix: string,
    address: DeliveryAddress
  ): void {
    const fields: Array<[string, string | undefined]> = [
      ['country', address.country],
      ['city', address.city],
      ['district', address.district],
      ['street', address.street],
      ['buildingNumber', address.buildingNumber],
      ['floor', address.floor],
      ['apartmentNumber', address.apartmentNumber],
      ['zone', address.zone],
      ['landmarks', address.landmarks],
      ['label', address.label],
      ['coordinates', address.coordinates.lat + ',' + address.coordinates.lng],
    ];
    for (const [key, value] of fields) {
      if (value) form.append(prefix + '[' + key + ']', value);
    }
  }

  private resolvePickupLeadMinutes(): number {
    const parsed = Number(process.env.SHIPBEE_PICKUP_LEAD_MINUTES);
    return Number.isFinite(parsed) && parsed >= 0 ? parsed : 5;
  }

  private async request<T>(path: string, init: RequestInit = {}): Promise<T> {
    const controller = new AbortController();
    const timeout = setTimeout(() => controller.abort(), 15_000);
    try {
      const response = await fetch(this.baseUrl + path, {
        ...init,
        headers: { 'x-api-key': this.apiKey, ...(init.headers || {}) },
        signal: controller.signal,
      });
      const payload = (await response.json().catch(() => ({}))) as T & {
        message?: string;
      };
      if (!response.ok) {
        throw new DeliveryProviderError(
          payload.message ||
            'ShipBee request failed with HTTP ' + response.status,
          response.status === 404 ? 'SHIPBEE_NOT_FOUND' : 'SHIPBEE_HTTP_ERROR',
          response.status >= 500
        );
      }
      return payload;
    } catch (error) {
      if (error instanceof DeliveryProviderError) throw error;
      const ambiguous =
        error instanceof Error &&
        (error.name === 'AbortError' || error.message.includes('fetch'));
      throw new DeliveryProviderError(
        'ShipBee request could not be confirmed',
        'SHIPBEE_NETWORK_ERROR',
        ambiguous
      );
    } finally {
      clearTimeout(timeout);
    }
  }
}
