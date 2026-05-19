import Badge from '@/Components/ui/Badge';
import type { EnterpriseStatus } from '@/Components/ui/types';

const statusConfig: Record<
    EnterpriseStatus,
    { label: string; variant: 'primary' | 'secondary' | 'info' | 'success' | 'warning' | 'error' }
> = {
    draft: { label: 'Draft', variant: 'secondary' },
    pending: { label: 'Pending', variant: 'warning' },
    approved: { label: 'Approved', variant: 'info' },
    posted: { label: 'Posted', variant: 'success' },
    cancelled: { label: 'Cancelled', variant: 'error' },
    active: { label: 'Active', variant: 'success' },
    inactive: { label: 'Inactive', variant: 'secondary' },
    'low-stock': { label: 'Low stock', variant: 'warning' },
    'out-of-stock': { label: 'Out of stock', variant: 'error' },
};

export default function StatusBadge({
    status,
    soft = true,
}: {
    status: EnterpriseStatus;
    soft?: boolean;
}) {
    const config = statusConfig[status];

    return (
        <Badge variant={config.variant} soft={soft}>
            {config.label}
        </Badge>
    );
}
