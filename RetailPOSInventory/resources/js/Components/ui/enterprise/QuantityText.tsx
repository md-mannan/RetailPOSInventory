import { formatQuantity } from '@/lib/format';
import { cn } from '@/lib/cn';

export default function QuantityText({
    value,
    unit,
    decimals = 0,
    locale,
    className = '',
}: {
    value: number;
    unit?: string;
    decimals?: number;
    locale?: string;
    className?: string;
}) {
    return (
        <span className={cn('font-mono tabular-nums', className)}>
            {formatQuantity(value, decimals, locale)}
            {unit ? <span className="ms-1 text-base-content/60">{unit}</span> : null}
        </span>
    );
}
