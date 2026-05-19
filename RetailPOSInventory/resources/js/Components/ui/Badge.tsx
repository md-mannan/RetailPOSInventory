import { cn } from '@/lib/cn';
import type { BadgeVariant } from '@/Components/ui/types';
import { HTMLAttributes } from 'react';

const variantClass: Record<BadgeVariant, string> = {
    primary: 'badge-primary',
    secondary: 'badge-secondary',
    accent: 'badge-accent',
    info: 'badge-info',
    success: 'badge-success',
    warning: 'badge-warning',
    error: 'badge-error',
};

export default function Badge({
    variant = 'primary',
    soft = false,
    className = '',
    children,
    ...props
}: HTMLAttributes<HTMLSpanElement> & {
    variant?: BadgeVariant;
    soft?: boolean;
}) {
    return (
        <span
            {...props}
            className={cn(
                'badge',
                variantClass[variant],
                soft && 'badge-soft',
                className,
            )}
        >
            {children}
        </span>
    );
}
