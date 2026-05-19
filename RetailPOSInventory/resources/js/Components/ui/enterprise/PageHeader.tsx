import Breadcrumb, { type BreadcrumbItem } from '@/Components/ui/Breadcrumb';
import { cn } from '@/lib/cn';
import { PropsWithChildren, ReactNode } from 'react';

export default function PageHeader({
    title,
    description,
    breadcrumbs,
    actions,
    className = '',
}: PropsWithChildren<{
    title: string;
    description?: string;
    breadcrumbs?: BreadcrumbItem[];
    actions?: ReactNode;
    className?: string;
}>) {
    return (
        <header
            className={cn(
                'mb-6 flex flex-col gap-4 border-b border-enterprise-border pb-4 sm:flex-row sm:items-start sm:justify-between',
                className,
            )}
        >
            <div className="min-w-0 flex-1 space-y-2">
                {breadcrumbs?.length ? <Breadcrumb items={breadcrumbs} /> : null}
                <div>
                    <h1 className="text-xl font-semibold text-base-content sm:text-2xl">
                        {title}
                    </h1>
                    {description ? (
                        <p className="mt-1 text-sm text-base-content/70">
                            {description}
                        </p>
                    ) : null}
                </div>
            </div>
            {actions ? (
                <div className="flex shrink-0 flex-wrap items-center gap-2">
                    {actions}
                </div>
            ) : null}
        </header>
    );
}
