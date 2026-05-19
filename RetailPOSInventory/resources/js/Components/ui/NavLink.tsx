import { cn } from '@/lib/cn';
import { InertiaLinkProps, Link } from '@inertiajs/react';

export default function NavLink({
    active = false,
    className = '',
    children,
    ...props
}: InertiaLinkProps & { active: boolean }) {
    return (
        <Link
            {...props}
            className={cn(
                'inline-flex items-center border-b-2 px-1 pt-1 text-sm font-medium leading-5 transition duration-150 ease-in-out focus:outline-none',
                active
                    ? 'border-primary text-base-content focus:border-primary'
                    : 'border-transparent text-base-content/70 hover:border-primary/30 hover:text-base-content focus:border-primary/30',
                className,
            )}
        >
            {children}
        </Link>
    );
}

export function ResponsiveNavLink({
    active = false,
    className = '',
    children,
    ...props
}: InertiaLinkProps & { active: boolean }) {
    return (
        <Link
            {...props}
            className={cn(
                'block w-full border-s-4 py-2 pe-4 ps-3 text-start text-base font-medium transition duration-150 ease-in-out focus:outline-none',
                active
                    ? 'border-primary bg-primary/10 text-primary focus:border-primary focus:bg-primary/10'
                    : 'border-transparent text-base-content/70 hover:border-primary/30 hover:bg-primary/5 hover:text-base-content focus:border-primary/30 focus:bg-primary/5',
                className,
            )}
        >
            {children}
        </Link>
    );
}
