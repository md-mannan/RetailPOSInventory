import { cn } from '@/lib/cn';
import { HTMLAttributes } from 'react';

export default function Skeleton({
    className = '',
    ...props
}: HTMLAttributes<HTMLDivElement>) {
    return (
        <div className={cn('skeleton', className)} {...props} />
    );
}
