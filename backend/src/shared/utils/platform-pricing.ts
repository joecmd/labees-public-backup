export type PlatformPricingSettings = {
  shippingFee: number;
  freeShipping?: boolean;
};

export type PlatformPriceQuote = {
  subtotal: number;
  shippingCost: number;
  total: number;
};

const money = (value: number) => Number(value.toFixed(2));

export function calculatePlatformPrice(
  subtotal: number,
  settings: PlatformPricingSettings
): PlatformPriceQuote {
  const normalizedSubtotal = money(Math.max(0, subtotal));
  const shippingCost = money(
    settings.freeShipping ? 0 : Math.max(0, settings.shippingFee)
  );

  return {
    subtotal: normalizedSubtotal,
    shippingCost,
    total: money(normalizedSubtotal + shippingCost),
  };
}
