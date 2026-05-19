import Loading from '@/Components/ui/Loading';
import Pagination from '@/Components/ui/Pagination';
import { cn } from '@/lib/cn';
import { PropsWithChildren, ReactNode } from 'react';

export default function DataTableShell({
    toolbar,
    children,
    loading = false,
    empty,
    page,
    lastPage,
    onPageChange,
    className = '',
}: PropsWithChildren<{
    toolbar?: ReactNode;
    loading?: boolean;
    empty?: ReactNode;
    page?: number;
    lastPage?: number;
    onPageChange?: (page: number) => void;
    className?: string;
}>) {
    const showPagination =
        page !== undefined &&
        lastPage !== undefined &&
        onPageChange !== undefined &&
        lastPage > 1;

    return (
        <div className={cn('flex flex-col gap-4', className)}>
            {toolbar}
            <div className="relative min-h-[12rem]">
                {loading ? (
                    <div className="absolute inset-0 z-10 flex items-center justify-center rounded-box bg-base-100/70">
                        <Loading size="lg" />
                    </div>
                ) : null}
                {empty && !loading ? empty : children}
            </div>
            {showPagination ? (
                <div className="flex justify-end">
                    <Pagination
                        page={page}
                        lastPage={lastPage}
                        onPageChange={onPageChange}
                    />
                </div>
            ) : null}
        </div>
    );
}
