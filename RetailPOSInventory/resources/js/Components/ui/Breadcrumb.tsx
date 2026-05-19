import { cn } from '@/lib/cn';
import { Link } from '@inertiajs/react';

export type BreadcrumbItem = {
    label: string;
    href?: string;
};

export default function Breadcrumb({
    items,
    className = '',
}: {
    items: BreadcrumbItem[];
    className?: string;
}) {
    return (
        <nav className={cn('breadcrumbs text-sm', className)} aria-label="Breadcrumb">
            <ul>
                {items.map((item, index) => {
                    const isLast = index === items.length - 1;
                    return (
                        <li key={`${item.label}-${index}`}>
                            {item.href && !isLast ? (
                                <Link href={item.href}>{item.label}</Link>
                            ) : (
                                <span
                                    className={cn(
                                        isLast && 'font-semibold text-base-content',
                                    )}
                                >
                                    {item.label}
                                </span>
                            )}
                        </li>
                    );
                })}
            </ul>
        </nav>
    );
}
