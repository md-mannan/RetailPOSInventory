import { cn } from '@/lib/cn';
import { HTMLAttributes, PropsWithChildren, TdHTMLAttributes, ThHTMLAttributes } from 'react';

export function Table({
    className = '',
    children,
    zebra = false,
    ...props
}: PropsWithChildren<HTMLAttributes<HTMLTableElement> & { zebra?: boolean }>) {
    return (
        <div className="overflow-x-auto rounded-box border border-base-200">
            <table
                className={cn('table', zebra && 'table-zebra', className)}
                {...props}
            >
                {children}
            </table>
        </div>
    );
}

export function TableHead({
    className = '',
    children,
    ...props
}: PropsWithChildren<HTMLAttributes<HTMLTableSectionElement>>) {
    return (
        <thead className={cn(className)} {...props}>
            {children}
        </thead>
    );
}

export function TableBody({
    className = '',
    children,
    ...props
}: PropsWithChildren<HTMLAttributes<HTMLTableSectionElement>>) {
    return (
        <tbody className={cn(className)} {...props}>
            {children}
        </tbody>
    );
}

export function TableRow({
    className = '',
    children,
    ...props
}: PropsWithChildren<HTMLAttributes<HTMLTableRowElement>>) {
    return (
        <tr className={cn(className)} {...props}>
            {children}
        </tr>
    );
}

export function TableHeaderCell({
    className = '',
    children,
    ...props
}: PropsWithChildren<ThHTMLAttributes<HTMLTableCellElement>>) {
    return (
        <th className={cn('text-base-content/80', className)} {...props}>
            {children}
        </th>
    );
}

export function TableCell({
    className = '',
    children,
    ...props
}: PropsWithChildren<TdHTMLAttributes<HTMLTableCellElement>>) {
    return (
        <td className={cn(className)} {...props}>
            {children}
        </td>
    );
}
