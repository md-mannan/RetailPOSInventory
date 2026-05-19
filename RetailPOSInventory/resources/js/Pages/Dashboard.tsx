import DashboardSkeleton from '@/Components/dashboard/DashboardSkeleton';
import AuthenticatedLayout from '@/Layouts/AuthenticatedLayout';
import { Head } from '@inertiajs/react';

export default function Dashboard() {
    return (
        <AuthenticatedLayout breadcrumbs={[{ label: 'Dashboard' }]}>
            <Head title="Dashboard" />
            <DashboardSkeleton />
        </AuthenticatedLayout>
    );
}
