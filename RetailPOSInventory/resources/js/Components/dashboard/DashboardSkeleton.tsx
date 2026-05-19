import { Skeleton } from '@/Components/ui';

function StatCardSkeleton() {
    return (
        <div className="rounded-box border border-base-200 bg-base-100 p-4 shadow-sm">
            <Skeleton className="h-3 w-24" />
            <Skeleton className="mt-3 h-9 w-28" />
            <Skeleton className="mt-2 h-3 w-36" />
        </div>
    );
}

function TableRowSkeleton({ columns }: { columns: number }) {
    return (
        <div className="flex gap-4 border-b border-base-200 py-3 last:border-0">
            {Array.from({ length: columns }).map((_, index) => (
                <Skeleton
                    key={index}
                    className={`h-4 ${index === 0 ? 'w-24' : 'flex-1'}`}
                />
            ))}
        </div>
    );
}

export default function DashboardSkeleton() {
    return (
        <div className="space-y-6">
            <div className="space-y-3 border-b border-base-200 pb-6">
                <Skeleton className="h-8 w-40 sm:w-52" />
                <Skeleton className="h-4 w-full max-w-xl" />
            </div>

            <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
                <StatCardSkeleton />
                <StatCardSkeleton />
                <StatCardSkeleton />
                <StatCardSkeleton />
            </div>

            <div className="grid gap-6 lg:grid-cols-3">
                <div className="space-y-4 rounded-box border border-base-200 bg-base-100 p-4 lg:col-span-2">
                    <div className="flex items-center justify-between gap-3">
                        <Skeleton className="h-5 w-36" />
                        <Skeleton className="h-8 w-24 rounded-btn" />
                    </div>
                    <Skeleton className="h-48 w-full rounded-box sm:h-56" />
                    <div className="flex gap-2">
                        <Skeleton className="h-3 w-16" />
                        <Skeleton className="h-3 w-16" />
                        <Skeleton className="h-3 w-16" />
                    </div>
                </div>

                <div className="space-y-3 rounded-box border border-base-200 bg-base-100 p-4">
                    <Skeleton className="h-5 w-32" />
                    {Array.from({ length: 5 }).map((_, index) => (
                        <div key={index} className="flex items-center gap-3">
                            <Skeleton className="size-9 shrink-0 rounded-full" />
                            <div className="min-w-0 flex-1 space-y-2">
                                <Skeleton className="h-3 w-full" />
                                <Skeleton className="h-3 w-2/3" />
                            </div>
                        </div>
                    ))}
                </div>
            </div>

            <div className="rounded-box border border-base-200 bg-base-100 p-4">
                <div className="mb-4 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
                    <Skeleton className="h-10 w-full max-w-xs rounded-btn" />
                    <div className="flex gap-2">
                        <Skeleton className="h-10 w-28 rounded-btn" />
                        <Skeleton className="h-10 w-24 rounded-btn" />
                    </div>
                </div>
                <TableRowSkeleton columns={5} />
                <TableRowSkeleton columns={5} />
                <TableRowSkeleton columns={5} />
                <TableRowSkeleton columns={5} />
                <TableRowSkeleton columns={5} />
                <div className="mt-4 flex justify-end gap-2">
                    <Skeleton className="h-8 w-8 rounded-btn" />
                    <Skeleton className="h-8 w-8 rounded-btn" />
                    <Skeleton className="h-8 w-20 rounded-btn" />
                </div>
            </div>
        </div>
    );
}
