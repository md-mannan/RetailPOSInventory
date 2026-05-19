import { cn } from '@/lib/cn';
import { forwardRef, InputHTMLAttributes } from 'react';

export default forwardRef<
    HTMLInputElement,
    InputHTMLAttributes<HTMLInputElement>
>(function Radio({ className = '', ...props }, ref) {
    return (
        <input
            {...props}
            ref={ref}
            type="radio"
            className={cn('radio radio-primary', className)}
        />
    );
});
