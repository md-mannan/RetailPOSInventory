import { cn } from '@/lib/cn';
import { Search } from 'lucide-react';
import { forwardRef, InputHTMLAttributes } from 'react';

export default forwardRef<HTMLInputElement, InputHTMLAttributes<HTMLInputElement>>(
    function SearchField(
        { className = '', placeholder = 'Search…', ...props },
        ref,
    ) {
        return (
            <label
                className={cn(
                    'input flex w-full items-center gap-2',
                    className,
                )}
            >
                <Search className="size-4 shrink-0 opacity-60" aria-hidden />
                <input
                    {...props}
                    ref={ref}
                    type="search"
                    placeholder={placeholder}
                    className="grow bg-transparent outline-none"
                />
            </label>
        );
    },
);
