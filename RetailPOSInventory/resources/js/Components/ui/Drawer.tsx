import { cn } from '@/lib/cn';
import { PropsWithChildren, ReactNode } from 'react';

export default function Drawer({
    open,
    onClose,
    title,
    side = 'right',
    children,
    footer,
}: PropsWithChildren<{
    open: boolean;
    onClose: () => void;
    title?: string;
    side?: 'left' | 'right';
    footer?: ReactNode;
}>) {
    if (!open) {
        return null;
    }

    return (
        <>
            <div
                className="fixed inset-0 z-50 bg-base-content/30"
                aria-hidden
                onClick={onClose}
            />
            <aside
                className={cn(
                    'drawer z-50',
                    side === 'left' ? 'start-0' : 'end-0',
                )}
                role="dialog"
                aria-modal="true"
                aria-label={title}
            >
                {title ? (
                    <div className="drawer-header">
                        <h2 className="drawer-title">{title}</h2>
                        <button
                            type="button"
                            className="btn btn-ghost btn-sm btn-circle"
                            aria-label="Close"
                            onClick={onClose}
                        >
                            ×
                        </button>
                    </div>
                ) : null}
                <div className="drawer-body flex-1 overflow-y-auto">{children}</div>
                {footer ? <div className="drawer-footer">{footer}</div> : null}
            </aside>
        </>
    );
}
