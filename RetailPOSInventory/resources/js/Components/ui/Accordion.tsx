import { cn } from '@/lib/cn';
import { PropsWithChildren, ReactNode, useState } from 'react';

export type AccordionItem = {
    id: string;
    title: ReactNode;
    content: ReactNode;
    disabled?: boolean;
};

export default function Accordion({
    items,
    defaultOpenId,
    className = '',
    allowMultiple = false,
}: {
    items: AccordionItem[];
    defaultOpenId?: string;
    className?: string;
    allowMultiple?: boolean;
}) {
    const [openIds, setOpenIds] = useState<string[]>(
        defaultOpenId ? [defaultOpenId] : [],
    );

    const toggle = (id: string) => {
        setOpenIds((current) => {
            if (current.includes(id)) {
                return current.filter((item) => item !== id);
            }
            return allowMultiple ? [...current, id] : [id];
        });
    };

    return (
        <div className={cn('accordion accordion-bordered', className)}>
            {items.map((item) => {
                const open = openIds.includes(item.id);
                return (
                    <div key={item.id} className="accordion-item">
                        <button
                            type="button"
                            className="accordion-toggle"
                            disabled={item.disabled}
                            aria-expanded={open}
                            onClick={() => toggle(item.id)}
                        >
                            {item.title}
                        </button>
                        {open ? (
                            <div className="accordion-content px-5 pb-4">
                                {item.content}
                            </div>
                        ) : null}
                    </div>
                );
            })}
        </div>
    );
}
