import { cn } from '@/lib/cn';
import { forwardRef, InputHTMLAttributes } from 'react';

export default forwardRef<
    HTMLInputElement,
    InputHTMLAttributes<HTMLInputElement> & { hasError?: boolean }
>(function FileInput({ className = '', hasError = false, ...props }, ref) {
    return (
        <input
            {...props}
            ref={ref}
            type="file"
            className={cn(
                'file-input w-full',
                hasError && 'file-input-error',
                className,
            )}
        />
    );
});
