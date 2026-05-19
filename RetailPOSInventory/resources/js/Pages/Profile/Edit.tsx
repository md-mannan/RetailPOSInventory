import AuthenticatedLayout from '@/Layouts/AuthenticatedLayout';
import { PageProps } from '@/types';
import { Head } from '@inertiajs/react';
import DeleteUserForm from './Partials/DeleteUserForm';
import UpdatePasswordForm from './Partials/UpdatePasswordForm';
import UpdateProfileInformationForm from './Partials/UpdateProfileInformationForm';

export default function Edit({
    mustVerifyEmail,
    status,
}: PageProps<{ mustVerifyEmail: boolean; status?: string }>) {
    return (
        <AuthenticatedLayout
            breadcrumbs={[
                { label: 'Dashboard', href: route('dashboard') },
                { label: 'Profile' },
            ]}
        >
            <Head title="Profile" />

            <div className="mx-auto max-w-3xl space-y-6">
                <section className="card border border-base-200 bg-base-100 p-6 shadow-sm sm:p-8">
                    <UpdateProfileInformationForm
                        mustVerifyEmail={mustVerifyEmail}
                        status={status}
                        className="max-w-xl"
                    />
                </section>

                <section className="card border border-base-200 bg-base-100 p-6 shadow-sm sm:p-8">
                    <UpdatePasswordForm className="max-w-xl" />
                </section>

                <section className="card border border-base-200 bg-base-100 p-6 shadow-sm sm:p-8">
                    <DeleteUserForm className="max-w-xl" />
                </section>
            </div>
        </AuthenticatedLayout>
    );
}
