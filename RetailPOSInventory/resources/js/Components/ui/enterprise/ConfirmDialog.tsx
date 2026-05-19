import Button from '@/Components/ui/Button';
import Modal, { ModalFooter } from '@/Components/ui/Modal';

export default function ConfirmDialog({
    show,
    title,
    message,
    confirmLabel = 'Confirm',
    cancelLabel = 'Cancel',
    variant = 'danger',
    loading = false,
    onConfirm,
    onCancel,
}: {
    show: boolean;
    title: string;
    message: string;
    confirmLabel?: string;
    cancelLabel?: string;
    variant?: 'primary' | 'danger';
    loading?: boolean;
    onConfirm: () => void;
    onCancel: () => void;
}) {
    return (
        <Modal show={show} maxWidth="md" title={title} onClose={onCancel}>
            <p className="text-sm text-base-content/80">{message}</p>
            <ModalFooter>
                <Button variant="ghost" type="button" onClick={onCancel}>
                    {cancelLabel}
                </Button>
                <Button
                    variant={variant}
                    type="button"
                    loading={loading}
                    onClick={onConfirm}
                >
                    {confirmLabel}
                </Button>
            </ModalFooter>
        </Modal>
    );
}
