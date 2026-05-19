import { cn } from '@/lib/cn';
import { HTMLAttributes } from 'react';

export default function FieldError({
    message,
    className = '',
    ...props
}: HTMLAttributes<HTMLParagraphElement> & { message?: string }) {
    if (!message) {
        return null;
    }

    return (
        <p {...props} className={cn('mt-1 text-sm text-error', className)}>
            {message}
        </p>
    );
}
