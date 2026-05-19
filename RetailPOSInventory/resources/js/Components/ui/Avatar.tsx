import { cn } from '@/lib/cn';
import { HTMLAttributes } from 'react';

export default function Avatar({
    initials,
    src,
    alt = '',
    size = 'md',
    className = '',
    ...props
}: HTMLAttributes<HTMLDivElement> & {
    initials?: string;
    src?: string;
    alt?: string;
    size?: 'xs' | 'sm' | 'md' | 'lg';
}) {
    const sizeClass = {
        xs: 'size-6 text-xs',
        sm: 'size-8 text-xs',
        md: 'size-10 text-sm',
        lg: 'size-12 text-base',
    }[size];

    return (
        <div className={cn('avatar', className)} {...props}>
            <div
                className={cn(
                    'rounded-full bg-primary text-primary-content',
                    sizeClass,
                )}
            >
                {src ? (
                    <img
                        src={src}
                        alt={alt}
                        className="size-full rounded-full object-cover"
                    />
                ) : (
                    <span className="flex size-full items-center justify-center font-semibold uppercase">
                        {initials}
                    </span>
                )}
            </div>
        </div>
    );
}
