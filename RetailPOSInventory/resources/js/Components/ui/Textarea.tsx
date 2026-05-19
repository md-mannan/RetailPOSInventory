import { cn } from '@/lib/cn';
import { forwardRef, TextareaHTMLAttributes } from 'react';

export default forwardRef<
    HTMLTextAreaElement,
    TextareaHTMLAttributes<HTMLTextAreaElement> & { hasError?: boolean }
>(function Textarea({ className = '', hasError = false, ...props }, ref) {
    return (
        <textarea
            {...props}
            ref={ref}
            className={cn(
                'textarea w-full',
                hasError && 'textarea-error',
                className,
            )}
        />
    );
});
