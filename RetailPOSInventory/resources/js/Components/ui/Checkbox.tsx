import { cn } from '@/lib/cn';
import { forwardRef, InputHTMLAttributes } from 'react';

export default forwardRef<
    HTMLInputElement,
    InputHTMLAttributes<HTMLInputElement>
>(function Checkbox({ className = '', ...props }, ref) {
    return (
        <input
            {...props}
            ref={ref}
            type="checkbox"
            className={cn('checkbox checkbox-primary', className)}
        />
    );
});
