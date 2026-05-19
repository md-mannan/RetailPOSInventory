import { autoInitFlyonUI, loadFlyonUI } from '@/lib/flyonui';
import { applyFlyonTheme, getStoredFlyonTheme } from '@/lib/themes';
import { router } from '@inertiajs/react';
import { PropsWithChildren, useEffect } from 'react';

export default function FlyonUIProvider({ children }: PropsWithChildren) {
    useEffect(() => {
        applyFlyonTheme(getStoredFlyonTheme());
        void loadFlyonUI();
    }, []);

    useEffect(() => {
        const reinit = () => autoInitFlyonUI();

        reinit();

        return router.on('navigate', reinit);
    }, []);

    return children;
}
