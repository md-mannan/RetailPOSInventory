import { cn } from '@/lib/cn';
import { HTMLAttributes, PropsWithChildren } from 'react';

export function Stat({
    className = '',
    children,
    ...props
}: PropsWithChildren<HTMLAttributes<HTMLDivElement>>) {
    return (
        <div className={cn('stats shadow-sm', className)} {...props}>
            {children}
        </div>
    );
}

export function StatItem({
    title,
    value,
    description,
    className = '',
}: {
    title: string;
    value: string | number;
    description?: string;
    className?: string;
}) {
    return (
        <div className={cn('stat', className)}>
            <div className="stat-title">{title}</div>
            <div className="stat-value text-primary">{value}</div>
            {description ? (
                <div className="stat-desc">{description}</div>
            ) : null}
        </div>
    );
}
