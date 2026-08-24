import { OrderModel } from '@/entities/order.entity';
import { logError, logInfo } from '@/lib/logger';
import { orderService } from '@/orders/order.service';
import { OrderStatus } from '@/shared/constants/orders';
import {
  DeliveryService,
  MockDeliveryService,
  ShipBeeDeliveryService,
} from './delivery.service';

const DEFAULT_MOCK_DELAY_MS = 10_000;
const DEFAULT_MOCK_POLL_INTERVAL_MS = 1_000;
const DEFAULT_SHIPBEE_POLL_INTERVAL_MS = 60_000;

function resolvePositiveMs(name: string, fallback: number): number {
  const parsed = Number(process.env[name]);
  return Number.isFinite(parsed) && parsed > 0 ? parsed : fallback;
}

function resolveMockDelayMs(): number {
  const parsed = Number(process.env.MOCK_DELIVERY_DELAY_MS);
  return Number.isFinite(parsed) && parsed >= 0
    ? parsed
    : DEFAULT_MOCK_DELAY_MS;
}

function isShipBeeMode(): boolean {
  return (
    process.env.SHIPBEE_MODE === 'staging' ||
    process.env.SHIPBEE_MODE === 'real'
  );
}

function createDeliveryService(): DeliveryService {
  if (isShipBeeMode()) {
    const apiKey = process.env.SHIPBEE_API_KEY?.trim();
    if (!apiKey) {
      throw new Error(
        'SHIPBEE_API_KEY is required when SHIPBEE_MODE is staging or real'
      );
    }
    const defaultUrl =
      process.env.SHIPBEE_MODE === 'staging'
        ? 'https://api.staging.shipbee.io'
        : 'https://api.shipbee.io';
    return new ShipBeeDeliveryService(
      apiKey,
      (process.env.SHIPBEE_BASE_URL?.trim() || defaultUrl).replace(/\/$/, '')
    );
  }

  return new MockDeliveryService(resolveMockDelayMs());
}

export const deliveryService: DeliveryService = createDeliveryService();

let monitor: ReturnType<typeof setInterval> | undefined;
let monitoring = false;

/**
 * Poll active deliveries from persisted state. The mock runs frequently so its
 * deterministic 10s demo completes on time; ShipBee defaults to a conservative
 * one-minute cadence to stay below its published pilot rate limit.
 */
export function startDeliveryMonitor(): void {
  if (monitor) return;
  const intervalMs =
    deliveryService.provider === 'mock'
      ? resolvePositiveMs(
          'MOCK_DELIVERY_POLL_INTERVAL_MS',
          DEFAULT_MOCK_POLL_INTERVAL_MS
        )
      : resolvePositiveMs(
          'SHIPBEE_POLL_INTERVAL_MS',
          DEFAULT_SHIPBEE_POLL_INTERVAL_MS
        );

  const poll = () => {
    void pollActiveDeliveries();
  };
  poll();
  monitor = setInterval(poll, intervalMs);
  if (typeof monitor.unref === 'function') monitor.unref();
  logInfo('[Delivery] monitor started', {
    provider: deliveryService.provider,
    intervalMs,
  });
}

export function stopDeliveryMonitor(): void {
  if (!monitor) return;
  clearInterval(monitor);
  monitor = undefined;
  logInfo('[Delivery] monitor stopped');
}

export async function pollActiveDeliveries(): Promise<void> {
  if (monitoring) return;
  monitoring = true;
  try {
    const activeOrders = await OrderModel.find({
      status: OrderStatus.OUT_FOR_DELIVERY,
      'delivery.bookingStatus': 'booked',
    })
      .select({ _id: 1 })
      .lean<Array<{ _id: { toString(): string } }>>();

    for (const order of activeOrders) {
      try {
        await orderService.refreshDeliveryStatus(order._id.toString());
      } catch (error) {
        logError(error instanceof Error ? error : new Error(String(error)), {
          orderId: order._id.toString(),
          context: 'Delivery.poll',
        });
      }
    }
  } finally {
    monitoring = false;
  }
}
