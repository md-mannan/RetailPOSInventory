import { cn } from '@/lib/cn';
import { HTMLAttributes, PropsWithChildren } from 'react';

export function Card({
    className = '',
    children,
    ...props
}: PropsWithChildren<HTMLAttributes<HTMLDivElement>>) {
    return (
        <div className={cn('card bg-base-100 shadow-sm', className)} {...props}>
            {children}
        </div>
    );
}

export function CardBody({
    className = '',
    children,
    ...props
}: PropsWithChildren<HTMLAttributes<HTMLDivElement>>) {
    return (
        <div className={cn('card-body', className)} {...props}>
            {children}
        </div>
    );
}

export function CardTitle({
    className = '',
    children,
    ...props
}: PropsWithChildren<HTMLAttributes<HTMLHeadingElement>>) {
    return (
        <h2 className={cn('card-title text-base-content', className)} {...props}>
            {children}
        </h2>
    );
}

export function CardActions({
    className = '',
    children,
    ...props
}: PropsWithChildren<HTMLAttributes<HTMLDivElement>>) {
    return (
        <div className={cn('card-actions justify-end', className)} {...props}>
            {children}
        </div>
    );
}
