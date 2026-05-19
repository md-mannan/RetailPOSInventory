import { cn } from '@/lib/cn';
import type { ButtonSize, ButtonVariant, UiButtonProps } from '@/Components/ui/types';

const variantClass: Record<ButtonVariant, string> = {
    primary: 'btn-primary',
    secondary: 'btn-outline btn-secondary',
    danger: 'btn-error',
    ghost: 'btn-ghost',
    outline: 'btn-outline btn-primary',
    soft: 'btn-soft btn-primary',
};

const sizeClass: Record<ButtonSize, string> = {
    xs: 'btn-xs',
    sm: 'btn-sm',
    md: '',
    lg: 'btn-lg',
};

export default function Button({
    variant = 'primary',
    size = 'md',
    loading = false,
    className = '',
    disabled,
    children,
    type = 'button',
    ...props
}: UiButtonProps) {
    return (
        <button
            {...props}
            type={type}
            disabled={disabled || loading}
            className={cn(
                'btn',
                variantClass[variant],
                sizeClass[size],
                loading && 'pointer-events-none',
                disabled && 'btn-disabled',
                className,
            )}
        >
            {loading ? (
                <span className="loading loading-spinner loading-sm" aria-hidden />
            ) : null}
            {children}
        </button>
    );
}
