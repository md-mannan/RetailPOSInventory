import Button from '@/Components/ui/Button';
import { cn } from '@/lib/cn';

export default function Pagination({
    page,
    lastPage,
    onPageChange,
    className = '',
}: {
    page: number;
    lastPage: number;
    onPageChange: (page: number) => void;
    className?: string;
}) {
    if (lastPage <= 1) {
        return null;
    }

    const pages = Array.from({ length: lastPage }, (_, index) => index + 1).filter(
        (p) =>
            p === 1 ||
            p === lastPage ||
            Math.abs(p - page) <= 1,
    );

    const items: Array<number | 'ellipsis'> = [];
    pages.forEach((p, index) => {
        const prev = pages[index - 1];
        if (prev !== undefined && p - prev > 1) {
            items.push('ellipsis');
        }
        items.push(p);
    });

    return (
        <div className={cn('join', className)}>
            <Button
                variant="outline"
                size="sm"
                className="join-item"
                disabled={page <= 1}
                onClick={() => onPageChange(page - 1)}
            >
                Prev
            </Button>
            {items.map((item, index) =>
                item === 'ellipsis' ? (
                    <span
                        key={`ellipsis-${index}`}
                        className="join-item btn btn-sm btn-disabled"
                    >
                        …
                    </span>
                ) : (
                    <Button
                        key={item}
                        variant={item === page ? 'primary' : 'ghost'}
                        size="sm"
                        className="join-item"
                        onClick={() => onPageChange(item)}
                    >
                        {item}
                    </Button>
                ),
            )}
            <Button
                variant="outline"
                size="sm"
                className="join-item"
                disabled={page >= lastPage}
                onClick={() => onPageChange(page + 1)}
            >
                Next
            </Button>
        </div>
    );
}
