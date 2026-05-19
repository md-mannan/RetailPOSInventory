import { cn } from '@/lib/cn';
import type { AlertVariant } from '@/Components/ui/types';
import { HTMLAttributes, PropsWithChildren } from 'react';

const variantClass: Record<AlertVariant, string> = {
    info: 'alert-info',
    success: 'alert-success',
    warning: 'alert-warning',
    error: 'alert-error',
};

export default function Alert({
    variant = 'info',
    title,
    className = '',
    children,
    onDismiss,
    ...props
}: PropsWithChildren<
    HTMLAttributes<HTMLDivElement> & {
        variant?: AlertVariant;
        title?: string;
        onDismiss?: () => void;
    }
>) {
    return (
        <div
            role="alert"
            className={cn('alert', variantClass[variant], className)}
            {...props}
        >
            <div className="flex min-w-0 flex-1 flex-col gap-0.5">
                {title ? <span className="font-semibold">{title}</span> : null}
                {children ? (
                    <span className="text-sm opacity-90">{children}</span>
                ) : null}
            </div>
            {onDismiss ? (
                <button
                    type="button"
                    className="btn btn-ghost btn-xs btn-circle"
                    aria-label="Dismiss"
                    onClick={onDismiss}
                >
                    ×
                </button>
            ) : null}
        </div>
    );
}
