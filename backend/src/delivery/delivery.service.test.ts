import assert from 'node:assert/strict';
import { afterEach, test } from 'node:test';
import {
  DeliveryBookingRequest,
  MockDeliveryService,
  ShipBeeDeliveryService,
} from './delivery.service';

const bookingRequest: DeliveryBookingRequest = {
  orderId: 'order-1',
  trackingId: 'ORD-1',
  clientStopId: 'client-stop-1',
  pickup: {
    country: 'Qatar',
    city: 'Doha',
    street: 'Pickup St',
    coordinates: { lat: 25.2, lng: 51.4 },
  },
  dropoff: {
    country: 'Qatar',
    city: 'Doha',
    street: 'Dropoff St',
    coordinates: { lat: 25.4, lng: 51.6 },
  },
  sender: { name: 'Vendor', phone: '+97450000000' },
  receiver: { name: 'Customer', phone: '+97450000001' },
  items: [{ name: 'Dress', quantity: 1, price: 100 }],
};

afterEach(() => {
  global.fetch = originalFetch;
});

const originalFetch = global.fetch;

test('mock delivery interpolates driver location and completes at expected time', async () => {
  let now = new Date('2026-07-15T00:00:00.000Z');
  const service = new MockDeliveryService(10_000, () => now);

  const booking = await service.book(bookingRequest);
  assert.equal(booking.provider, 'mock');
  assert.equal(booking.providerStatus, 'Assigned');
  assert.deepEqual(booking.driver?.location, bookingRequest.pickup.coordinates);

  now = new Date('2026-07-15T00:00:05.000Z');
  const halfway = await service.getStatus({
    clientStopId: bookingRequest.clientStopId,
    bookedAt: booking.bookedAt,
    expectedDeliveryAt: booking.expectedDeliveryAt,
    pickup: bookingRequest.pickup,
    dropoff: bookingRequest.dropoff,
  });

  assert.equal(halfway.delivered, false);
  assert.equal(halfway.providerStatus, 'Active');
  assert.equal(halfway.driver?.location?.lat, 25.299999999999997);
  assert.equal(halfway.driver?.location?.lng, 51.5);

  now = new Date('2026-07-15T00:00:10.000Z');
  const complete = await service.getStatus({
    clientStopId: bookingRequest.clientStopId,
    bookedAt: booking.bookedAt,
    expectedDeliveryAt: booking.expectedDeliveryAt,
    pickup: bookingRequest.pickup,
    dropoff: bookingRequest.dropoff,
  });

  assert.equal(complete.delivered, true);
  assert.equal(complete.providerStatus, 'Completed');
  assert.deepEqual(
    complete.driver?.location,
    bookingRequest.dropoff.coordinates
  );
});

test('ShipBee status polling uses the documented client stop id', async () => {
  const calls: string[] = [];
  global.fetch = (async (url: string | URL | Request) => {
    calls.push(String(url));
    return new Response(
      JSON.stringify({
        success: true,
        data: {
          status: 'Completed',
          driver: {
            name: 'ShipBee Driver',
            phoneNumber: '+97455512345',
            currentLocation: { lat: 25.3, lng: 51.5 },
          },
        },
      }),
      { status: 200, headers: { 'content-type': 'application/json' } }
    );
  }) as typeof fetch;

  const service = new ShipBeeDeliveryService(
    'test-key',
    'https://api.staging.shipbee.io',
    () => new Date('2026-07-15T00:00:00.000Z')
  );

  const status = await service.getStatus({
    clientStopId: 'local-order-id',
    providerOrderId: 'shipbee-order-id',
  });

  assert.equal(status.delivered, true);
  assert.equal(status.driver?.name, 'ShipBee Driver');
  assert.equal(
    calls[0],
    'https://api.staging.shipbee.io/api/orders/view-order-status?orderId=local-order-id'
  );
});

test('ShipBee booking sends the complete operational dashboard payload', async () => {
  let submitted: FormData | undefined;
  global.fetch = (async (_url: string | URL | Request, init?: RequestInit) => {
    assert.equal(init?.method, 'POST');
    assert.ok(init?.body instanceof FormData);
    submitted = init.body;
    return new Response(
      JSON.stringify({
        success: true,
        data: { id: 'shipbee-1', orderNo: 875, status: 'Pending' },
      }),
      { status: 201, headers: { 'content-type': 'application/json' } }
    );
  }) as typeof fetch;

  const service = new ShipBeeDeliveryService(
    'test-key',
    'https://api.staging.shipbee.io',
    () => new Date('2026-07-15T00:00:00.000Z')
  );
  const result = await service.book({
    ...bookingRequest,
    trackingId: 'LB-2026-001',
    pickup: {
      country: 'Qatar',
      city: 'Doha',
      district: 'West Bay',
      street: 'Corniche Street',
      buildingNumber: '12',
      floor: '3',
      apartmentNumber: '301',
      zone: '61',
      landmarks: 'Near City Center',
      label: 'Vendor pickup',
      coordinates: { lat: 25.32, lng: 51.53 },
    },
    dropoff: {
      country: 'Qatar',
      city: 'Al Rayyan',
      district: 'Rawdat Al Jahhaniya',
      street: 'Mall of Qatar entrance 2',
      buildingNumber: '5',
      floor: '1',
      apartmentNumber: 'Door 9',
      zone: '51',
      landmarks: 'Customer will meet the driver',
      label: 'Gift recipient',
      coordinates: { lat: 25.33, lng: 51.35 },
    },
    sender: {
      name: 'Pronto Vendor',
      phone: '+97450000000',
      email: 'vendor@example.com',
    },
    receiver: {
      name: 'Gift Recipient',
      phone: '+97450000001',
      email: 'recipient@example.com',
    },
    items: [
      { name: 'Abaya (M / Black)', quantity: 2, price: 350 },
      { name: 'Scarf', quantity: 1, price: 80 },
    ],
  });

  assert.equal(result.providerOrderId, 'shipbee-1');
  assert.equal(result.providerOrderNo, 875);
  assert.ok(submitted);
  const field = (name: string) => submitted!.get(name);
  assert.equal(field('senderName'), 'Pronto Vendor');
  assert.equal(field('senderPhoneNumber'), '+97450000000');
  assert.equal(field('senderEmail'), 'vendor@example.com');
  assert.equal(field('fromAddress[district]'), 'West Bay');
  assert.equal(field('fromAddress[buildingNumber]'), '12');
  assert.equal(field('fromAddress[coordinates]'), '25.32,51.53');
  assert.equal(field('stops[0][toAddress][district]'), 'Rawdat Al Jahhaniya');
  assert.equal(field('stops[0][toAddress][apartmentNumber]'), 'Door 9');
  assert.equal(field('stops[0][toAddress][zone]'), '51');
  assert.equal(field('stops[0][toAddress][label]'), 'Gift recipient');
  assert.equal(field('stops[0][toAddress][coordinates]'), '25.33,51.35');
  assert.equal(field('stops[0][receiverName]'), 'Gift Recipient');
  assert.equal(field('stops[0][receiverPhoneNumber]'), '+97450000001');
  assert.equal(field('stops[0][receiverEmail]'), 'recipient@example.com');
  assert.equal(field('stops[0][clientStopId]'), 'client-stop-1');
  assert.equal(field('stops[0][comments]'), 'Labees order LB-2026-001');
  assert.equal(
    field('stops[0][itemDescription]'),
    'LB-2026-001: Abaya (M / Black) x2, Scarf x1'
  );
  assert.deepEqual(JSON.parse(String(field('stops[0][items]'))), [
    { name: 'Abaya (M / Black)', quantity: 2, price: 350 },
    { name: 'Scarf', quantity: 1, price: 80 },
  ]);
});
