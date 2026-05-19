import { cn } from '@/lib/cn';
import { LabelHTMLAttributes } from 'react';

export default function Label({
    value,
    className = '',
    children,
    ...props
}: LabelHTMLAttributes<HTMLLabelElement> & { value?: string }) {
    return (
        <label {...props} className={cn('label-text', className)}>
            {value ?? children}
        </label>
    );
}
