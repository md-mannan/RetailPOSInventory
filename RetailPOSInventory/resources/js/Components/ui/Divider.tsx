import { cn } from '@/lib/cn';
import { HTMLAttributes } from 'react';

export default function Divider({
    label,
    className = '',
    ...props
}: HTMLAttributes<HTMLDivElement> & { label?: string }) {
    return (
        <div
            className={cn('divider', label && 'divider-center', className)}
            {...props}
        >
            {label}
        </div>
    );
}
