import {
  DASHBOARD_DEFAULT_TIMEZONE,
  DASHBOARD_STATUS_ORDER,
  DashboardPeriod,
  DashboardPeriodType,
  DashboardStatusByOrderStatus,
  DashboardStatusType,
} from '@/shared/constants/dashboard';
import { OrderStatusType } from '@/shared/constants/orders';

const ONE_DAY_IN_MS = 24 * 60 * 60 * 1000;

export type DateRange = {
  startDate: Date;
  endDate: Date;
};

type DateParts = {
  year: number;
  month: number;
  day: number;
};

type DateValue = Date | string;

const riyadhDateFormatter = new Intl.DateTimeFormat('en-CA', {
  timeZone: DASHBOARD_DEFAULT_TIMEZONE,
  year: 'numeric',
  month: '2-digit',
  day: '2-digit',
});

function toDateParts(value: DateValue): DateParts {
  const date = value instanceof Date ? value : new Date(value);
  const parts = riyadhDateFormatter.formatToParts(date);

  const year = Number(parts.find(part => part.type === 'year')?.value);
  const month = Number(parts.find(part => part.type === 'month')?.value);
  const day = Number(parts.find(part => part.type === 'day')?.value);

  return { year, month, day };
}

function toUtcDateFromRiyadhParts(parts: DateParts): Date {
  return new Date(Date.UTC(parts.year, parts.month - 1, parts.day));
}

function formatDateKey(parts: DateParts): string {
  const month = String(parts.month).padStart(2, '0');
  const day = String(parts.day).padStart(2, '0');
  return `${parts.year}-${month}-${day}`;
}

function addDays(parts: DateParts, days: number): DateParts {
  const baseDate = toUtcDateFromRiyadhParts(parts);
  const nextDate = new Date(baseDate.getTime() + days * ONE_DAY_IN_MS);

  return {
    year: nextDate.getUTCFullYear(),
    month: nextDate.getUTCMonth() + 1,
    day: nextDate.getUTCDate(),
  };
}

function startOfWeekSunday(parts: DateParts): DateParts {
  const date = toUtcDateFromRiyadhParts(parts);
  const dayOfWeek = date.getUTCDay();
  return addDays(parts, -dayOfWeek);
}

function startOfMonth(parts: DateParts): DateParts {
  return {
    year: parts.year,
    month: parts.month,
    day: 1,
  };
}

function compareDateParts(a: DateParts, b: DateParts): number {
  const aDate = toUtcDateFromRiyadhParts(a).getTime();
  const bDate = toUtcDateFromRiyadhParts(b).getTime();
  return aDate - bDate;
}

function toDateFromDateParts(parts: DateParts): Date {
  return new Date(`${formatDateKey(parts)}T00:00:00.000Z`);
}

function toEndDateFromDateParts(parts: DateParts): Date {
  return new Date(`${formatDateKey(parts)}T23:59:59.999Z`);
}

export function getDateRangeForPeriod(
  period: DashboardPeriodType,
  now: Date = new Date()
): DateRange {
  const nowParts = toDateParts(now);

  if (period === DashboardPeriod.DAILY) {
    const start = addDays(nowParts, -29);
    return {
      startDate: toDateFromDateParts(start),
      endDate: toEndDateFromDateParts(nowParts),
    };
  }

  if (period === DashboardPeriod.WEEKLY) {
    const currentWeekStart = startOfWeekSunday(nowParts);
    const start = addDays(currentWeekStart, -11 * 7);
    const end = addDays(currentWeekStart, 6);

    return {
      startDate: toDateFromDateParts(start),
      endDate: toEndDateFromDateParts(end),
    };
  }

  const currentMonthStart = startOfMonth(nowParts);
  const start = {
    year: currentMonthStart.year,
    month: currentMonthStart.month - 11,
    day: 1,
  };

  const normalizedStart = toUtcDateFromRiyadhParts(start);
  const startParts = {
    year: normalizedStart.getUTCFullYear(),
    month: normalizedStart.getUTCMonth() + 1,
    day: 1,
  };

  const nextMonthStart = {
    year: nowParts.month === 12 ? nowParts.year + 1 : nowParts.year,
    month: nowParts.month === 12 ? 1 : nowParts.month + 1,
    day: 1,
  };

  const endDate = new Date(
    toUtcDateFromRiyadhParts(nextMonthStart).getTime() - 1
  );

  return {
    startDate: toDateFromDateParts(startParts),
    endDate,
  };
}

/**
 * Range covering a single calendar month [YYYY-MM-01 00:00, last-ms of month].
 * Used for the dashboard STAT CARDS (Shopify-style: current month by default,
 * or a picked month). The sales chart keeps using getDateRangeForPeriod (12mo).
 */
export function getMonthRange(year: number, month: number): DateRange {
  const startDate = toDateFromDateParts({ year, month, day: 1 });
  const nextMonthStart = {
    year: month === 12 ? year + 1 : year,
    month: month === 12 ? 1 : month + 1,
    day: 1,
  };
  const endDate = new Date(
    toUtcDateFromRiyadhParts(nextMonthStart).getTime() - 1
  );
  return { startDate, endDate };
}

/** The current calendar month's range (default window for the stat cards). */
export function getCurrentMonthRange(now: Date = new Date()): DateRange {
  const parts = toDateParts(now);
  return getMonthRange(parts.year, parts.month);
}

/**
 * Parse a `YYYY-MM` string into a month range, falling back to the current
 * month when absent/invalid. Returns the resolved `month` key for echoing back.
 */
export function resolveMonthRange(
  month?: string,
  now: Date = new Date()
): { range: DateRange; month: string } {
  if (month && /^\d{4}-(0[1-9]|1[0-2])$/.test(month)) {
    const [y, m] = month.split('-').map(Number);
    return { range: getMonthRange(y, m), month };
  }
  const parts = toDateParts(now);
  return {
    range: getMonthRange(parts.year, parts.month),
    month: `${parts.year}-${String(parts.month).padStart(2, '0')}`,
  };
}

function toWeeklyKey(parts: DateParts): string {
  const weekStart = startOfWeekSunday(parts);
  return formatDateKey(weekStart);
}

function toMonthlyKey(parts: DateParts): string {
  const month = String(parts.month).padStart(2, '0');
  return `${parts.year}-${month}`;
}

function buildDailyKeys(startDate: Date, endDate: Date): string[] {
  const keys: string[] = [];
  let current = toDateParts(startDate);
  const end = toDateParts(endDate);

  while (compareDateParts(current, end) <= 0) {
    keys.push(formatDateKey(current));
    current = addDays(current, 1);
  }

  return keys;
}

function buildWeeklyKeys(startDate: Date, endDate: Date): string[] {
  const keys: string[] = [];
  let current = startOfWeekSunday(toDateParts(startDate));
  const end = startOfWeekSunday(toDateParts(endDate));

  while (compareDateParts(current, end) <= 0) {
    keys.push(formatDateKey(current));
    current = addDays(current, 7);
  }

  return keys;
}

function buildMonthlyKeys(startDate: Date, endDate: Date): string[] {
  const keys: string[] = [];
  let current = startOfMonth(toDateParts(startDate));
  const end = startOfMonth(toDateParts(endDate));

  while (compareDateParts(current, end) <= 0) {
    keys.push(toMonthlyKey(current));

    const normalized = toUtcDateFromRiyadhParts({
      year: current.year,
      month: current.month + 1,
      day: 1,
    });

    current = {
      year: normalized.getUTCFullYear(),
      month: normalized.getUTCMonth() + 1,
      day: 1,
    };
  }

  return keys;
}

export function getChartKeysForPeriod(
  period: DashboardPeriodType,
  startDate: Date,
  endDate: Date
): string[] {
  if (period === DashboardPeriod.DAILY) {
    return buildDailyKeys(startDate, endDate);
  }

  if (period === DashboardPeriod.WEEKLY) {
    return buildWeeklyKeys(startDate, endDate);
  }

  return buildMonthlyKeys(startDate, endDate);
}

export function getBucketKey(
  value: DateValue,
  period: DashboardPeriodType
): string {
  const parts = toDateParts(value);

  if (period === DashboardPeriod.DAILY) {
    return formatDateKey(parts);
  }

  if (period === DashboardPeriod.WEEKLY) {
    return toWeeklyKey(parts);
  }

  return toMonthlyKey(parts);
}

export function initializeStatusBreakdown(): Record<
  DashboardStatusType,
  number
> {
  return DASHBOARD_STATUS_ORDER.reduce<Record<DashboardStatusType, number>>(
    (acc, status) => {
      acc[status] = 0;
      return acc;
    },
    {
      pending: 0,
      preparing: 0,
      outForDelivery: 0,
      delivered: 0,
      cancelled: 0,
    }
  );
}

export function mapOrderStatusToDashboardStatus(
  orderStatus: OrderStatusType
): DashboardStatusType {
  return DashboardStatusByOrderStatus[orderStatus];
}

export function createEmptyChartMap(
  keys: string[]
): Record<string, { sales: number; orderCount: number }> {
  return keys.reduce<Record<string, { sales: number; orderCount: number }>>(
    (acc, key) => {
      acc[key] = { sales: 0, orderCount: 0 };
      return acc;
    },
    {}
  );
}
