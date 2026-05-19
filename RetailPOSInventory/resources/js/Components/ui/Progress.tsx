import { cn } from '@/lib/cn';
import { HTMLAttributes } from 'react';

export default function Progress({
    value,
    max = 100,
    className = '',
    showLabel = false,
    ...props
}: Omit<HTMLAttributes<HTMLProgressElement>, 'value' | 'max'> & {
    value: number;
    max?: number;
    showLabel?: boolean;
}) {
    const percent = Math.min(100, Math.round((value / max) * 100));

    return (
        <div className={cn('flex flex-col gap-1', className)}>
            {showLabel ? (
                <span className="text-xs text-base-content/70">{percent}%</span>
            ) : null}
            <progress
                className="progress progress-primary w-full"
                value={value}
                max={max}
                {...props}
            />
        </div>
    );
}
