import FieldError from '@/Components/ui/FieldError';
import Label from '@/Components/ui/Label';
import { cn } from '@/lib/cn';
import type { UiFieldProps } from '@/Components/ui/types';
import { PropsWithChildren } from 'react';

export default function FormField({
    label,
    htmlFor,
    hint,
    error,
    required = false,
    className = '',
    children,
    ...props
}: PropsWithChildren<UiFieldProps>) {
    return (
        <div className={cn('flex flex-col gap-1.5', className)} {...props}>
            {label ? (
                <Label htmlFor={htmlFor}>
                    {label}
                    {required ? (
                        <span className="ms-0.5 text-error" aria-hidden>
                            *
                        </span>
                    ) : null}
                </Label>
            ) : null}
            {children}
            {hint && !error ? (
                <p className="text-xs text-base-content/60">{hint}</p>
            ) : null}
            <FieldError message={error} />
        </div>
    );
}
