import {
    applyFlyonTheme,
    FlyonTheme,
    getStoredFlyonTheme,
    persistFlyonTheme,
} from '@/lib/themes';
import { useCallback, useEffect, useState } from 'react';

export function useFlyonTheme() {
    const [theme, setThemeState] = useState<FlyonTheme>(() =>
        getStoredFlyonTheme(),
    );

    useEffect(() => {
        applyFlyonTheme(theme);
    }, [theme]);

    const setTheme = useCallback((next: FlyonTheme) => {
        persistFlyonTheme(next);
        setThemeState(next);
    }, []);

    return { theme, setTheme };
}
