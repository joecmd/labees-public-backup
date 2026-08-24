export type SettlementOrderValues = {
  subtotal: number;
  commissionRate?: number;
  commissionAmount?: number;
  vendorPayout?: number;
};

export const roundMoney = (value: number) => Number(value.toFixed(2));

export function calculateSettlementValues(
  orders: SettlementOrderValues[],
  refundDeduction: number
) {
  const grossSales = roundMoney(
    orders.reduce((sum, order) => sum + (order.subtotal || 0), 0)
  );
  const commissionAmount = roundMoney(
    orders.reduce(
      (sum, order) =>
        sum +
        (order.commissionAmount ??
          order.subtotal * (order.commissionRate ?? 0)),
      0
    )
  );
  const basePayout = roundMoney(
    orders.reduce(
      (sum, order) =>
        sum +
        (order.vendorPayout ??
          order.subtotal - order.subtotal * (order.commissionRate ?? 0)),
      0
    )
  );
  return {
    grossSales,
    commissionAmount,
    refundDeduction: roundMoney(refundDeduction),
    amountDue: roundMoney(Math.max(0, basePayout - refundDeduction)),
  };
}

export function settlementMonthRange(month: string) {
  const [year, monthNumber] = month.split('-').map(Number);
  return {
    start: new Date(Date.UTC(year, monthNumber - 1, 1)),
    end: new Date(Date.UTC(year, monthNumber, 1)),
  };
}
