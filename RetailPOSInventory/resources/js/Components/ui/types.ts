import { ButtonHTMLAttributes, HTMLAttributes, InputHTMLAttributes } from 'react';

export type ButtonVariant =
    | 'primary'
    | 'secondary'
    | 'danger'
    | 'ghost'
    | 'outline'
    | 'soft';

export type ButtonSize = 'xs' | 'sm' | 'md' | 'lg';

export type BadgeVariant =
    | 'primary'
    | 'secondary'
    | 'accent'
    | 'info'
    | 'success'
    | 'warning'
    | 'error';

export type AlertVariant = 'info' | 'success' | 'warning' | 'error';

export type EnterpriseStatus =
    | 'draft'
    | 'pending'
    | 'approved'
    | 'posted'
    | 'cancelled'
    | 'active'
    | 'inactive'
    | 'low-stock'
    | 'out-of-stock';

export type UiButtonProps = ButtonHTMLAttributes<HTMLButtonElement> & {
    variant?: ButtonVariant;
    size?: ButtonSize;
    loading?: boolean;
};

export type UiInputProps = InputHTMLAttributes<HTMLInputElement> & {
    isFocused?: boolean;
    hasError?: boolean;
};

export type UiFieldProps = HTMLAttributes<HTMLDivElement> & {
    label?: string;
    htmlFor?: string;
    hint?: string;
    error?: string;
    required?: boolean;
};
