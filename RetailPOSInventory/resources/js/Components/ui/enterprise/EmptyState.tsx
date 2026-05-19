import Button from '@/Components/ui/Button';
import { cn } from '@/lib/cn';
import { ReactNode } from 'react';

export default function EmptyState({
    title,
    description,
    icon,
    actionLabel,
    onAction,
    className = '',
}: {
    title: string;
    description?: string;
    icon?: ReactNode;
    actionLabel?: string;
    onAction?: () => void;
    className?: string;
}) {
    return (
        <div
            className={cn(
                'flex flex-col items-center justify-center rounded-box border border-dashed border-base-300 bg-base-100 px-6 py-12 text-center',
                className,
            )}
        >
            {icon ? <div className="mb-4 text-primary opacity-80">{icon}</div> : null}
            <h3 className="text-base font-semibold text-base-content">{title}</h3>
            {description ? (
                <p className="mt-2 max-w-md text-sm text-base-content/70">
                    {description}
                </p>
            ) : null}
            {actionLabel && onAction ? (
                <Button className="mt-6" onClick={onAction}>
                    {actionLabel}
                </Button>
            ) : null}
        </div>
    );
}
