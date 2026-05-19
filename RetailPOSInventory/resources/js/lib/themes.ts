import type { LucideIcon } from '@/lib/icons';
import { Moon, Sun } from '@/lib/icons';

/**
 * SuperRetail FlyonUI themes — built-in palettes only (see resources/css/app.css).
 */
export const FLYON_UI_THEMES = [
    { id: 'light', label: 'Light', icon: Sun },
    { id: 'black', label: 'Black', icon: Moon },
] as const;

export type FlyonTheme = (typeof FLYON_UI_THEMES)[number]['id'];

export const FLYON_THEME_STORAGE_KEY = 'superretail.flyonui.theme';

export const DEFAULT_FLYON_THEME: FlyonTheme = 'light';

export function themeIcon(theme: FlyonTheme): LucideIcon {
    return FLYON_UI_THEMES.find((item) => item.id === theme)?.icon ?? Sun;
}

export function isFlyonTheme(value: string): value is FlyonTheme {
    return FLYON_UI_THEMES.some((item) => item.id === value);
}

export function getStoredFlyonTheme(): FlyonTheme {
    if (typeof window === 'undefined') {
        return DEFAULT_FLYON_THEME;
    }

    try {
        const stored = window.localStorage.getItem(FLYON_THEME_STORAGE_KEY);
        if (stored === 'corporate' || stored === 'dark') {
            return 'black';
        }
        if (stored && isFlyonTheme(stored)) {
            return stored;
        }
    } catch {
        /* ignore */
    }

    return DEFAULT_FLYON_THEME;
}

export function applyFlyonTheme(theme: FlyonTheme): void {
    if (typeof document === 'undefined') {
        return;
    }

    document.documentElement.setAttribute('data-theme', theme);
}

export function persistFlyonTheme(theme: FlyonTheme): void {
    applyFlyonTheme(theme);

    try {
        window.localStorage.setItem(FLYON_THEME_STORAGE_KEY, theme);
    } catch {
        /* ignore */
    }
}
