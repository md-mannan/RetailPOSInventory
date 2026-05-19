import { cn } from '@/lib/cn';

export default function Loading({
    size = 'md',
    className = '',
    label = 'Loading',
}: {
    size?: 'xs' | 'sm' | 'md' | 'lg';
    className?: string;
    label?: string;
}) {
    const sizeClass = {
        xs: 'loading-xs',
        sm: 'loading-sm',
        md: 'loading-md',
        lg: 'loading-lg',
    }[size];

    return (
        <span
            className={cn('loading loading-spinner text-primary', sizeClass, className)}
            role="status"
            aria-label={label}
        />
    );
}
