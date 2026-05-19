const defaultMoneyLocale = 'en-US';

export function formatMoney(
    value: number,
    currency = 'USD',
    locale = defaultMoneyLocale,
): string {
    return new Intl.NumberFormat(locale, {
        style: 'currency',
        currency,
        minimumFractionDigits: 2,
        maximumFractionDigits: 2,
    }).format(value);
}

export function formatQuantity(
    value: number,
    decimals = 0,
    locale = defaultMoneyLocale,
): string {
    return new Intl.NumberFormat(locale, {
        minimumFractionDigits: decimals,
        maximumFractionDigits: decimals,
    }).format(value);
}

export function formatDate(
    value: string | Date,
    locale = defaultMoneyLocale,
    options: Intl.DateTimeFormatOptions = {
        year: 'numeric',
        month: 'short',
        day: 'numeric',
    },
): string {
    const date = typeof value === 'string' ? new Date(value) : value;
    return new Intl.DateTimeFormat(locale, options).format(date);
}
