import { cn } from '@/lib/cn';
import { forwardRef, InputHTMLAttributes } from 'react';

export default forwardRef<
    HTMLInputElement,
    InputHTMLAttributes<HTMLInputElement>
>(function Switch({ className = '', ...props }, ref) {
    return (
        <input
            {...props}
            ref={ref}
            type="checkbox"
            role="switch"
            className={cn('switch switch-primary', className)}
        />
    );
});
