import { cn } from '@/lib/cn';
import { InertiaLinkProps, Link } from '@inertiajs/react';
import {
    ButtonHTMLAttributes,
    createContext,
    Dispatch,
    PropsWithChildren,
    SetStateAction,
    useContext,
    useState,
} from 'react';

const DropDownContext = createContext<{
    open: boolean;
    setOpen: Dispatch<SetStateAction<boolean>>;
    toggleOpen: () => void;
}>({
    open: false,
    setOpen: () => {},
    toggleOpen: () => {},
});

export default function Dropdown({ children }: PropsWithChildren) {
    const [open, setOpen] = useState(false);

    const toggleOpen = () => {
        setOpen((previousState) => !previousState);
    };

    return (
        <DropDownContext.Provider value={{ open, setOpen, toggleOpen }}>
            <div
                className={cn(
                    'dropdown relative inline-flex --prevent-on-load-init',
                    open && 'dropdown-open',
                )}
            >
                {children}
            </div>
        </DropDownContext.Provider>
    );
}

function Trigger({ children }: PropsWithChildren) {
    const { open, setOpen, toggleOpen } = useContext(DropDownContext);

    return (
        <>
            <div className="dropdown-toggle inline-flex" onClick={toggleOpen}>
                {children}
            </div>

            {open ? (
                <div
                    className="fixed inset-0 z-40"
                    onClick={() => setOpen(false)}
                    aria-hidden
                />
            ) : null}
        </>
    );
}

function Content({
    align = 'right',
    width = '48',
    contentClasses = '',
    children,
}: PropsWithChildren<{
    align?: 'left' | 'right';
    width?: '48' | 'sm' | 'md';
    contentClasses?: string;
}>) {
    const { open, setOpen } = useContext(DropDownContext);

    const alignmentClasses =
        align === 'left' ? 'start-0 end-auto' : 'end-0 start-auto';

    const widthClasses = {
        sm: 'min-w-[9rem] w-max',
        md: 'min-w-56 w-max',
        '48': 'min-w-48',
    }[width];

    if (!open) {
        return null;
    }

    return (
        <ul
            role="menu"
            className={cn(
                'dropdown-menu dropdown-open:pointer-events-auto absolute top-full z-50 mt-2 block w-max opacity-100 shadow-md',
                alignmentClasses,
                widthClasses,
                contentClasses,
            )}
            onClick={() => setOpen(false)}
        >
            {children}
        </ul>
    );
}

function DropdownLink({
    className = '',
    children,
    ...props
}: InertiaLinkProps) {
    return (
        <li>
            <Link {...props} className={cn('dropdown-item', className)}>
                {children}
            </Link>
        </li>
    );
}

function DropdownButton({
    className = '',
    children,
    onClick,
    ...props
}: ButtonHTMLAttributes<HTMLButtonElement>) {
    return (
        <li role="none">
            <button
                type="button"
                role="menuitem"
                className={cn('dropdown-item', className)}
                onClick={onClick}
                {...props}
            >
                {children}
            </button>
        </li>
    );
}

Dropdown.Trigger = Trigger;
Dropdown.Content = Content;
Dropdown.Link = DropdownLink;
Dropdown.Button = DropdownButton;
