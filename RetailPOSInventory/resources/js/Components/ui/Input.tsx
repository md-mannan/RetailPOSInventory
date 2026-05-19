import { cn } from '@/lib/cn';
import type { UiInputProps } from '@/Components/ui/types';
import {
    forwardRef,
    useEffect,
    useImperativeHandle,
    useRef,
} from 'react';

export default forwardRef<HTMLInputElement, UiInputProps>(function Input(
    {
        type = 'text',
        className = '',
        isFocused = false,
        hasError = false,
        ...props
    },
    ref,
) {
    const localRef = useRef<HTMLInputElement>(null);

    useImperativeHandle(ref, () => localRef.current as HTMLInputElement);

    useEffect(() => {
        if (isFocused) {
            localRef.current?.focus();
        }
    }, [isFocused]);

    return (
        <input
            {...props}
            type={type}
            ref={localRef}
            className={cn(
                'input w-full',
                hasError && 'input-error',
                className,
            )}
        />
    );
});
