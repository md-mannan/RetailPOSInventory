import { cn } from '@/lib/cn';
import { PropsWithChildren, ReactNode } from 'react';

export default function FilterBar({
    search,
    filters,
    actions,
    className = '',
}: PropsWithChildren<{
    search?: ReactNode;
    filters?: ReactNode;
    actions?: ReactNode;
    className?: string;
}>) {
    return (
        <div
            className={cn(
                'flex flex-col gap-3 rounded-box border border-base-200 bg-base-100 p-4 lg:flex-row lg:items-end lg:justify-between',
                className,
            )}
        >
            <div className="flex min-w-0 flex-1 flex-col gap-3 sm:flex-row sm:flex-wrap sm:items-end">
                {search ? (
                    <div className="w-full min-w-[12rem] sm:max-w-xs">{search}</div>
                ) : null}
                {filters}
            </div>
            {actions ? (
                <div className="flex shrink-0 flex-wrap items-center gap-2">
                    {actions}
                </div>
            ) : null}
        </div>
    );
}
