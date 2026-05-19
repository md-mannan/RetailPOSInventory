import { cn } from '@/lib/cn';
import { forwardRef, SelectHTMLAttributes } from 'react';

export default forwardRef<
    HTMLSelectElement,
    SelectHTMLAttributes<HTMLSelectElement> & { hasError?: boolean }
>(function Select({ className = '', hasError = false, children, ...props }, ref) {
    return (
        <select
            {...props}
            ref={ref}
            className={cn(
                'select w-full',
                hasError && 'select-error',
                className,
            )}
        >
            {children}
        </select>
    );
});
