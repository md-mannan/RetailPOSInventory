import { cn } from '@/lib/cn';
import Button from '@/Components/ui/Button';
import { PropsWithChildren } from 'react';

export default function Modal({
    children,
    show = false,
    maxWidth = '2xl',
    closeable = true,
    title,
    onClose = () => {},
}: PropsWithChildren<{
    show: boolean;
    maxWidth?: 'sm' | 'md' | 'lg' | 'xl' | '2xl';
    closeable?: boolean;
    title?: string;
    onClose?: () => void;
}>) {
    const close = () => {
        if (closeable) {
            onClose();
        }
    };

    const dialogClass = {
        sm: 'modal-dialog-sm',
        md: 'modal-dialog-md',
        lg: 'modal-dialog-lg',
        xl: 'modal-dialog-xl',
        '2xl': 'modal-dialog-xl',
    }[maxWidth];

    if (!show) {
        return null;
    }

    return (
        <div
            className="modal modal-middle !pointer-events-auto !opacity-100"
            role="dialog"
            aria-modal="true"
            aria-labelledby={title ? 'modal-title' : undefined}
            onClick={closeable ? close : undefined}
        >
            <div
                className={cn('modal-dialog', dialogClass)}
                onClick={(event) => event.stopPropagation()}
            >
                <div className="modal-content">
                    {title ? (
                        <div className="modal-header flex items-center justify-between border-b border-base-200 px-6 py-4">
                            <h3
                                id="modal-title"
                                className="text-lg font-semibold text-base-content"
                            >
                                {title}
                            </h3>
                            {closeable ? (
                                <button
                                    type="button"
                                    className="btn btn-ghost btn-sm btn-circle"
                                    aria-label="Close"
                                    onClick={close}
                                >
                                    ×
                                </button>
                            ) : null}
                        </div>
                    ) : null}
                    <div className="modal-body px-6 py-4">{children}</div>
                </div>
            </div>
        </div>
    );
}

export function ModalFooter({
    className = '',
    children,
}: PropsWithChildren<{ className?: string }>) {
    return (
        <div
            className={cn(
                'modal-footer flex flex-wrap justify-end gap-2 border-t border-base-200 px-6 py-4',
                className,
            )}
        >
            {children}
        </div>
    );
}

export function ModalActions({
    onCancel,
    onConfirm,
    cancelLabel = 'Cancel',
    confirmLabel = 'Confirm',
    confirmVariant = 'primary' as const,
    loading = false,
}: {
    onCancel: () => void;
    onConfirm: () => void;
    cancelLabel?: string;
    confirmLabel?: string;
    confirmVariant?: 'primary' | 'danger';
    loading?: boolean;
}) {
    return (
        <ModalFooter>
            <Button variant="ghost" type="button" onClick={onCancel}>
                {cancelLabel}
            </Button>
            <Button
                variant={confirmVariant}
                type="button"
                loading={loading}
                onClick={onConfirm}
            >
                {confirmLabel}
            </Button>
        </ModalFooter>
    );
}
