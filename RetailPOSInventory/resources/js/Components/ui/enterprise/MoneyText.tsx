import { formatMoney } from '@/lib/format';
import { cn } from '@/lib/cn';

export default function MoneyText({
    amount,
    currency = 'USD',
    locale,
    className = '',
    negative = false,
}: {
    amount: number;
    currency?: string;
    locale?: string;
    className?: string;
    negative?: boolean;
}) {
    const formatted = formatMoney(Math.abs(amount), currency, locale);

    return (
        <span
            className={cn(
                'font-mono tabular-nums',
                negative || amount < 0 ? 'text-error' : 'text-base-content',
                className,
            )}
        >
            {amount < 0 ? `−${formatted}` : formatted}
        </span>
    );
}
