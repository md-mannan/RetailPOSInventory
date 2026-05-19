/**
 * Central Lucide icon exports for SuperRetail Enterprise.
 * @see https://lucide.dev/icons
 */
export type { LucideIcon, LucideProps } from 'lucide-react';

export {
    Check,
    LayoutDashboard,
    Moon,
    PanelLeftClose,
    PanelLeftOpen,
    Menu,
    Sun,
    X,
} from 'lucide-react';

/** Default stroke/size for inline UI icons */
export const lucideIconClass = 'h-5 w-5 shrink-0';

export const lucideIconProps = {
    strokeWidth: 1.5,
    'aria-hidden': true,
} as const;
