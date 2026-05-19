import {
    Accordion,
    Alert,
    Avatar,
    Badge,
    Breadcrumb,
    Button,
    Card,
    CardActions,
    CardBody,
    CardTitle,
    Checkbox,
    ConfirmDialog,
    DataTableShell,
    Divider,
    Drawer,
    Dropdown,
    EmptyState,
    FieldError,
    FileInput,
    FilterBar,
    FormField,
    Input,
    Label,
    Loading,
    Modal,
    MoneyText,
    Pagination,
    Progress,
    QuantityText,
    Radio,
    SearchField,
    Select,
    Skeleton,
    Stat,
    StatItem,
    StatusBadge,
    Switch,
    Table,
    TableBody,
    TableCell,
    TableHead,
    TableHeaderCell,
    TableRow,
    Tabs,
    Textarea,
    type EnterpriseStatus,
} from '@/Components/ui';
import { Package } from 'lucide-react';
import { PropsWithChildren, useState } from 'react';

function ShowcaseSection({
    title,
    description,
    children,
}: PropsWithChildren<{ title: string; description?: string }>) {
    return (
        <section className="space-y-4">
            <div>
                <h2 className="text-lg font-semibold text-base-content">{title}</h2>
                {description ? (
                    <p className="mt-1 text-sm text-base-content/70">{description}</p>
                ) : null}
            </div>
            {children}
        </section>
    );
}

const enterpriseStatuses: EnterpriseStatus[] = [
    'draft',
    'pending',
    'approved',
    'posted',
    'cancelled',
    'active',
    'inactive',
    'low-stock',
    'out-of-stock',
];

const sampleRows = [
    { sku: 'SKU-1001', name: 'Organic Rice 5kg', qty: 240, price: 12.5, status: 'active' as const },
    { sku: 'SKU-2044', name: 'Sunflower Oil 1L', qty: 18, price: 4.99, status: 'low-stock' as const },
    { sku: 'SKU-3302', name: 'Whole Milk 2L', qty: 0, price: 3.25, status: 'out-of-stock' as const },
];

export default function ComponentShowcase() {
    const [modalOpen, setModalOpen] = useState(false);
    const [drawerOpen, setDrawerOpen] = useState(false);
    const [confirmOpen, setConfirmOpen] = useState(false);
    const [page, setPage] = useState(2);
    const [remember, setRemember] = useState(true);
    const [plan, setPlan] = useState('standard');
    const [notify, setNotify] = useState(false);

    return (
        <div className="space-y-10 pb-12">
            <PageHeaderIntro />

            <ShowcaseSection
                title="Stats"
                description="KPI tiles for dashboards and module home screens."
            >
                <Stat>
                    <StatItem title="Today's sales" value="$48,290" description="12% vs yesterday" />
                    <StatItem title="Open POs" value="34" description="8 awaiting approval" />
                    <StatItem title="Low stock SKUs" value="127" description="Across 4 locations" />
                </Stat>
            </ShowcaseSection>

            <ShowcaseSection title="Buttons" description="FlyonUI btn variants and sizes.">
                <div className="flex flex-wrap gap-2">
                    <Button variant="primary">Primary</Button>
                    <Button variant="secondary">Secondary</Button>
                    <Button variant="outline">Outline</Button>
                    <Button variant="soft">Soft</Button>
                    <Button variant="ghost">Ghost</Button>
                    <Button variant="danger">Danger</Button>
                    <Button variant="primary" loading>
                        Loading
                    </Button>
                </div>
                <div className="flex flex-wrap items-center gap-2">
                    <Button size="xs">XS</Button>
                    <Button size="sm">SM</Button>
                    <Button size="md">MD</Button>
                    <Button size="lg">LG</Button>
                </div>
            </ShowcaseSection>

            <ShowcaseSection title="Badges & status" description="Retail document and stock states.">
                <div className="flex flex-wrap gap-2">
                    <Badge variant="primary">Primary</Badge>
                    <Badge variant="success" soft>
                        Success
                    </Badge>
                    <Badge variant="warning" soft>
                        Warning
                    </Badge>
                    <Badge variant="error" soft>
                        Error
                    </Badge>
                </div>
                <div className="flex flex-wrap gap-2">
                    {enterpriseStatuses.map((status) => (
                        <StatusBadge key={status} status={status} />
                    ))}
                </div>
            </ShowcaseSection>

            <ShowcaseSection title="Alerts">
                <div className="grid gap-3 lg:grid-cols-2">
                    <Alert variant="info" title="Inventory sync">
                        Stock levels refreshed from warehouse WMS.
                    </Alert>
                    <Alert variant="success" title="GRN posted">
                        Purchase receipt GRN-2026-0142 is now in the ledger.
                    </Alert>
                    <Alert variant="warning" title="Approval required">
                        PO-8841 exceeds your approval limit.
                    </Alert>
                    <Alert variant="error" title="Posting failed">
                        Journal could not be posted. Check period status.
                    </Alert>
                </div>
            </ShowcaseSection>

            <ShowcaseSection title="Form controls">
                <div className="grid gap-6 lg:grid-cols-2">
                    <FormField label="Product name" htmlFor="demo-name" required hint="Shown on POS receipt">
                        <Input id="demo-name" placeholder="e.g. Arabica Coffee 250g" />
                    </FormField>
                    <FormField label="Category" htmlFor="demo-category">
                        <Select
                            id="demo-category"
                            value={plan}
                            onChange={(e) => setPlan(e.target.value)}
                        >
                            <option value="standard">Grocery</option>
                            <option value="fresh">Fresh</option>
                            <option value="electronics">Electronics</option>
                        </Select>
                    </FormField>
                    <FormField
                        label="Notes"
                        htmlFor="demo-notes"
                        error="Notes are required for adjustments."
                    >
                        <Textarea id="demo-notes" rows={3} placeholder="Reason for stock change…" hasError />
                    </FormField>
                    <FormField label="Attachment">
                        <FileInput accept=".pdf,.png" />
                    </FormField>
                </div>
                <div className="flex flex-wrap items-center gap-6">
                    <label className="flex items-center gap-2">
                        <Checkbox checked={remember} onChange={(e) => setRemember(e.target.checked)} />
                        <span className="text-sm">Remember filters</span>
                    </label>
                    <label className="flex items-center gap-2">
                        <Radio name="demo-tax" defaultChecked />
                        <span className="text-sm">Tax inclusive</span>
                    </label>
                    <label className="flex items-center gap-2">
                        <Radio name="demo-tax" />
                        <span className="text-sm">Tax exclusive</span>
                    </label>
                    <label className="flex items-center gap-2">
                        <Switch checked={notify} onChange={(e) => setNotify(e.target.checked)} />
                        <span className="text-sm">Low-stock alerts</span>
                    </label>
                </div>
                <div>
                    <Label value="Standalone label" />
                    <FieldError message="Example validation message" />
                </div>
            </ShowcaseSection>

            <ShowcaseSection title="Money & quantity">
                <div className="flex flex-wrap gap-6 text-lg">
                    <MoneyText amount={1299.5} />
                    <MoneyText amount={-42.0} negative />
                    <QuantityText value={1250} unit="ea" />
                    <QuantityText value={3.5} decimals={2} unit="kg" />
                </div>
            </ShowcaseSection>

            <ShowcaseSection title="Cards">
                <Card className="max-w-md">
                    <CardBody>
                        <CardTitle>Quick actions</CardTitle>
                        <p className="text-sm text-base-content/70">
                            Module shortcuts for catalog, inventory, and POS.
                        </p>
                        <CardActions>
                            <Button size="sm">Open catalog</Button>
                            <Button size="sm" variant="ghost">
                                View reports
                            </Button>
                        </CardActions>
                    </CardBody>
                </Card>
            </ShowcaseSection>

            <ShowcaseSection title="Tabs">
                <Tabs
                    items={[
                        {
                            id: 'overview',
                            label: 'Overview',
                            content: (
                                <p className="text-sm text-base-content/70">
                                    Summary metrics and alerts for the selected location.
                                </p>
                            ),
                        },
                        {
                            id: 'movements',
                            label: 'Movements',
                            content: (
                                <p className="text-sm text-base-content/70">
                                    Stock ledger entries for the last 30 days.
                                </p>
                            ),
                        },
                        {
                            id: 'settings',
                            label: 'Settings',
                            content: (
                                <p className="text-sm text-base-content/70">
                                    Reorder points, valuation method, and lot tracking.
                                </p>
                            ),
                        },
                    ]}
                />
            </ShowcaseSection>

            <ShowcaseSection title="Accordion">
                <Accordion
                    defaultOpenId="policies"
                    items={[
                        {
                            id: 'policies',
                            title: 'Return policy',
                            content: (
                                <p className="text-sm text-base-content/70">
                                    Returns within 14 days with receipt and original packaging.
                                </p>
                            ),
                        },
                        {
                            id: 'shipping',
                            title: 'Shipping rules',
                            content: (
                                <p className="text-sm text-base-content/70">
                                    Free delivery over $50 for same-region orders.
                                </p>
                            ),
                        },
                    ]}
                />
            </ShowcaseSection>

            <ShowcaseSection title="Breadcrumb">
                <Breadcrumb
                    items={[
                        { label: 'Home', href: route('dashboard') },
                        { label: 'Inventory', href: '#' },
                        { label: 'Stock overview' },
                    ]}
                />
            </ShowcaseSection>

            <ShowcaseSection
                title="Data table shell"
                description="List pages: toolbar, table, loading, pagination."
            >
                <DataTableShell
                    page={page}
                    lastPage={5}
                    onPageChange={setPage}
                    toolbar={
                        <FilterBar
                            search={<SearchField placeholder="Search SKU or name…" />}
                            filters={
                                <Select className="min-w-40" defaultValue="all">
                                    <option value="all">All locations</option>
                                    <option value="hq">HQ warehouse</option>
                                    <option value="store">Store front</option>
                                </Select>
                            }
                            actions={<Button size="sm">Export</Button>}
                        />
                    }
                >
                    <Table zebra>
                        <TableHead>
                            <TableRow>
                                <TableHeaderCell>SKU</TableHeaderCell>
                                <TableHeaderCell>Product</TableHeaderCell>
                                <TableHeaderCell>Qty</TableHeaderCell>
                                <TableHeaderCell>Price</TableHeaderCell>
                                <TableHeaderCell>Status</TableHeaderCell>
                            </TableRow>
                        </TableHead>
                        <TableBody>
                            {sampleRows.map((row) => (
                                <TableRow key={row.sku}>
                                    <TableCell className="font-mono text-sm">{row.sku}</TableCell>
                                    <TableCell>{row.name}</TableCell>
                                    <TableCell>
                                        <QuantityText value={row.qty} />
                                    </TableCell>
                                    <TableCell>
                                        <MoneyText amount={row.price} />
                                    </TableCell>
                                    <TableCell>
                                        <StatusBadge status={row.status} />
                                    </TableCell>
                                </TableRow>
                            ))}
                        </TableBody>
                    </Table>
                </DataTableShell>
            </ShowcaseSection>

            <ShowcaseSection title="Pagination">
                <Pagination page={page} lastPage={5} onPageChange={setPage} />
            </ShowcaseSection>

            <ShowcaseSection title="Empty state">
                <EmptyState
                    title="No purchase orders"
                    description="Create a PO to replenish stock for this location."
                    icon={<Package className="size-10" />}
                    actionLabel="New purchase order"
                    onAction={() => undefined}
                />
            </ShowcaseSection>

            <ShowcaseSection title="Progress, skeleton & loading">
                <div className="grid gap-6 lg:grid-cols-3">
                    <Progress value={68} showLabel />
                    <div className="space-y-2">
                        <Skeleton className="h-4 w-full" />
                        <Skeleton className="h-4 w-3/4" />
                        <Skeleton className="h-20 w-full" />
                    </div>
                    <div className="flex items-center justify-center rounded-box border border-base-200 p-8">
                        <Loading size="lg" />
                    </div>
                </div>
            </ShowcaseSection>

            <ShowcaseSection title="Avatar & divider">
                <div className="flex items-center gap-4">
                    <Avatar initials="SR" />
                    <Avatar initials="MM" size="lg" />
                </div>
                <Divider label="Section" />
            </ShowcaseSection>

            <ShowcaseSection title="Dropdown">
                <Dropdown>
                    <Dropdown.Trigger>
                        <Button variant="outline" size="sm">
                            Actions
                        </Button>
                    </Dropdown.Trigger>
                    <Dropdown.Content width="sm">
                        <Dropdown.Button onClick={() => undefined}>Adjust stock</Dropdown.Button>
                        <Dropdown.Button onClick={() => undefined}>Print label</Dropdown.Button>
                        <Dropdown.Link href={route('profile.edit')}>Profile</Dropdown.Link>
                    </Dropdown.Content>
                </Dropdown>
            </ShowcaseSection>

            <ShowcaseSection title="Overlays">
                <div className="flex flex-wrap gap-2">
                    <Button size="sm" onClick={() => setModalOpen(true)}>
                        Open modal
                    </Button>
                    <Button size="sm" variant="secondary" onClick={() => setDrawerOpen(true)}>
                        Open drawer
                    </Button>
                    <Button size="sm" variant="danger" onClick={() => setConfirmOpen(true)}>
                        Confirm dialog
                    </Button>
                </div>
            </ShowcaseSection>

            <Modal
                show={modalOpen}
                title="Receive goods"
                onClose={() => setModalOpen(false)}
            >
                <p className="text-sm text-base-content/70">
                    Record quantities received against PO-8841.
                </p>
                <div className="mt-4 flex justify-end gap-2">
                    <Button variant="ghost" onClick={() => setModalOpen(false)}>
                        Cancel
                    </Button>
                    <Button onClick={() => setModalOpen(false)}>Post GRN</Button>
                </div>
            </Modal>

            <Drawer
                open={drawerOpen}
                title="Line details"
                onClose={() => setDrawerOpen(false)}
                footer={
                    <Button className="w-full" onClick={() => setDrawerOpen(false)}>
                        Close
                    </Button>
                }
            >
                <p className="text-sm text-base-content/70">
                    Drawer for quick edits without leaving the list view.
                </p>
            </Drawer>

            <ConfirmDialog
                show={confirmOpen}
                title="Cancel purchase order?"
                message="This will release reserved stock and cannot be undone."
                confirmLabel="Cancel PO"
                onCancel={() => setConfirmOpen(false)}
                onConfirm={() => setConfirmOpen(false)}
            />
        </div>
    );
}

function PageHeaderIntro() {
    return (
        <header className="space-y-2 border-b border-enterprise-border pb-6">
            <h1 className="text-2xl font-semibold text-base-content">
                UI component showcase
            </h1>
            <p className="max-w-3xl text-sm text-base-content/70">
                SuperRetail enterprise primitives built on FlyonUI (light / black themes).
                Use these in module pages under <code className="text-primary">@/Components/ui</code>.
            </p>
        </header>
    );
}
