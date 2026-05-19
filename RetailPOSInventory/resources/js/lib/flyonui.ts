export async function loadFlyonUI(): Promise<void> {
    await import('flyonui/flyonui');
}

export function autoInitFlyonUI(): void {
    window.setTimeout(() => {
        if (
            window.HSStaticMethods &&
            typeof window.HSStaticMethods.autoInit === 'function'
        ) {
            window.HSStaticMethods.autoInit();
        }
    }, 50);
}
