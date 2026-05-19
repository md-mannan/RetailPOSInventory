import { cn } from '@/lib/cn';
import { PropsWithChildren, ReactNode, useState } from 'react';

export type TabItem = {
    id: string;
    label: ReactNode;
    content: ReactNode;
    disabled?: boolean;
};

export default function Tabs({
    items,
    defaultId,
    variant = 'bordered',
    className = '',
    onChange,
}: {
    items: TabItem[];
    defaultId?: string;
    variant?: 'bordered' | 'lifted' | 'box';
    className?: string;
    onChange?: (id: string) => void;
}) {
    const [activeId, setActiveId] = useState(defaultId ?? items[0]?.id ?? '');

    const variantClass = {
        bordered: 'tabs-bordered',
        lifted: 'tabs-lifted',
        box: 'tabs-box',
    }[variant];

    const active = items.find((item) => item.id === activeId) ?? items[0];

    const select = (id: string) => {
        setActiveId(id);
        onChange?.(id);
    };

    return (
        <div className={cn('flex flex-col gap-4', className)}>
            <div role="tablist" className={cn('tabs', variantClass)}>
                {items.map((item) => (
                    <button
                        key={item.id}
                        type="button"
                        role="tab"
                        disabled={item.disabled}
                        aria-selected={item.id === active?.id}
                        className={cn(
                            'tab',
                            item.id === active?.id && 'tab-active',
                        )}
                        onClick={() => select(item.id)}
                    >
                        {item.label}
                    </button>
                ))}
            </div>
            <div role="tabpanel">{active?.content}</div>
        </div>
    );
}
